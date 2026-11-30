import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/byte_format.dart';
import '../../domain/download_status.dart';
import '../../domain/url_parser.dart';
import '../../nearby/nearby_controller.dart';
import '../../nearby/nearby_models.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/app_scaffold.dart';

class NearbyQueuePage extends StatefulWidget {
  const NearbyQueuePage({
    super.key,
    required this.nearby,
    required this.device,
    required this.copy,
  });

  final NearbyController nearby;
  final PairedDevice device;
  final AppCopy copy;

  @override
  State<NearbyQueuePage> createState() => _NearbyQueuePageState();
}

class _NearbyQueuePageState extends State<NearbyQueuePage> {
  final _url = TextEditingController();
  List<RemoteTask>? _tasks;
  String? _error;
  String? _fieldError;
  var _loading = true;
  var _sending = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final tasks = await widget.nearby.fetchQueue(widget.device);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _tasks = tasks;
      _error = tasks == null ? widget.copy.deviceUnreachable : null;
    });
  }

  Future<void> _send() async {
    final text = _url.text.trim();
    if (text.isEmpty) return;
    if (!isHttpUrl(text)) {
      setState(() => _fieldError = widget.copy.invalidLink);
      return;
    }
    setState(() {
      _sending = true;
      _fieldError = null;
    });
    final result = await widget.nearby.sendUrl(widget.device, text);
    if (!mounted) return;
    setState(() => _sending = false);
    switch (result) {
      case NearbySendResult.sent:
        _url.clear();
        _snack(widget.copy.sentToQueue);
        await _load();
        break;
      case NearbySendResult.duplicate:
        setState(() => _fieldError = widget.copy.alreadyQueued);
        break;
      case NearbySendResult.invalid:
        setState(() => _fieldError = widget.copy.invalidLink);
        break;
      case NearbySendResult.unreachable:
        _snack(widget.copy.deviceUnreachable);
        break;
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    final gutter = pageGutter(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final tasks = _tasks ?? const <RemoteTask>[];
    return AppScaffold(
      title: Text(widget.device.name),
      actions: [
        IconButton(
          tooltip: copy.refresh,
          onPressed: _loading ? null : () => unawaited(_load()),
          icon: const Icon(Icons.refresh),
        ),
      ],
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : tasks.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpace.s24),
                        child: Text(
                          _error ?? copy.remoteEmpty,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: AppColors.meta,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        gutter,
                        AppSpace.s16,
                        gutter,
                        AppSpace.s16,
                      ),
                      itemCount: tasks.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpace.s12),
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return _RemoteRow(task: task, copy: copy);
                      },
                    ),
            ),
            if (_error != null && tasks.isNotEmpty)
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  gutter,
                  0,
                  gutter,
                  AppSpace.s8,
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.danger,
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                gutter,
                AppSpace.s8,
                gutter,
                AppSpace.s16 + bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _url,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                    keyboardType: TextInputType.url,
                    onChanged: (_) {
                      if (_fieldError != null) {
                        setState(() => _fieldError = null);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: copy.linkLabel,
                      hintText: copy.linkHint,
                      errorText: _fieldError,
                    ),
                  ),
                  const SizedBox(height: AppSpace.s12),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton(
                      onPressed: _sending ? null : _send,
                      child: Text(copy.sendToQueue),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RemoteRow extends StatelessWidget {
  const _RemoteRow({required this.task, required this.copy});

  final RemoteTask task;
  final AppCopy copy;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          task.fileName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 16,
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: AppSpace.s4),
        Text(
          _statusText(task.status, copy),
          style: const TextStyle(
            fontSize: 12,
            height: 1.4,
            color: AppColors.meta,
          ),
        ),
        const SizedBox(height: AppSpace.s4),
        Text(
          formatProgress(
            task.bytesReceived,
            task.totalBytes,
            language: copy.language,
          ),
          style: const TextStyle(
            fontSize: 12,
            height: 1.4,
            color: AppColors.meta,
          ),
        ),
      ],
    );
  }
}

String _statusText(String status, AppCopy copy) {
  for (final value in DownloadStatus.values) {
    if (value.name == status) return statusLabel(value, copy);
  }
  return copy.queued;
}
