import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/app_settings.dart';
import '../../domain/category.dart';
import '../../download_controller.dart';
import '../../nearby/nearby_controller.dart';
import '../theme.dart';
import '../widgets/app_scaffold.dart';
import 'nearby_section.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.controller,
    this.showBrowserSettings,
    this.nearby,
  });

  final DownloadController controller;
  final bool? showBrowserSettings;
  final NearbyController? nearby;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final copy = controller.copy;
        final label = controller.location?.label ?? '';
        final gutter = pageGutter(context);
        final showBrowser = showBrowserSettings ?? Platform.isWindows;
        return AppScaffold(
          title: Text(copy.settings),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                gutter,
                AppSpace.s8,
                gutter,
                AppSpace.s24,
              ),
              children: [
                _SettingRow(
                  title: copy.saveFolder,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(
                        label,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
                        style: AppText.path,
                      ),
                      const SizedBox(height: AppSpace.s8),
                      OutlinedButton(
                        onPressed: controller.changeSaveLocation,
                        child: Text(copy.changeFolder),
                      ),
                    ],
                  ),
                ),
                _SettingRow(
                  title: copy.concurrency,
                  child: Wrap(
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.s8,
                    children: [
                      for (var value = 1; value <= 5; value++)
                        _ChoiceButton(
                          key: ValueKey('concurrent-$value'),
                          label: copy.digits('$value'),
                          selected: controller.settings.maxConcurrent == value,
                          onSelected: () => controller.setMaxConcurrent(value),
                        ),
                    ],
                  ),
                ),
                _SettingRow(
                  title: copy.connectionsPerFile,
                  child: Wrap(
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.s8,
                    children: [
                      for (var value = 1; value <= 8; value++)
                        _ChoiceButton(
                          key: ValueKey('connections-$value'),
                          label: copy.digits('$value'),
                          selected:
                              controller.settings.connectionsPerFile == value,
                          onSelected: () =>
                              controller.setConnectionsPerFile(value),
                        ),
                    ],
                  ),
                ),
                if (showBrowser) ...[
                  _SettingRow(
                    title: copy.browserReceive,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Switch(
                          value: controller.settings.acceptBrowser,
                          onChanged: controller.setAcceptBrowser,
                        ),
                        Text(
                          copy.browserReceiveHint,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.5,
                            color: AppColors.meta,
                          ),
                        ),
                        const SizedBox(height: AppSpace.s8),
                        SelectableText(
                          copy.browserAddress,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.left,
                          style: AppText.path,
                        ),
                        if (controller.browserBindFailed) ...[
                          const SizedBox(height: AppSpace.s8),
                          Text(
                            copy.browserPortBusy,
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.5,
                              color: AppColors.warning,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  _SettingRow(
                    title: copy.browserToken,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SelectableText(
                          controller.settings.browserToken,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.left,
                          style: AppText.path,
                        ),
                        const SizedBox(height: AppSpace.s8),
                        OutlinedButton(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text: controller.settings.browserToken,
                              ),
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(copy.tokenCopied)),
                            );
                          },
                          child: Text(copy.copyToken),
                        ),
                      ],
                    ),
                  ),
                ],
                _SettingRow(
                  title: copy.speedLimit,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpace.s12,
                        runSpacing: AppSpace.s8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(
                            width: 96,
                            child: _SpeedLimitField(
                              key: const ValueKey('speed-limit'),
                              value: controller.settings.speedLimitKbps,
                              digits: copy.digits,
                              onChanged: controller.setSpeedLimitKbps,
                            ),
                          ),
                          Text(
                            copy.speedUnit,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        copy.speedUnlimited,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.45,
                          color: AppColors.meta,
                        ),
                      ),
                    ],
                  ),
                ),
                _SettingRow(
                  title: copy.languageLabel,
                  child: Wrap(
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.s8,
                    children: [
                      _ChoiceButton(
                        key: const ValueKey('language-fa'),
                        label: copy.persian,
                        selected:
                            controller.settings.language == AppLanguage.fa,
                        onSelected: () =>
                            controller.setLanguage(AppLanguage.fa),
                      ),
                      _ChoiceButton(
                        key: const ValueKey('language-en'),
                        label: copy.english,
                        selected:
                            controller.settings.language == AppLanguage.en,
                        onSelected: () =>
                            controller.setLanguage(AppLanguage.en),
                      ),
                    ],
                  ),
                ),
                _SettingRow(
                  title: copy.categories,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpace.s8,
                        runSpacing: AppSpace.s8,
                        children: [
                          for (final category in controller.categories)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.line),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      start: 12,
                                    ),
                                    child: Text(
                                      category.name,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        _renameCategory(context, category),
                                    child: Text(copy.rename),
                                  ),
                                  if (category.id != defaultCategoryId)
                                    TextButton(
                                      onPressed: () =>
                                          _deleteCategory(context, category),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppColors.danger,
                                      ),
                                      child: Text(copy.delete),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.s8),
                      OutlinedButton(
                        onPressed: () => _addCategory(context),
                        child: Text(copy.addCategory),
                      ),
                    ],
                  ),
                ),
                if (nearby != null) ...[
                  const SizedBox(height: AppSpace.s16),
                  NearbySettings(nearby: nearby!, copy: copy),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _addCategory(BuildContext context) async {
    final name = await _askName(context, controller.copy.addCategory);
    if (name == null || normalizeCategoryName(name) == null) return;
    final added = await controller.addCategory(name);
    if (!added && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(controller.copy.categoryExists)));
    }
  }

  Future<void> _renameCategory(
    BuildContext context,
    DownloadCategory category,
  ) async {
    final name = await _askName(
      context,
      controller.copy.rename,
      initial: category.name,
    );
    if (name == null || normalizeCategoryName(name) == null) return;
    final renamed = await controller.renameCategory(category.id, name);
    if (!renamed && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(controller.copy.categoryExists)));
    }
  }

  Future<void> _deleteCategory(
    BuildContext context,
    DownloadCategory category,
  ) async {
    final copy = controller.copy;
    final fallback = controller.categoryName(defaultCategoryId);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(copy.deleteCategory),
          content: Text(copy.movedToCategory(fallback)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(copy.dismiss),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(copy.delete),
            ),
          ],
        );
      },
    );
    if (confirmed == true) await controller.deleteCategory(category.id);
  }

  Future<String?> _askName(
    BuildContext context,
    String title, {
    String initial = '',
  }) {
    return showDialog<String>(
      context: context,
      builder: (context) => _NameDialog(
        title: title,
        initial: initial,
        label: controller.copy.categoryName,
        dismiss: controller.copy.dismiss,
        confirm: controller.copy.add,
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const titleStyle = TextStyle(
      fontSize: 16,
      height: 1.4,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 520) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: titleStyle),
                  const SizedBox(height: AppSpace.s8),
                  child,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 176,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(title, style: titleStyle),
                  ),
                ),
                const SizedBox(width: AppSpace.s16),
                Expanded(child: child),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({
    required this.title,
    required this.initial,
    required this.label,
    required this.dismiss,
    required this.confirm,
  });

  final String title;
  final String initial;
  final String label;
  final String dismiss;
  final String confirm;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _field = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _field,
        autofocus: true,
        decoration: InputDecoration(labelText: widget.label),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(widget.dismiss),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _field.text),
          child: Text(widget.confirm),
        ),
      ],
    );
  }
}

