import 'dart:io';

abstract class ByteWriter {
  Future<void> add(List<int> data);
  Future<void> close();
}

abstract class DownloadDestination {
  Future<int> partialLength();
  Future<ByteWriter> openWriter({required bool truncate});
  Future<void> commit();
  Future<void> discard();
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
  Future<void> commit() async {
    if (!await partialFile.exists()) {
      throw StateError('partial file is missing');
    }
    if (await finalFile.exists()) {
      await finalFile.delete();
    }
    await partialFile.rename(finalFile.path);
  }

  @override
  Future<void> discard() async {
    if (await partialFile.exists()) {
      await partialFile.delete();
    }
  }
}

class _RandomAccessWriter implements ByteWriter {
  _RandomAccessWriter(this._handle);

  final RandomAccessFile _handle;

  @override
  Future<void> add(List<int> data) => _handle.writeFrom(data);

  @override
  Future<void> close() => _handle.close();
}
