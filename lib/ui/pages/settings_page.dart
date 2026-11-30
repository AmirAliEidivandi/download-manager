import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/byte_format.dart';
import '../../download_controller.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/app_scaffold.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.controller,
    this.showBrowserSettings,
  });

  final DownloadController controller;
  final bool? showBrowserSettings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final label = controller.location?.label ?? '';
        final gutter = pageGutter(context);
        final showBrowser = showBrowserSettings ?? Platform.isWindows;
        return AppScaffold(
          title: const Text(Fa.settings),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                gutter,
                AppSpace.s16,
                gutter,
                AppSpace.s24,
              ),
              children: [
                Text(
                  Fa.saveFolder,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpace.s8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.field,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.s12),
                    child: SelectableText(
                      label,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.s12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton(
                    onPressed: controller.changeSaveLocation,
                    child: const Text(Fa.changeFolder),
                  ),
                ),
                const SizedBox(height: AppSpace.s24),
                Text(
                  Fa.concurrency,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpace.s12),
                Wrap(
                  spacing: AppSpace.s8,
                  runSpacing: AppSpace.s8,
                  children: [
                    for (var value = 1; value <= 5; value++)
                      _ConcurrencyChoice(
                        key: ValueKey('concurrent-$value'),
                        value: value,
                        selected: controller.settings.maxConcurrent == value,
                        onSelected: () => controller.setMaxConcurrent(value),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.s24),
                Text(
                  Fa.connectionsPerFile,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpace.s12),
                Wrap(
                  spacing: AppSpace.s8,
                  runSpacing: AppSpace.s8,
                  children: [
                    for (var value = 1; value <= 8; value++)
                      _ConcurrencyChoice(
                        key: ValueKey('connections-$value'),
                        value: value,
                        selected:
                            controller.settings.connectionsPerFile == value,
                        onSelected: () =>
                            controller.setConnectionsPerFile(value),
                      ),
                  ],
                ),
                if (showBrowser) ...[
                  const SizedBox(height: AppSpace.s24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          Fa.browserReceive,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Switch(
                        value: controller.settings.acceptBrowser,
                        onChanged: (value) {
                          controller.setAcceptBrowser(value);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s8),
                  const Text(
                    Fa.browserReceiveHint,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppColors.meta,
                    ),
                  ),
                  const SizedBox(height: AppSpace.s12),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.field,
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(AppSpace.s12),
                      child: SelectableText(
                        Fa.browserAddress,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                  if (controller.browserBindFailed) ...[
                    const SizedBox(height: AppSpace.s8),
                    const Text(
                      Fa.browserPortBusy,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: AppColors.warning,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpace.s24),
                  Text(
                    Fa.browserToken,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpace.s8),
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.field,
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpace.s12),
                      child: SelectableText(
                        controller.settings.browserToken,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s12),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton(
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: controller.settings.browserToken),
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text(Fa.tokenCopied)),
                        );
                      },
                      child: const Text(Fa.copyToken),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ConcurrencyChoice extends StatelessWidget {
  const _ConcurrencyChoice({
    super.key,
    required this.value,
    required this.selected,
    required this.onSelected,
  });

  final int value;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final digit = toPersianDigits('$value');
    final child = Text(
      digit,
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
