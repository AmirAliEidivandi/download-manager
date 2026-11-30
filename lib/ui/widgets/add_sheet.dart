import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../domain/add_candidates.dart';
import '../../domain/byte_format.dart';
import '../../domain/download_errors.dart';
import '../../domain/source_links.dart';
import '../../download_controller.dart';
import '../strings.dart';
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
    builder: (context) => AddSheet(model: model, controller: controller),
  );
}

class AddSheet extends StatefulWidget {
  const AddSheet({super.key, required this.model, required this.controller});

  final AddSheetModel model;
  final DownloadController controller;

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
  var _busy = false;
  XFile? _torrentFile;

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

  Future<void> _submit() async {
    final typed = _field.text.trim();
    final fromField = _fieldUrls();
    if (typed.isNotEmpty && fromField.isEmpty) {
      final magnetOnly =
          !widget.controller.torrentEnabled && infoHashOf(typed) != null;
      setState(() {
        _error = magnetOnly
            ? DownloadErrors.torrentUnsupported
            : Fa.invalidLink;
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
          setState(() => _error = Fa.alreadyQueued);
          return;
        }
        continue;
      }
      if (!chosen.contains(url)) chosen.add(url);
    }
    if (chosen.isEmpty && _torrentFile == null) return;
    setState(() => _busy = true);
    if (chosen.isNotEmpty) {
      await widget.controller.addUrls(chosen);
    }
    final torrent = _torrentFile;
    if (torrent != null) {
      final error = await widget.controller.addTorrentFile(torrent.path);
      if (!mounted) return;
      if (error != null) {
        setState(() {
          _busy = false;
          _error = error;
        });
        return;
      }
    }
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
          const SizedBox(height: AppSpace.s12),
          if (widget.model.nothingFound)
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
          if (widget.controller.torrentEnabled) ...[
            const SizedBox(height: AppSpace.s8),
            Row(
              children: [
                Flexible(
                  child: TextButton(
                    onPressed: _busy ? null : _pickTorrent,
                    child: Text(
                      _torrentFile == null
                          ? Fa.torrentFile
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
                    child: const Text(Fa.dismiss),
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
