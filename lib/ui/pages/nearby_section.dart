import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/byte_format.dart';
import '../../nearby/nearby_controller.dart';
import '../../nearby/pairing_code.dart';
import '../strings.dart';
import '../theme.dart';
import 'nearby_queue_page.dart';

class NearbySettings extends StatelessWidget {
  const NearbySettings({super.key, required this.nearby});

  final NearbyController nearby;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: nearby,
      builder: (context, _) => _NearbyBody(nearby: nearby),
    );
  }
}

class _NearbyBody extends StatefulWidget {
  const _NearbyBody({required this.nearby});

  final NearbyController nearby;

  @override
  State<_NearbyBody> createState() => _NearbyBodyState();
}

class _NearbyBodyState extends State<_NearbyBody> {
  final _code = TextEditingController();
  String? _error;
  var _pairing = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _pair() async {
    setState(() {
      _pairing = true;
      _error = null;
    });
    final result = await widget.nearby.pairWithCode(_code.text);
    if (!mounted) return;
    setState(() {
      _pairing = false;
      _error = _pairMessage(result);
      if (result == NearbyPairResult.paired) _code.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final nearby = widget.nearby;
    final code = nearby.pairingCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(Fa.nearbyDevices, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpace.s8),
        const Text(
          Fa.discoverableHint,
          style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.meta),
        ),
        const SizedBox(height: AppSpace.s12),
        Row(
          children: [
            const Expanded(
              child: Text(
                Fa.discoverable,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: AppColors.ink,
                ),
              ),
            ),
            Switch(
              value: nearby.discoverable,
              onChanged: nearby.busy
                  ? null
                  : (value) => unawaited(nearby.setDiscoverable(value)),
            ),
          ],
        ),
        if (nearby.discoverable && code != null) ...[
          const SizedBox(height: AppSpace.s8),
          Text(
            Fa.pairingCodeLabel,
            style: Theme.of(context).textTheme.bodySmall,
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
                toPersianDigits(code),
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 22,
                  height: 1.4,
                  letterSpacing: 4,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
          if (nearby.deviceName != null) ...[
            const SizedBox(height: AppSpace.s8),
            Text(
              nearby.deviceName!,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                color: AppColors.meta,
              ),
            ),
          ],
        ],
        if (nearby.listenState == NearbyListenState.failed) ...[
          const SizedBox(height: AppSpace.s8),
          const Text(
            Fa.listenFailed,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: AppColors.danger,
            ),
          ),
        ],
        if (nearby.discoverable &&
            nearby.listenState == NearbyListenState.listening &&
            !nearby.hasPrivateLan) ...[
          const SizedBox(height: AppSpace.s8),
          const Text(
            Fa.noLan,
            style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.meta),
          ),
        ],
        const SizedBox(height: AppSpace.s12),
        TextField(
          controller: _code,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.left,
          keyboardType: TextInputType.number,
          inputFormatters: const [_CodeFormatter()],
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          decoration: InputDecoration(
            labelText: Fa.otherDeviceCode,
            errorText: _error,
          ),
        ),
        const SizedBox(height: AppSpace.s12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton(
            onPressed: _pairing || nearby.busy ? null : _pair,
            child: const Text(Fa.pairAction),
          ),
        ),
        const SizedBox(height: AppSpace.s16),
        if (nearby.peers.isEmpty)
          const Text(
            Fa.noPairedDevices,
            style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.meta),
          )
        else
          for (final device in nearby.peers)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    device.name,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  Wrap(
                    spacing: AppSpace.s8,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) => NearbyQueuePage(
                                nearby: nearby,
                                device: device,
                              ),
                            ),
                          );
                        },
                        child: const Text(Fa.viewQueue),
                      ),
                      TextButton(
                        onPressed: () =>
                            unawaited(nearby.removePeer(device.id)),
                        child: const Text(Fa.delete),
                      ),
                    ],
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

String? _pairMessage(NearbyPairResult result) {
  switch (result) {
    case NearbyPairResult.paired:
      return null;
    case NearbyPairResult.invalidCode:
      return Fa.codeInvalid;
    case NearbyPairResult.notFound:
      return Fa.pairNotFound;
    case NearbyPairResult.rejected:
      return Fa.pairFailed;
    case NearbyPairResult.unavailable:
      return Fa.listenFailed;
  }
}

class _CodeFormatter extends TextInputFormatter {
  const _CodeFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue value,
  ) {
    final digits = normalizePairingCode(value.text)
        .replaceAll(RegExp(r'\D'), '');
    final next = digits.length > 6 ? digits.substring(0, 6) : digits;
    return TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }
}
