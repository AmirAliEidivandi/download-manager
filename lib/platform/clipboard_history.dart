import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';

enum ClipboardHistoryAccess { ready, disabled, unavailable }

class ClipboardHistorySnapshot {
  const ClipboardHistorySnapshot({
    required this.access,
    this.texts = const [],
    this.detail,
  });

  const ClipboardHistorySnapshot.ready(List<String> texts)
    : this(access: ClipboardHistoryAccess.ready, texts: texts);

  const ClipboardHistorySnapshot.disabled()
    : this(access: ClipboardHistoryAccess.disabled);

  const ClipboardHistorySnapshot.unavailable([String? detail])
    : this(access: ClipboardHistoryAccess.unavailable, detail: detail);

  final ClipboardHistoryAccess access;
  final List<String> texts;
  final String? detail;
}

typedef ClipboardHistoryReader = Future<ClipboardHistorySnapshot> Function();

ClipboardHistoryReader clipboardHistoryReader = readClipboardHistory;

Future<ClipboardHistorySnapshot> readClipboardHistory() {
  if (!Platform.isWindows) {
    return Future.value(const ClipboardHistorySnapshot.unavailable());
  }
  return Isolate.run(readClipboardHistoryBlocking);
}

ClipboardHistorySnapshot readClipboardHistoryBlocking() {
  final reader = _WinRtClipboard();
  try {
    return reader.read();
  } on Object catch (error) {
    return ClipboardHistorySnapshot.unavailable('$error');
  } finally {
    reader.dispose();
  }
}

// slots are iinspectable, then the winrt idl order for that interface
const _clipboardStatics2 = '{D2AC1B6A-D29F-554B-B303-F0452345FE02}';
const _asyncInfo = '{00000036-0000-0000-C000-000000000046}';
const _changedMode = 0x80010106;
const _historyDisabled = 2;

class _WinRtClipboard {
  _WinRtClipboard() {
    final combase = DynamicLibrary.open('combase.dll');
    final user32 = DynamicLibrary.open('user32.dll');
    _peekMessage = user32.lookupFunction<_PeekNative, _PeekDart>(
      'PeekMessageW',
    );
    _translateMessage = user32.lookupFunction<_TranslateNative, _TranslateDart>(
      'TranslateMessage',
    );
    _dispatchMessage = user32.lookupFunction<_DispatchNative, _DispatchDart>(
      'DispatchMessageW',
    );
    _roInitialize = combase.lookupFunction<_RoInitNative, _RoInitDart>(
      'RoInitialize',
    );
    _roUninitialize = combase.lookupFunction<_RoUninitNative, _RoUninitDart>(
      'RoUninitialize',
    );
    _createString = combase
        .lookupFunction<_CreateStringNative, _CreateStringDart>(
          'WindowsCreateString',
        );
    _deleteString = combase
        .lookupFunction<_DeleteStringNative, _DeleteStringDart>(
          'WindowsDeleteString',
        );
    _rawBuffer = combase.lookupFunction<_RawBufferNative, _RawBufferDart>(
      'WindowsGetStringRawBuffer',
    );
    _activation = combase.lookupFunction<_RoFactoryNative, _RoFactoryDart>(
      'RoGetActivationFactory',
    );
  }

  late final _PeekDart _peekMessage;
  late final _TranslateDart _translateMessage;
  late final _DispatchDart _dispatchMessage;
  late final _RoInitDart _roInitialize;
  late final _RoUninitDart _roUninitialize;
  late final _CreateStringDart _createString;
  late final _DeleteStringDart _deleteString;
  late final _RawBufferDart _rawBuffer;
  late final _RoFactoryDart _activation;
  var _initialized = false;
  final _handles = <int>[];
  final _pointers = <Pointer<Void>>[];

