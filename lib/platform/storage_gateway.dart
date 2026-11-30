import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/app_settings.dart';
import '../domain/download_errors.dart';
import '../engine/download_destination.dart';
import 'windows_files.dart';

abstract class StorageGateway {
  Future<SaveLocation> defaultLocation();
  Future<SaveLocation?> pickLocation();
  Future<String?> prepareForDownload(String locator);
  Future<bool> exists(String locator, String name);
  Future<int> partialLength(String locator, String name);
  Future<void> deleteFile(String locator, String name);
  Future<void> deletePartial(String locator, String name);
  Future<void> openFile(String locator, String name);
  Future<void> showInFolder(String locator, String name);
  Future<DownloadDestination> destination(String locator, String name);
  Future<void> setDownloadsActive(bool active);

  Future<bool> hasPartial(String locator, String name) async {
    if (await exists(locator, '$name.part')) return true;
    for (var index = 0; index < 8; index++) {
      if (await exists(locator, '$name.part.$index')) return true;
    }
    return false;
  }
}

class FilesystemStorageGateway extends StorageGateway {
  @override
  Future<SaveLocation> defaultLocation() async {
    final downloads = await getDownloadsDirectory();
    final directory = downloads ?? await getApplicationDocumentsDirectory();
    return SaveLocation(
      locator: 'path:${directory.path}',
      label: directory.path,
    );
  }

  @override
  Future<SaveLocation?> pickLocation() async {
    final picked = await getDirectoryPath(confirmButtonText: 'انتخاب');
    if (picked == null || picked.isEmpty) return null;
    return SaveLocation(locator: 'path:$picked', label: picked);
  }

  @override
  Future<String?> prepareForDownload(String locator) async => null;

  @override
  Future<bool> exists(String locator, String name) async {
    return File(_file(locator, name)).exists();
  }

  @override
  Future<int> partialLength(String locator, String name) async {
    final partial = File(_file(locator, '$name.part'));
    if (!await partial.exists()) return 0;
    return partial.length();
  }

  @override
  Future<void> deleteFile(String locator, String name) async {
    final file = File(_file(locator, name));
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> deletePartial(String locator, String name) async {
    final partial = File(_file(locator, '$name.part'));
    if (await partial.exists()) await partial.delete();
    final directory = Directory(filesystemPath(locator));
    if (!await directory.exists()) return;
    final prefix = '$name.part.';
    await for (final entity in directory.list()) {
      if (entity is! File) continue;
      if (p.basename(entity.path).startsWith(prefix)) {
        await entity.delete();
      }
    }
  }

  @override
  Future<void> openFile(String locator, String name) async {
    final path = await _existingPath(locator, name);
    openWindowsPath(path);
  }

  @override
  Future<void> showInFolder(String locator, String name) async {
    final path = await _existingPath(locator, name);
    revealWindowsPath(path);
  }

  Future<String> _existingPath(String locator, String name) async {
    final path = _file(locator, name);
    if (await File(path).exists() || await Directory(path).exists()) {
      return path;
    }
    throw StateError('missing');
  }

  @override
  Future<DownloadDestination> destination(String locator, String name) async {
    return FileDownloadDestination(File(_file(locator, name)));
  }

  @override
  Future<void> setDownloadsActive(bool active) async {
    if (!Platform.isWindows) return;
    try {
      await const MethodChannel('com.downloadmanager.app/window')
          .invokeMethod<void>('setDownloadsActive', active);
    } on MissingPluginException {
      // the runner channel exists only in the windows desktop build
    }
  }

  String _file(String locator, String name) {
    return p.join(filesystemPath(locator), name);
  }
}

String filesystemPath(String locator) {
  const prefix = 'path:';
  if (!locator.startsWith(prefix)) {
    throw ArgumentError('not a filesystem locator');
  }
  return locator.substring(prefix.length);
}

class AndroidStorageGateway extends StorageGateway {
  AndroidStorageGateway([MethodChannel? channel])
    : _channel =
          channel ?? const MethodChannel('com.downloadmanager.app/platform');

  final MethodChannel _channel;

  @override
  Future<SaveLocation> defaultLocation() async {
    final raw = await _channel.invokeMapMethod<String, String>(
      'defaultLocation',
    );
    final locator = raw?['locator'];
    final label = raw?['label'];
    if (locator == null || locator.isEmpty) {
      throw StateError('android save location is missing');
    }
    return SaveLocation(locator: locator, label: label ?? locator);
  }

  @override
  Future<SaveLocation?> pickLocation() async {
    final raw = await _channel.invokeMapMethod<String, String>('pickFolder');
    if (raw == null) return null;
    final locator = raw['locator'];
    if (locator == null || locator.isEmpty) return null;
    return SaveLocation(
      locator: locator,
      label: raw['label'] ?? 'پوشه انتخاب‌شده',
    );
  }

