import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.columnWidth = maxWidth,
  });

  static const maxWidth = 720.0;

  final Widget title;
  final Widget body;
  final List<Widget> actions;
  final double columnWidth;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final gutter = pageGutter(context);
    return Scaffold(
      backgroundColor: AppColors.margin,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight + top),
        child: _Column(
          columnWidth,
          AppBar(
            titleSpacing: gutter,
            actionsPadding: EdgeInsetsDirectional.only(
              end: gutter > 12 ? gutter - 12 : 0,
            ),
            title: title,
            actions: actions,
          ),
        ),
      ),
      body: _Column(
        columnWidth,
        ColoredBox(color: AppColors.sheet, child: body),
      ),
    );
  }
}

class _Column extends StatelessWidget {
  const _Column(this.maxWidth, this.child);

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < maxWidth
            ? constraints.maxWidth
            : maxWidth;
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: width,
            height: constraints.maxHeight,
            child: child,
          ),
        );
      },
    );
  }
}