  ClipboardHistorySnapshot read() {
    // clipboard history refuses an mta caller
    final init = _roInitialize(0) & 0xFFFFFFFF;
    if (_failed(init) && init != _changedMode) {
      throw StateError('RoInitialize $init');
    }
    _initialized = init == 0 || init == 1;
    final className = _hstring(
      'Windows.ApplicationModel.DataTransfer.Clipboard',
    );
    final iid = _guid(_clipboardStatics2);
    final factoryOut = calloc<Pointer<Void>>();
    try {
      final hr = _activation(className, iid, factoryOut);
      if (_failed(hr)) throw StateError('RoGetActivationFactory $hr');
      final factory = factoryOut.value;
      _keep(factory);
      final operation = _outPtr(factory, 6);
      Pointer<Void> result = nullptr;
      Pointer<Void> items = nullptr;
      try {
        if (!_wait(operation)) {
          throw StateError('GetHistoryItemsAsync did not finish');
        }
        result = _outHandle(operation, 8);
        final status = _readInt(result, 6);
        if (status == _historyDisabled) {
          return const ClipboardHistorySnapshot.disabled();
        }
        if (status != 0) {
          throw StateError('clipboard history status $status');
        }
        items = _outPtr(result, 7);
        final count = _readUint(items, 7);
        final format = _hstring('Text');
        final texts = <String>[];
        final limit = count > 30 ? 30 : count;
        for (var index = 0; index < limit; index++) {
          final text = _itemText(items, index, format);
          if (text != null && text.isNotEmpty) texts.add(text);
        }
        return ClipboardHistorySnapshot.ready(texts);
      } finally {
        _release(items);
        _release(operation);
      }
    } finally {
      calloc.free(factoryOut);
      calloc.free(iid);
    }
  }

  String? _itemText(Pointer<Void> items, int index, Pointer<Void> format) {
    var item = nullptr as Pointer<Void>;
    var content = nullptr as Pointer<Void>;
    var operation = nullptr as Pointer<Void>;
    try {
      item = _getAt(items, index);
      content = _outPtr(item, 8);
      if (!_contains(content, format)) return null;
      operation = _outPtr(content, 12);
      if (!_wait(operation)) return null;
      final handle = _takeHandle(operation, 8);
      if (handle == 0) return null;
      _handles.add(handle);
      final raw = _rawBuffer(Pointer<Void>.fromAddress(handle), nullptr);
      if (raw == nullptr) return null;
      return raw.toDartString();
    } finally {
      _release(operation);
      _release(content);
      _release(item);
    }
  }

  bool _contains(Pointer<Void> view, Pointer<Void> format) {
    final out = calloc<Uint8>();
    try {
      final hr = _fn<_ContainsNative>(view, 10).asFunction<_ContainsDart>()(
        view,
        format,
        out,
      );
      if (_failed(hr)) return false;
      return out.value != 0;
    } finally {
      calloc.free(out);
    }
  }

  bool _wait(Pointer<Void> operation) {
    final info = _query(operation, _asyncInfo);
    final message = calloc<Uint8>(64);
    try {
      final deadline = DateTime.now().add(const Duration(seconds: 3));
      while (DateTime.now().isBefore(deadline)) {
        final status = _readInt(info, 7);
        if (status == 1) return true;
        if (status == 2 || status == 3) return false;
        while (_peekMessage(message, nullptr, 0, 0, 1) != 0) {
          _translateMessage(message);
          _dispatchMessage(message);
        }
        sleep(const Duration(milliseconds: 10));
      }
      return false;
    } finally {
      calloc.free(message);
      _release(info);
    }
  }

  Pointer<Void> _getAt(Pointer<Void> list, int index) {
    final out = calloc<Pointer<Void>>();
    try {
      final hr = _fn<_GetAtNative>(list, 6).asFunction<_GetAtDart>()(
        list,
        index,
        out,
      );
      if (_failed(hr) || out.value == nullptr) {
        throw StateError('GetAt $hr');
      }
      return out.value;
    } finally {
      calloc.free(out);
    }
  }

  Pointer<Void> _outPtr(Pointer<Void> self, int slot) {
    final out = calloc<Pointer<Void>>();
    try {
      final hr = _fn<_HrOutPtrNative>(self, slot).asFunction<_HrOutPtrDart>()(
        self,
        out,
      );
      if (_failed(hr) || out.value == nullptr) {
        throw StateError('slot $slot failed $hr');
      }
      return out.value;
    } finally {
      calloc.free(out);
    }
  }

