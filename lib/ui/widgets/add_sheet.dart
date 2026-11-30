import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../domain/add_candidates.dart';
import '../../domain/category.dart';
import '../../domain/download_errors.dart';
import '../../domain/source_links.dart';
import '../../download_controller.dart';
import '../../platform/clipboard_history.dart';
import '../theme.dart';
import 'app_scaffold.dart';

Future<void> showAddSheet(
  BuildContext context,
  DownloadController controller,
) async {
  final data = await Clipboard.getData(Clipboard.kTextPlain);
  if (!context.mounted) return;
  final model = prepareClipboardAdd(
    data?.text,
    controller.tasks,
    torrents: controller.torrentEnabled,
  );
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
  late String _categoryId = _initialCategory();
  XFile? _torrentFile;

  String _initialCategory() {
    for (final category in widget.controller.categories) {
      if (category.id == defaultCategoryId) return category.id;
    }
    if (widget.controller.categories.isEmpty) return defaultCategoryId;
    return widget.controller.categories.first.id;
  }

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
    return selected.length + extra.length + (_torrentFile == null ? 0 : 1);
  }

  List<String> _fieldUrls() {
    final text = _field.text.trim();
    if (text.isEmpty) return const [];
    return collectAddTargets(text, torrents: widget.controller.torrentEnabled);
  }

  Future<void> _pickTorrent() async {
    const group = XTypeGroup(label: 'torrent', extensions: <String>['torrent']);
    final file = await openFile(acceptedTypeGroups: <XTypeGroup>[group]);
    if (!mounted || file == null) return;
    setState(() {
      _torrentFile = file;
      _error = null;
    });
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
          _historyNote = widget.controller.copy.clipboardHistoryOff;
        });
        return;
      }
      if (snapshot.access != ClipboardHistoryAccess.ready) {
        setState(() {
          _historyBusy = false;
          _historyNote = widget.controller.copy.clipboardHistoryFailed;
        });
        return;
      }
      setState(() {
        _historyBusy = false;
        _applyModel(
          prepareClipboardAdd(
            snapshot.texts.join('\n'),
            widget.controller.tasks,
            torrents: widget.controller.torrentEnabled,
          ),
        );
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _historyBusy = false;
        _historyNote = widget.controller.copy.clipboardHistoryFailed;
      });
    }
  }

  Future<void> _submit() async {
    final typed = _field.text.trim();
    final fromField = _fieldUrls();
    final copy = widget.controller.copy;
    if (typed.isNotEmpty && fromField.isEmpty) {
      final magnetOnly =
          !widget.controller.torrentEnabled && infoHashOf(typed) != null;
      setState(() {
        _error = magnetOnly
            ? copy.errorText(DownloadErrors.torrentUnsupported)
            : copy.invalidLink;
      });
      return;
    }
    final chosen = <String>[
      for (final link in _links)
        if (link.selected && !link.blocked) link.url,
    ];
    for (final url in fromField) {
      if (urlIsBlocked(url, widget.controller.tasks)) {
        if (_torrentFile == null) {
          setState(() => _error = copy.alreadyQueued);
          return;
        }
        continue;
      }
      if (!chosen.contains(url)) chosen.add(url);
    }
    if (chosen.isEmpty && _torrentFile == null) return;
    setState(() => _busy = true);
    if (chosen.isNotEmpty) {
      await widget.controller.addUrls(chosen, categoryId: _categoryId);
    }
    final torrent = _torrentFile;
    if (torrent != null) {
      final error = await widget.controller.addTorrentFile(
        torrent.path,
        categoryId: _categoryId,
      );
      if (!mounted) return;
      if (error != null) {
        setState(() {
          _busy = false;
          _error = copy.errorText(error);
        });
        return;
      }
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final copy = widget.controller.copy;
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
          Text(copy.add, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpace.s12),
          Text(copy.category, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpace.s8),
          Wrap(
            spacing: AppSpace.s8,
            runSpacing: AppSpace.s8,
            children: [
              for (final category in widget.controller.categories)
                _CategoryChoice(
                  label: category.name,
                  selected: category.id == _categoryId,
                  onSelected: () => setState(() => _categoryId = category.id),
                ),
            ],
          ),
          if (widget.showClipboardHistory) ...[
            const SizedBox(height: AppSpace.s12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton(
                onPressed: _historyBusy ? null : _loadHistory,
                child: Text(copy.clipboardHistory),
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
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s12),
              child: Text(
                copy.noLink,
                style: const TextStyle(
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
                          ? Text(
                              copy.alreadyQueued,
                              style: const TextStyle(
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
              labelText: copy.linkLabel,
              hintText: copy.linkHint,
              errorText: _error == null ? null : copy.errorText(_error),
            ),
          ),
          if (widget.controller.torrentEnabled) ...[
            const SizedBox(height: AppSpace.s8),
            Row(
              children: [
                Flexible(
                  child: TextButton(
                    onPressed: _busy ? null : _pickTorrent,
                    child: Text(
                      _torrentFile == null
                          ? copy.torrentFile
                          : p.basename(_torrentFile!.path),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: _torrentFile == null
                          ? null
                          : TextDirection.ltr,
                    ),
                  ),
                ),
                if (_torrentFile != null)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() => _torrentFile = null),
                    child: Text(copy.dismiss),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpace.s16),
          FilledButton(
            onPressed: _busy || _count == 0 ? null : _submit,
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text('${copy.add} (${copy.digits('$_count')})'),
          ),
        ],
      ),
    );
  }
}

class _CategoryChoice extends StatelessWidget {
  const _CategoryChoice({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final child = Text(label);
    final button = selected
        ? FilledButton(onPressed: onSelected, child: child)
        : OutlinedButton(onPressed: onSelected, child: child);
    return Semantics(selected: selected, child: button);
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