  @override
  Future<String?> prepareForDownload(String locator) async {
    if (!locator.startsWith('path:')) return null;
    final granted = await _channel.invokeMethod<bool>('ensureLegacyPermission');
    if (granted == false) return DownloadErrors.storagePermission;
    return null;
  }

  @override
  Future<bool> exists(String locator, String name) async {
    final found = await _channel.invokeMethod<bool>('exists', {
      'locator': locator,
      'fileName': name,
    });
    return found ?? false;
  }

  @override
  Future<int> partialLength(String locator, String name) async {
    final length = await _channel.invokeMethod<int>('partialLength', {
      'locator': locator,
      'fileName': name,
    });
    return length ?? 0;
  }

  @override
  Future<void> deleteFile(String locator, String name) {
    return _channel.invokeMethod('deleteFile', {
      'locator': locator,
      'fileName': name,
    });
  }

  @override
  Future<void> deletePartial(String locator, String name) {
    return _channel.invokeMethod('discard', {
      'locator': locator,
      'fileName': name,
    });
  }

  @override
  Future<void> openFile(String locator, String name) {
    return _channel.invokeMethod('openFile', {
      'locator': locator,
      'fileName': name,
    });
  }

  @override
  Future<void> showInFolder(String locator, String name) {
    return _channel.invokeMethod('showInFolder', {
      'locator': locator,
      'fileName': name,
    });
  }

  @override
  Future<DownloadDestination> destination(String locator, String name) async {
    return AndroidDownloadDestination(_channel, locator, name);
  }

  @override
  Future<void> setDownloadsActive(bool active) {
    return _channel.invokeMethod(active ? 'startForeground' : 'stopForeground');
  }
}

class AndroidDownloadDestination implements DownloadDestination {
  AndroidDownloadDestination(this._channel, this.locator, this.fileName);

  final MethodChannel _channel;
  final String locator;
  final String fileName;
  String? _session;

  @override
  Future<int> partialLength() async {
    final length = await _channel.invokeMethod<int>('partialLength', {
      'locator': locator,
      'fileName': fileName,
    });
    return length ?? 0;
  }

  @override
  Future<ByteWriter> openWriter({required bool truncate}) async {
    final session = await _channel.invokeMethod<String>('openPartial', {
      'locator': locator,
      'fileName': fileName,
      'truncate': truncate,
    });
    if (session == null || session.isEmpty) {
      throw StateError('partial file was not opened');
    }
    _session = session;
    return _ChannelWriter(_channel, session);
  }

  bool _stitched = false;

  @override
  Future<int> segmentLength(int index) async {
    final length = await _channel.invokeMethod<int>('segmentLength', {
      'locator': locator,
      'fileName': fileName,
      'index': index,
    });
    return length ?? 0;
  }

  @override
  Future<ByteWriter> openSegment(int index, {required int truncateTo}) async {
    final session = await _channel.invokeMethod<String>('openSegment', {
      'locator': locator,
      'fileName': fileName,
      'index': index,
      'truncateTo': truncateTo,
    });
    if (session == null || session.isEmpty) {
      throw StateError('segment file was not opened');
    }
    _session = session;
    return _ChannelWriter(_channel, session);
  }

  @override
  Future<void> stitchSegments(int count) async {
    await _channel.invokeMethod<void>('stitchSegments', {
      'locator': locator,
      'fileName': fileName,
      'count': count,
    });
    _stitched = true;
    _session = null;
  }

  @override
  Future<void> commit() {
    if (_stitched) {
      return _channel.invokeMethod('commitPartial', {
        'locator': locator,
        'fileName': fileName,
      });
    }
    return _channel.invokeMethod('commit', {'session': _session});
  }

  @override
  Future<void> discard() {
    _stitched = false;
    return _channel.invokeMethod('discard', {
      'session': _session,
      'locator': locator,
      'fileName': fileName,
    });
  }
}

class _ChannelWriter implements ByteWriter {
  _ChannelWriter(this._channel, this._session);

  final MethodChannel _channel;
  final String _session;
  final _buffer = <int>[];

  @override
  Future<void> add(List<int> data) async {
    _buffer.addAll(data);
    if (_buffer.length >= 256 * 1024) {
      await _flush();
    }
  }

  @override
  Future<void> close() => _flush();

  Future<void> _flush() async {
    if (_buffer.isEmpty) return;
    final bytes = Uint8List.fromList(_buffer);
    _buffer.clear();
    try {
      await _channel.invokeMethod('write', {
        'session': _session,
        'bytes': bytes,
      });
    } on PlatformException catch (error) {
      if (error.code == 'DISK_FULL') {
        throw const FileSystemException(
          'disk full',
          null,
          OSError('no space', 112),
        );
      }
      throw FileSystemException(error.message ?? 'write failed');
    }
  }
}

StorageGateway createStorageGateway() {
  if (Platform.isAndroid) return AndroidStorageGateway();
  return FilesystemStorageGateway();
}