  Pointer<Void> _outHandle(Pointer<Void> self, int slot) {
    final address = _takeHandle(self, slot);
    if (address == 0) throw StateError('empty result');
    final pointer = Pointer<Void>.fromAddress(address);
    _keep(pointer);
    return pointer;
  }

  int _takeHandle(Pointer<Void> self, int slot) {
    final out = calloc<IntPtr>();
    try {
      final hr = _fn<_HrHandleNative>(self, slot).asFunction<_HrHandleDart>()(
        self,
        out,
      );
      if (_failed(hr)) throw StateError('slot $slot failed $hr');
      return out.value;
    } finally {
      calloc.free(out);
    }
  }

  int _readInt(Pointer<Void> self, int slot) {
    final out = calloc<Int32>();
    try {
      final hr = _fn<_HrI32Native>(self, slot).asFunction<_HrI32Dart>()(
        self,
        out,
      );
      if (_failed(hr)) throw StateError('slot $slot failed $hr');
      return out.value;
    } finally {
      calloc.free(out);
    }
  }

  int _readUint(Pointer<Void> self, int slot) {
    final out = calloc<Uint32>();
    try {
      final hr = _fn<_HrU32Native>(self, slot).asFunction<_HrU32Dart>()(
        self,
        out,
      );
      if (_failed(hr)) throw StateError('slot $slot failed $hr');
      return out.value;
    } finally {
      calloc.free(out);
    }
  }

  Pointer<Void> _query(Pointer<Void> self, String iid) {
    final id = _guid(iid);
    final out = calloc<Pointer<Void>>();
    try {
      final hr = _fn<_QueryNative>(self, 0).asFunction<_QueryDart>()(
        self,
        id,
        out,
      );
      if (_failed(hr) || out.value == nullptr) {
        throw StateError('QueryInterface $iid $hr');
      }
      return out.value;
    } finally {
      calloc.free(id);
      calloc.free(out);
    }
  }

  Pointer<NativeFunction<T>> _fn<T extends Function>(
    Pointer<Void> self,
    int slot,
  ) {
    return self.cast<Pointer<Pointer<NativeFunction<T>>>>().value[slot];
  }

  Pointer<Void> _hstring(String value) {
    final units = value.toNativeUtf16();
    final out = calloc<IntPtr>();
    try {
      final hr = _createString(units, value.length, out);
      if (_failed(hr) || out.value == 0) {
        throw StateError('WindowsCreateString $hr');
      }
      _handles.add(out.value);
      return Pointer<Void>.fromAddress(out.value);
    } finally {
      calloc.free(units);
      calloc.free(out);
    }
  }

  Pointer<Uint8> _guid(String value) {
    final hex = value.replaceAll(RegExp(r'[{}-]'), '');
    final bytes = calloc<Uint8>(16);
    final data1 = int.parse(hex.substring(0, 8), radix: 16);
    final data2 = int.parse(hex.substring(8, 12), radix: 16);
    final data3 = int.parse(hex.substring(12, 16), radix: 16);
    bytes[0] = data1 & 0xff;
    bytes[1] = (data1 >> 8) & 0xff;
    bytes[2] = (data1 >> 16) & 0xff;
    bytes[3] = (data1 >> 24) & 0xff;
    bytes[4] = data2 & 0xff;
    bytes[5] = (data2 >> 8) & 0xff;
    bytes[6] = data3 & 0xff;
    bytes[7] = (data3 >> 8) & 0xff;
    for (var index = 0; index < 8; index++) {
      final start = 16 + index * 2;
      bytes[8 + index] = int.parse(hex.substring(start, start + 2), radix: 16);
    }
    return bytes;
  }

  void _keep(Pointer<Void> pointer) {
    if (pointer != nullptr) _pointers.add(pointer);
  }

  void _release(Pointer<Void> pointer) {
    if (pointer == nullptr) return;
    _pointers.remove(pointer);
    _fn<_ReleaseNative>(pointer, 2).asFunction<_ReleaseDart>()(pointer);
  }

