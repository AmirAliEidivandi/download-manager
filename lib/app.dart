import 'package:material_ui/material_ui.dart';

import 'domain/app_settings.dart';
import 'download_controller.dart';
import 'nearby/nearby_controller.dart';
import 'ui/pages/home_page.dart';
import 'ui/theme.dart';

class DownloadApp extends StatelessWidget {
  const DownloadApp({super.key, required this.controller, this.nearby});

  final DownloadController controller;
  final NearbyController? nearby;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final persian = controller.settings.language != AppLanguage.en;
        return MaterialApp(
          title: controller.copy.appName,
          debugShowCheckedModeBanner: false,
          locale: persian ? const Locale('fa', 'IR') : const Locale('en'),
          supportedLocales: const [Locale('fa', 'IR'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: buildAppTheme(),
          builder: (context, child) {
            return Directionality(
              textDirection: persian ? TextDirection.rtl : TextDirection.ltr,
              child: ColoredBox(
                color: AppColors.margin,
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          home: HomePage(controller: controller, nearby: nearby),
        );
      },
    );
  }
}
