import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

void openWindowsPath(String path) {
  if (!Platform.isWindows) return;
  _shellExecute(path, null);
}

void revealWindowsPath(String path) {
  if (!Platform.isWindows) return;
  _shellExecute('explorer.exe', '/select,"$path"');
}

void _shellExecute(String file, String? parameters) {
  final shell32 = DynamicLibrary.open('shell32.dll');
  final shellExecute = shell32.lookupFunction<
    IntPtr Function(
      Pointer<Void>,
      Pointer<Utf16>,
      Pointer<Utf16>,
      Pointer<Utf16>,
      Pointer<Utf16>,
      Int32,
    ),
    int Function(
      Pointer<Void>,
      Pointer<Utf16>,
      Pointer<Utf16>,
      Pointer<Utf16>,
      Pointer<Utf16>,
      int,
    )
  >('ShellExecuteW');
  final operation = 'open'.toNativeUtf16();
  final target = file.toNativeUtf16();
  final args = parameters == null ? nullptr : parameters.toNativeUtf16();
  shellExecute(nullptr, operation, target, args, nullptr, 1);
  calloc.free(operation);
  calloc.free(target);
  if (parameters != null) calloc.free(args);
}
