import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../nearby/nearby_controller.dart';
import '../../nearby/pairing_code.dart';
import '../strings.dart';
import '../theme.dart';
import 'nearby_queue_page.dart';

class NearbySettings extends StatelessWidget {
  const NearbySettings({super.key, required this.nearby, required this.copy});

  final NearbyController nearby;
  final AppCopy copy;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: nearby,
      builder: (context, _) => _NearbyBody(nearby: nearby, copy: copy),
    );
  }
}

class _NearbyBody extends StatefulWidget {
  const _NearbyBody({required this.nearby, required this.copy});

  final NearbyController nearby;
  final AppCopy copy;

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
      _error = _pairMessage(result, widget.copy);
      if (result == NearbyPairResult.paired) _code.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final nearby = widget.nearby;
    final copy = widget.copy;
    final code = nearby.pairingCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          copy.nearbyDevices,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpace.s8),
        Text(
          copy.discoverableHint,
          style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.meta),
        ),
        const SizedBox(height: AppSpace.s12),
        Row(
          children: [
            Expanded(
              child: Text(
                copy.discoverable,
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
            copy.pairingCodeLabel,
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
                copy.digits(code),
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
          Text(
            copy.listenFailed,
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
          Text(
            copy.noLan,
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
            labelText: copy.otherDeviceCode,
            errorText: _error,
          ),
        ),
        const SizedBox(height: AppSpace.s12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton(
            onPressed: _pairing || nearby.busy ? null : _pair,
            child: Text(copy.pairAction),
          ),
        ),
        const SizedBox(height: AppSpace.s16),
        if (nearby.peers.isEmpty)
          Text(
            copy.noPairedDevices,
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
                                copy: copy,
                              ),
                            ),
                          );
                        },
                        child: Text(copy.viewQueue),
                      ),
                      TextButton(
                        onPressed: () =>
                            unawaited(nearby.removePeer(device.id)),
                        child: Text(copy.delete),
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

String? _pairMessage(NearbyPairResult result, AppCopy copy) {
  switch (result) {
    case NearbyPairResult.paired:
      return null;
    case NearbyPairResult.invalidCode:
      return copy.codeInvalid;
    case NearbyPairResult.notFound:
      return copy.pairNotFound;
    case NearbyPairResult.rejected:
      return copy.pairFailed;
    case NearbyPairResult.unavailable:
      return copy.listenFailed;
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
