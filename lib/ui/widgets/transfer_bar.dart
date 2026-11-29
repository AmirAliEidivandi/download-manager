import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class TransferBar extends StatelessWidget {
  const TransferBar({super.key, required this.value, required this.color});

  // null while the size is still unknown and the transfer is moving
  final double? value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final settled = reduceMotion && value == null ? 0.0 : value;
    return Semantics(
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(3)),
        child: SizedBox(
          height: 6,
          width: double.infinity,
          child: ColoredBox(
            color: AppColors.track,
            child: settled == null
                ? const LinearProgressIndicator(minHeight: 6)
                : Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: settled.clamp(0, 1).toDouble(),
                      heightFactor: 1,
                      child: ColoredBox(color: color),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
