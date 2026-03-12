import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/ffi_bridge.dart';

/// 编辑器状态
class EditorState {
  final List<OpenFile> openFiles;
  final int activeIndex;
  final String? currentDirectory;

  EditorState({
    this.openFiles = const [],
    this.activeIndex = 0,
    this.currentDirectory,
  });

  OpenFile? get activeFile =>
      openFiles.isNotEmpty && activeIndex < openFiles.length
          ? openFiles[activeIndex]
          : null;

  EditorState copyWith({
    List<OpenFile>? openFiles,
    int? activeIndex,
    String? currentDirectory,
  }) {
    return EditorState(
      openFiles: openFiles ?? this.openFiles,
      activeIndex: activeIndex ?? this.activeIndex,
      currentDirectory: currentDirectory ?? this.currentDirectory,
    );
  }
}

/// 打开的文件
class OpenFile {
  final String path;
  final String name;
  final String content;
  final bool modified;
  final String? language;

  OpenFile({
    required this.path,
    required this.name,
    required this.content,
    this.modified = false,
    this.language,
  });

  OpenFile copyWith({
    String? path,
    String? name,
    String? content,
    bool? modified,
    String? language,
  }) {
    return OpenFile(
      path: path ?? this.path,
      name: name ?? this.name,
      content: content ?? this.content,
      modified: modified ?? this.modified,
      language: language ?? this.language,
    );
  }
}

/// 编辑器状态管理器
class EditorNotifier extends StateNotifier<EditorState> {
  EditorNotifier() : super(EditorState());

  /// 打开文件
  Future<void> openFile(String path) async {
    // 检查是否已打开
    final existingIndex = state.openFiles.indexWhere((f) => f.path == path);
    if (existingIndex != -1) {
      state = state.copyWith(activeIndex: existingIndex);
      return;
    }

    // 读取文件内容
    final content = FfiBridge.openFile(path);
    final name = path.split('/').last;
    final language = _detectLanguage(name);

    final newFile = OpenFile(
      path: path,
      name: name,
      content: content,
      language: language,
    );

    state = state.copyWith(
      openFiles: [...state.openFiles, newFile],
      activeIndex: state.openFiles.length,
    );
  }

  /// 保存当前文件
  Future<bool> saveCurrentFile() async {
    final file = state.activeFile;
    if (file == null) return false;

    final success = FfiBridge.saveFile(file.path, file.content);
    if (success) {
      final newFiles = List<OpenFile>.from(state.openFiles);
      newFiles[state.activeIndex] = file.copyWith(modified: false);
      state = state.copyWith(openFiles: newFiles);
    }
    return success;
  }

  /// 更新当前文件内容
  void updateContent(String content) {
    final file = state.activeFile;
    if (file == null) return;

    final newFiles = List<OpenFile>.from(state.openFiles);
    newFiles[state.activeIndex] = file.copyWith(
      content: content,
      modified: content != FfiBridge.openFile(file.path),
    );
    state = state.copyWith(openFiles: newFiles);
  }

  /// 关闭文件
  void closeFile(int index) {
    if (index < 0 || index >= state.openFiles.length) return;

    final newFiles = List<OpenFile>.from(state.openFiles)..removeAt(index);
    var newIndex = state.activeIndex;
    if (newIndex >= newFiles.length) {
      newIndex = newFiles.length - 1;
    }
    if (newIndex < 0) newIndex = 0;

    state = state.copyWith(openFiles: newFiles, activeIndex: newIndex);
  }

  /// 切换到指定标签
  void switchTab(int index) {
    if (index >= 0 && index < state.openFiles.length) {
      state = state.copyWith(activeIndex: index);
    }
  }

  /// 设置当前目录
  void setCurrentDirectory(String? path) {
    state = state.copyWith(currentDirectory: path);
  }

  /// 检测语言类型
  String? _detectLanguage(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    final langMap = {
      'dart': 'dart',
      'go': 'go',
      'py': 'python',
      'js': 'javascript',
      'ts': 'typescript',
      'jsx': 'jsx',
      'tsx': 'tsx',
      'java': 'java',
      'kt': 'kotlin',
      'rs': 'rust',
      'c': 'c',
      'cpp': 'cpp',
      'h': 'c',
      'hpp': 'cpp',
      'cs': 'csharp',
      'rb': 'ruby',
      'php': 'php',
      'swift': 'swift',
      'json': 'json',
      'yaml': 'yaml',
      'yml': 'yaml',
      'xml': 'xml',
      'html': 'html',
      'css': 'css',
      'scss': 'scss',
      'md': 'markdown',
      'sh': 'bash',
      'sql': 'sql',
    };
    return langMap[ext];
  }
}

/// 编辑器状态Provider
final editorProvider = StateNotifierProvider<EditorNotifier, EditorState>(
  (ref) => EditorNotifier(),
);