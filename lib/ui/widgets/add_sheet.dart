import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../domain/add_candidates.dart';
import '../../domain/byte_format.dart';
import '../../domain/url_parser.dart';
import '../../download_controller.dart';
import '../../platform/clipboard_history.dart';
import '../strings.dart';
import '../theme.dart';
import 'app_scaffold.dart';

Future<void> showAddSheet(
  BuildContext context,
  DownloadController controller,
) async {
  final data = await Clipboard.getData(Clipboard.kTextPlain);
  if (!context.mounted) return;
  final model = prepareClipboardAdd(data?.text, controller.tasks);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.sheet,
    constraints: const BoxConstraints(maxWidth: AppScaffold.maxWidth),
    builder: (context) => AddSheet(
      model: model,
      controller: controller,
      showClipboardHistory: Platform.isWindows,
      readHistory: clipboardHistoryReader,
    ),
  );
}

class AddSheet extends StatefulWidget {
  const AddSheet({
    super.key,
    required this.model,
    required this.controller,
    this.showClipboardHistory = false,
    this.readHistory,
  });

  final AddSheetModel model;
  final DownloadController controller;
  final bool showClipboardHistory;
  final ClipboardHistoryReader? readHistory;

  @override
  State<AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<AddSheet> {
  late final List<_EditableLink> _links = [
    for (final candidate in widget.model.candidates)
      _EditableLink(
        url: candidate.url,
        blocked: candidate.blocked,
        selected: candidate.selected,
      ),
  ];
  final _field = TextEditingController();
  String? _error;
  String? _historyNote;
  var _busy = false;
  var _historyBusy = false;
  late bool _nothingFound = widget.model.nothingFound;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  int get _count {
    final selected = _links.where((link) => link.selected && !link.blocked);
    final extra = _fieldUrls().where(
      (url) => !_links.any((link) => link.url == url && link.selected),
    );
    return selected.length + extra.length;
  }

  List<String> _fieldUrls() {
    final text = _field.text.trim();
    if (text.isEmpty) return const [];
    if (isHttpUrl(text)) return [text];
    return extractUrls(text);
  }

  void _applyModel(AddSheetModel model) {
    _links
      ..clear()
      ..addAll([
        for (final candidate in model.candidates)
          _EditableLink(
            url: candidate.url,
            blocked: candidate.blocked,
            selected: candidate.selected,
          ),
      ]);
    _nothingFound = model.nothingFound;
  }

  Future<void> _loadHistory() async {
    final read = widget.readHistory;
    if (read == null || _historyBusy) return;
    setState(() {
      _historyBusy = true;
      _historyNote = null;
    });
    try {
      final snapshot = await read();
      if (!mounted) return;
      if (snapshot.access == ClipboardHistoryAccess.disabled) {
        setState(() {
          _historyBusy = false;
          _historyNote = Fa.clipboardHistoryOff;
        });
        return;
      }
      if (snapshot.access != ClipboardHistoryAccess.ready) {
        setState(() {
          _historyBusy = false;
          _historyNote = Fa.clipboardHistoryFailed;
        });
        return;
      }
      setState(() {
        _historyBusy = false;
        _applyModel(
          prepareClipboardAdd(
            snapshot.texts.join('\n'),
            widget.controller.tasks,
          ),
        );
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _historyBusy = false;
        _historyNote = Fa.clipboardHistoryFailed;
      });
    }
  }

  Future<void> _submit() async {
    final typed = _field.text.trim();
    final fromField = _fieldUrls();
    if (typed.isNotEmpty && fromField.isEmpty) {
      setState(() => _error = Fa.invalidLink);
      return;
    }
    final chosen = <String>[
      for (final link in _links)
        if (link.selected && !link.blocked) link.url,
    ];
    for (final url in fromField) {
      if (urlIsBlocked(url, widget.controller.tasks)) {
        setState(() => _error = Fa.alreadyQueued);
        return;
      }
      if (!chosen.contains(url)) chosen.add(url);
    }
    if (chosen.isEmpty) return;
    setState(() => _busy = true);
    await widget.controller.addUrls(chosen);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final gutter = pageGutter(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        gutter,
        0,
        gutter,
        AppSpace.s16 + bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(Fa.add, style: Theme.of(context).textTheme.titleMedium),
          if (widget.showClipboardHistory) ...[
            const SizedBox(height: AppSpace.s12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton(
                onPressed: _historyBusy ? null : _loadHistory,
                child: const Text(Fa.clipboardHistory),
              ),
            ),
          ],
          if (_historyNote != null) ...[
            const SizedBox(height: AppSpace.s12),
            Text(
              _historyNote!,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.meta,
              ),
            ),
          ],
          const SizedBox(height: AppSpace.s12),
          if (_nothingFound)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpace.s12),
              child: Text(
                Fa.noLink,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.meta,
                ),
              ),
            ),
          if (_links.isNotEmpty)
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final link in _links)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: link.selected && !link.blocked,
                      onChanged: link.blocked
                          ? null
                          : (value) => setState(() {
                              link.selected = value ?? false;
                            }),
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        link.url,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: link.blocked ? AppColors.meta : AppColors.ink,
                        ),
                      ),
                      subtitle: link.blocked
                          ? const Text(
                              Fa.alreadyQueued,
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.4,
                                color: AppColors.meta,
                              ),
                            )
                          : null,
                    ),
                ],
              ),
            ),
          const SizedBox(height: AppSpace.s12),
          TextField(
            controller: _field,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.left,
            keyboardType: TextInputType.url,
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              labelText: Fa.linkLabel,
              hintText: Fa.linkHint,
              errorText: _error,
            ),
          ),
          const SizedBox(height: AppSpace.s16),
          FilledButton(
            onPressed: _busy || _count == 0 ? null : _submit,
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text('${Fa.add} (${toPersianDigits('$_count')})'),
          ),
        ],
      ),
    );
  }
}

class _EditableLink {
  _EditableLink({
    required this.url,
    required this.blocked,
    required this.selected,
  });

  final String url;
  final bool blocked;
  bool selected;
}
