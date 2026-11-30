import 'dart:io';
import 'dart:typed_data';

abstract class ByteWriter {
  Future<void> add(List<int> data);
  Future<void> close();
}

abstract class DownloadDestination {
  Future<int> partialLength();
  Future<ByteWriter> openWriter({required bool truncate});
  Future<void> commit();
  Future<void> discard();
  Future<int> segmentLength(int index);
  Future<ByteWriter> openSegment(int index, {required int truncateTo});
  Future<void> stitchSegments(int count);
}

class FileDownloadDestination implements DownloadDestination {
  FileDownloadDestination(this.finalFile);

  final File finalFile;

  File get partialFile => File('${finalFile.path}.part');

  @override
  Future<int> partialLength() async {
    if (!await partialFile.exists()) return 0;
    return partialFile.length();
  }

  @override
  Future<ByteWriter> openWriter({required bool truncate}) async {
    await partialFile.parent.create(recursive: true);
    final handle = await partialFile.open(
      mode: truncate ? FileMode.write : FileMode.append,
    );
    if (!truncate) {
      await handle.setPosition(await handle.length());
    }
    return _RandomAccessWriter(handle);
  }

  @override
  Future<int> segmentLength(int index) async {
    final file = _segmentFile(index);
    if (!await file.exists()) return 0;
    return file.length();
  }

  @override
  Future<ByteWriter> openSegment(int index, {required int truncateTo}) async {
    final file = _segmentFile(index);
    await file.parent.create(recursive: true);
    final handle = await file.open(mode: FileMode.append);
    final length = await handle.length();
    final keep = truncateTo < length ? truncateTo : length;
    final clamped = keep < 0 ? 0 : keep;
    await handle.truncate(clamped);
    await handle.setPosition(clamped);
    return _RandomAccessWriter(handle);
  }

  @override
  Future<void> stitchSegments(int count) async {
    await partialFile.parent.create(recursive: true);
    final output = await partialFile.open(mode: FileMode.write);
    try {
      for (var index = 0; index < count; index++) {
        final segment = _segmentFile(index);
        if (!await segment.exists()) {
          throw StateError('segment file is missing');
        }
        final input = await segment.open();
        try {
          final buffer = Uint8List(256 * 1024);
          while (true) {
            final read = await input.readInto(buffer);
            if (read == 0) break;
            await output.writeFrom(buffer, 0, read);
          }
        } finally {
          await input.close();
        }
      }
    } finally {
      await output.close();
    }
  }

  @override
  Future<void> commit() async {
    if (!await partialFile.exists()) {
      throw StateError('partial file is missing');
    }
    if (await finalFile.exists()) {
      await finalFile.delete();
    }
    await partialFile.rename(finalFile.path);
    await _deleteSegmentFiles();
  }

  @override
  Future<void> discard() async {
    if (await partialFile.exists()) {
      await partialFile.delete();
    }
    await _deleteSegmentFiles();
  }

  File _segmentFile(int index) => File('${finalFile.path}.part.$index');

  Future<void> _deleteSegmentFiles() async {
    final parent = finalFile.parent;
    if (!await parent.exists()) return;
    final prefix = '${_baseName(finalFile.path)}.part.';
    await for (final entity in parent.list()) {
      if (entity is! File) continue;
      if (_baseName(entity.path).startsWith(prefix)) {
        await entity.delete();
      }
    }
  }
}

String _baseName(String path) {
  final normalized = path.replaceAll('\\', '/');
  final index = normalized.lastIndexOf('/');
  if (index == -1) return normalized;
  return normalized.substring(index + 1);
}

class _RandomAccessWriter implements ByteWriter {
  _RandomAccessWriter(this._handle);

  final RandomAccessFile _handle;

  @override
  Future<void> add(List<int> data) => _handle.writeFrom(data);

  @override
  Future<void> close() => _handle.close();
}
