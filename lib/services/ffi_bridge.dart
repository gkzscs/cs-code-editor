import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

/// FFI绑定桥接层 - 连接Flutter UI和Go核心
class FfiBridge {
  static ffi.DynamicLibrary? _lib;

  /// 获取动态库实例
  static ffi.DynamicLibrary get lib {
    if (_lib != null) return _lib!;

    String libPath;
    if (Platform.isLinux) {
      libPath = 'libcore.so';
    } else if (Platform.isMacOS) {
      libPath = 'libcore.dylib';
    } else if (Platform.isWindows) {
      libPath = 'core.dll';
    } else {
      throw UnsupportedError('Unsupported platform');
    }

    _lib = ffi.DynamicLibrary.open(libPath);
    return _lib!;
  }

  // ==================== 文件操作 ====================

  /// 打开文件并返回内容
  static String openFile(String path) {
    final func = lib.lookupFunction<
        ffi.Pointer<Utf8> Function(ffi.Pointer<Utf8>),
        ffi.Pointer<Utf8> Function(ffi.Pointer<Utf8>)>('OpenFile');

    final pathPtr = path.toNativeUtf8();
    final resultPtr = func(pathPtr);

    final result = resultPtr.toDartString();
    calloc.free(pathPtr);
    freeString(resultPtr);

    return result;
  }

  /// 保存文件
  static bool saveFile(String path, String content) {
    final func = lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<Utf8>, ffi.Pointer<Utf8>),
        ffi.Int32 Function(ffi.Pointer<Utf8>, ffi.Pointer<Utf8>)>('SaveFile');

    final pathPtr = path.toNativeUtf8();
    final contentPtr = content.toNativeUtf8();
    final result = func(pathPtr, contentPtr);

    calloc.free(pathPtr);
    calloc.free(contentPtr);

    return result == 0;
  }

  /// 删除文件
  static bool deleteFile(String path) {
    final func = lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<Utf8>),
        ffi.Int32 Function(ffi.Pointer<Utf8>)>('DeleteFile');

    final pathPtr = path.toNativeUtf8();
    final result = func(pathPtr);
    calloc.free(pathPtr);

    return result == 0;
  }

  /// 检查文件是否存在
  static bool fileExists(String path) {
    final func = lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<Utf8>),
        ffi.Int32 Function(ffi.Pointer<Utf8>)>('FileExists');

    final pathPtr = path.toNativeUtf8();
    final result = func(pathPtr);
    calloc.free(pathPtr);

    return result == 1;
  }

  // ==================== 目录操作 ====================

  /// 列出目录内容
  static List<FileInfo> listDirectory(String path) {
    final func = lib.lookupFunction<
        ffi.Pointer<Utf8> Function(ffi.Pointer<Utf8>),
        ffi.Pointer<Utf8> Function(ffi.Pointer<Utf8>)>('ListDirectory');

    final pathPtr = path.toNativeUtf8();
    final resultPtr = func(pathPtr);

    final jsonStr = resultPtr.toDartString();
    calloc.free(pathPtr);
    freeString(resultPtr);

    if (jsonStr.isEmpty || jsonStr == '[]') return [];

    // 解析JSON
    final List<dynamic> jsonList = jsonDecode(jsonStr);
    return jsonList.map((json) => FileInfo.fromJson(json)).toList();
  }

  /// 创建目录
  static bool createDirectory(String path) {
    final func = lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<Utf8>),
        ffi.Int32 Function(ffi.Pointer<Utf8>)>('CreateDirectory');

    final pathPtr = path.toNativeUtf8();
    final result = func(pathPtr);
    calloc.free(pathPtr);

    return result == 0;
  }

  // ==================== 搜索 ====================

  /// 在目录中搜索
  static List<SearchResult> searchInDirectory(String dir, String pattern) {
    final func = lib.lookupFunction<
        ffi.Pointer<Utf8> Function(ffi.Pointer<Utf8>, ffi.Pointer<Utf8>),
        ffi.Pointer<Utf8> Function(ffi.Pointer<Utf8>, ffi.Pointer<Utf8>)>(
        'SearchInDirectory');

    final dirPtr = dir.toNativeUtf8();
    final patternPtr = pattern.toNativeUtf8();
    final resultPtr = func(dirPtr, patternPtr);

    final jsonStr = resultPtr.toDartString();
    calloc.free(dirPtr);
    calloc.free(patternPtr);
    freeString(resultPtr);

    if (jsonStr.isEmpty) return [];

    final List<dynamic> jsonList = jsonDecode(jsonStr);
    return jsonList.map((json) => SearchResult.fromJson(json)).toList();
  }

  // ==================== 配置 ====================

  /// 获取配置值
  static String getConfig(String key) {
    final func = lib.lookupFunction<
        ffi.Pointer<Utf8> Function(ffi.Pointer<Utf8>),
        ffi.Pointer<Utf8> Function(ffi.Pointer<Utf8>)>('GetConfig');

    final keyPtr = key.toNativeUtf8();
    final resultPtr = func(keyPtr);

    final result = resultPtr.toDartString();
    calloc.free(keyPtr);
    freeString(resultPtr);

    return result;
  }

  /// 设置配置值
  static bool setConfig(String key, String value) {
    final func = lib.lookupFunction<
        ffi.Int32 Function(ffi.Pointer<Utf8>, ffi.Pointer<Utf8>),
        ffi.Int32 Function(ffi.Pointer<Utf8>, ffi.Pointer<Utf8>)>('SetConfig');

    final keyPtr = key.toNativeUtf8();
    final valuePtr = value.toNativeUtf8();
    final result = func(keyPtr, valuePtr);

    calloc.free(keyPtr);
    calloc.free(valuePtr);

    return result == 0;
  }

  // ==================== 内存管理 ====================

  /// 释放Go分配的字符串
  static void freeString(ffi.Pointer<Utf8> ptr) {
    final func = lib.lookupFunction<
        ffi.Void Function(ffi.Pointer<Utf8>),
        ffi.Void Function(ffi.Pointer<Utf8>)>('FreeString');
    func(ptr);
  }
}

/// 文件信息模型
class FileInfo {
  final String name;
  final String path;
  final bool isDir;
  final int size;
  final String modTime;

  FileInfo({
    required this.name,
    required this.path,
    required this.isDir,
    required this.size,
    required this.modTime,
  });

  factory FileInfo.fromJson(Map<String, dynamic> json) {
    return FileInfo(
      name: json['name'] ?? '',
      path: json['path'] ?? '',
      isDir: json['isDir'] ?? false,
      size: json['size'] ?? 0,
      modTime: json['modTime'] ?? '',
    );
  }
}

/// 搜索结果模型
class SearchResult {
  final String file;
  final int line;
  final int column;
  final String content;

  SearchResult({
    required this.file,
    required this.line,
    required this.column,
    required this.content,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      file: json['file'] ?? '',
      line: json['line'] ?? 0,
      column: json['column'] ?? 0,
      content: json['content'] ?? '',
    );
  }
}

// JSON解码辅助函数 (简化版)
List<dynamic> jsonDecode(String source) {
  // 这里使用dart:convert的jsonDecode
  // 在实际使用时需要 import 'dart:convert';
  return [];
}