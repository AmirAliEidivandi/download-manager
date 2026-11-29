import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../domain/add_candidates.dart';
import '../../domain/byte_format.dart';
import '../../domain/url_parser.dart';
import '../../download_controller.dart';
import '../strings.dart';
import '../theme.dart';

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
    backgroundColor: AppColors.background,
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
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.s16,
        AppSpace.s16,
        AppSpace.s16,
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
              child: Text(Fa.noLink, style: TextStyle(fontSize: 14)),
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
                      title: Text(
                        link.url,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(fontSize: 12),
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                ],
              ),
            ),
          const SizedBox(height: AppSpace.s12),
          TextField(
            controller: _field,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.left,
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              hintText: Fa.linkHint,
              errorText: _error,
              isDense: true,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpace.s16),
          FilledButton(
            onPressed: _busy || _count == 0 ? null : _submit,
            child: Text('${Fa.add} (${toPersianDigits('$_count')})'),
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