  void dispose() {
    for (final pointer in _pointers.reversed.toList()) {
      _release(pointer);
    }
    for (final handle in _handles.reversed) {
      if (handle != 0) _deleteString(Pointer<Void>.fromAddress(handle));
    }
    _handles.clear();
    if (_initialized) _roUninitialize();
    _initialized = false;
  }

  bool _failed(int hr) => (hr & 0x80000000) != 0;
}

typedef _PeekNative = Int32 Function(
  Pointer<Uint8> message,
  Pointer<Void> window,
  Uint32 min,
  Uint32 max,
  Uint32 remove,
);
typedef _PeekDart = int Function(
  Pointer<Uint8> message,
  Pointer<Void> window,
  int min,
  int max,
  int remove,
);
typedef _TranslateNative = Int32 Function(Pointer<Uint8> message);
typedef _TranslateDart = int Function(Pointer<Uint8> message);
typedef _DispatchNative = IntPtr Function(Pointer<Uint8> message);
typedef _DispatchDart = int Function(Pointer<Uint8> message);
typedef _RoInitNative = Int32 Function(Uint32 kind);
typedef _RoInitDart = int Function(int kind);
typedef _RoUninitNative = Void Function();
typedef _RoUninitDart = void Function();
typedef _CreateStringNative = Int32 Function(
  Pointer<Utf16> source,
  Uint32 length,
  Pointer<IntPtr> out,
);
typedef _CreateStringDart = int Function(
  Pointer<Utf16> source,
  int length,
  Pointer<IntPtr> out,
);
typedef _DeleteStringNative = Int32 Function(Pointer<Void> string);
typedef _DeleteStringDart = int Function(Pointer<Void> string);
typedef _RawBufferNative = Pointer<Utf16> Function(
  Pointer<Void> string,
  Pointer<Uint32> length,
);
typedef _RawBufferDart = Pointer<Utf16> Function(
  Pointer<Void> string,
  Pointer<Uint32> length,
);
typedef _RoFactoryNative = Int32 Function(
  Pointer<Void> className,
  Pointer<Uint8> iid,
  Pointer<Pointer<Void>> factory,
);
typedef _RoFactoryDart = int Function(
  Pointer<Void> className,
  Pointer<Uint8> iid,
  Pointer<Pointer<Void>> factory,
);
typedef _ReleaseNative = Uint32 Function(Pointer<Void> self);
typedef _ReleaseDart = int Function(Pointer<Void> self);
typedef _QueryNative = Int32 Function(
  Pointer<Void> self,
  Pointer<Uint8> iid,
  Pointer<Pointer<Void>> out,
);
typedef _QueryDart = int Function(
  Pointer<Void> self,
  Pointer<Uint8> iid,
  Pointer<Pointer<Void>> out,
);
typedef _HrOutPtrNative = Int32 Function(
  Pointer<Void> self,
  Pointer<Pointer<Void>> out,
);
typedef _HrOutPtrDart = int Function(
  Pointer<Void> self,
  Pointer<Pointer<Void>> out,
);
typedef _HrHandleNative = Int32 Function(
  Pointer<Void> self,
  Pointer<IntPtr> out,
);
typedef _HrHandleDart = int Function(Pointer<Void> self, Pointer<IntPtr> out);
typedef _HrI32Native = Int32 Function(Pointer<Void> self, Pointer<Int32> out);
typedef _HrI32Dart = int Function(Pointer<Void> self, Pointer<Int32> out);
typedef _HrU32Native = Int32 Function(Pointer<Void> self, Pointer<Uint32> out);
typedef _HrU32Dart = int Function(Pointer<Void> self, Pointer<Uint32> out);
typedef _ContainsNative = Int32 Function(
  Pointer<Void> self,
  Pointer<Void> format,
  Pointer<Uint8> out,
);
typedef _ContainsDart = int Function(
  Pointer<Void> self,
  Pointer<Void> format,
  Pointer<Uint8> out,
);
typedef _GetAtNative = Int32 Function(
  Pointer<Void> self,
  Uint32 index,
  Pointer<Pointer<Void>> out,
);
typedef _GetAtDart = int Function(
  Pointer<Void> self,
  int index,
  Pointer<Pointer<Void>> out,
);