class _SpeedLimitField extends StatefulWidget {
  const _SpeedLimitField({
    super.key,
    required this.value,
    required this.digits,
    required this.onChanged,
  });

  final int value;
  final String Function(String value) digits;
  final ValueChanged<int> onChanged;

  @override
  State<_SpeedLimitField> createState() => _SpeedLimitFieldState();
}

class _SpeedLimitFieldState extends State<_SpeedLimitField> {
  late final TextEditingController _field = TextEditingController(
    text: widget.digits('${widget.value}'),
  );

  @override
  void didUpdateWidget(covariant _SpeedLimitField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.digits('${widget.value}');
    if (widget.value != oldWidget.value && _field.text != next) {
      _field.text = next;
    }
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _commit(String raw) {
    final parsed = parseSpeedKbps(raw);
    if (parsed == null) {
      _field.text = widget.digits('${widget.value}');
      return;
    }
    widget.onChanged(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _field,
      keyboardType: TextInputType.number,
      onSubmitted: _commit,
      onEditingComplete: () => _commit(_field.text),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final child = Text(
      label,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );
    final button = selected
        ? FilledButton(
            onPressed: onSelected,
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: child,
          )
        : OutlinedButton(
            onPressed: onSelected,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: child,
          );
    return Semantics(selected: selected, child: button);
  }
}
