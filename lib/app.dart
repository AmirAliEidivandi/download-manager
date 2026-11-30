import 'package:material_ui/material_ui.dart';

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
    return MaterialApp(
      title: 'مدیر دانلود',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: buildAppTheme(),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: ColoredBox(
            color: AppColors.margin,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: HomePage(controller: controller, nearby: nearby),
    );
  }
}
