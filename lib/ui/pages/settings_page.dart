import 'package:material_ui/material_ui.dart';

import '../../domain/byte_format.dart';
import '../../download_controller.dart';
import '../strings.dart';
import '../theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.controller});

  final DownloadController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final label = controller.location?.label ?? '';
        return Scaffold(
          appBar: AppBar(title: const Text(Fa.settings)),
          body: ListView(
            padding: const EdgeInsets.all(AppSpace.s16),
            children: [
              Text(Fa.saveFolder, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpace.s8),
              Text(
                label,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.left,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: AppSpace.s8),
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
                children: [
                  for (var value = 1; value <= 5; value++)
                    ChoiceChip(
                      label: Text(toPersianDigits('$value')),
                      selected: controller.settings.maxConcurrent == value,
                      onSelected: (_) => controller.setMaxConcurrent(value),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
