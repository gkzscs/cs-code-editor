import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/editor_provider.dart';
import '../theme/app_theme.dart';

/// 主屏幕 - 编辑器主界面
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final editorState = ref.watch(editorProvider);

    return Scaffold(
      body: Column(
        children: [
          // 顶部标题栏
          _buildTitleBar(context),

          // 主内容区
          Expanded(
            child: Row(
              children: [
                // 侧边栏
                _buildSidebar(context),

                // 分隔线
                Container(
                  width: 1,
                  color: AppTheme.borderColor,
                ),

                // 编辑区域
                Expanded(
                  child: _buildEditorArea(context, editorState),
                ),
              ],
            ),
          ),

          // 底部状态栏
          _buildStatusBar(context, editorState),
        ],
      ),
    );
  }

  /// 标题栏
  Widget _buildTitleBar(BuildContext context) {
    return Container(
      height: 32,
      color: AppTheme.surfaceColor,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          // Logo
          const Text(
            'CS Code Editor',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),

          // 窗口控制按钮
          Row(
            children: [
              _buildWindowButton(Icons.minimize, () {}),
              _buildWindowButton(Icons.crop_square, () {}),
              _buildWindowButton(Icons.close, () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWindowButton(IconData icon, VoidCallback onPressed) {
    return SizedBox(
      width: 46,
      height: 32,
      child: IconButton(
        icon: Icon(icon, size: 16, color: AppTheme.textPrimary),
        onPressed: onPressed,
        splashRadius: 1,
      ),
    );
  }

  /// 侧边栏
  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: 250,
      color: AppTheme.sidebarColor,
      child: Column(
        children: [
          // 侧边栏标题
          Container(
            height: 35,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.centerLeft,
            child: const Text(
              'EXPLORER',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
          ),

          // 文件树区域
          Expanded(
            child: _buildFileTree(context),
          ),
        ],
      ),
    );
  }

  /// 文件树
  Widget _buildFileTree(BuildContext context) {
    final editorState = ref.watch(editorProvider);

    if (editorState.currentDirectory == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.folder_open,
              size: 48,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Open a folder',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _openFolder(context),
              icon: const Icon(Icons.folder, size: 18),
              label: const Text('Open Folder'),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        _buildFolderItem(editorState.currentDirectory!, true),
      ],
    );
  }

  Widget _buildFolderItem(String path, bool isExpanded) {
    final name = path.split('/').last;
    return ExpansionTile(
      leading: Icon(
        isExpanded ? Icons.folder_open : Icons.folder,
        color: AppTheme.folderColor,
        size: 20,
      ),
      title: Text(
        name,
        style: const TextStyle(color: AppTheme.fileColor, fontSize: 13),
      ),
      children: [
        // 这里应该显示子目录和文件
        // 简化实现，实际需要调用 FfiBridge.listDirectory
      ],
    );
  }

  /// 编辑区域
  Widget _buildEditorArea(BuildContext context, EditorState editorState) {
    if (editorState.openFiles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.code,
              size: 80,
              color: AppTheme.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            const Text(
              'CS Code Editor',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'A modern code editor built with Go + Flutter',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildQuickAction(
                  'Open File',
                  Icons.insert_drive_file,
                  () => _openFile(context),
                ),
                const SizedBox(width: 16),
                _buildQuickAction(
                  'Open Folder',
                  Icons.folder,
                  () => _openFolder(context),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // 标签栏
        _buildTabBar(editorState),

        // 编辑器内容
        Expanded(
          child: _buildEditorContent(editorState),
        ),
      ],
    );
  }

  Widget _buildQuickAction(String label, IconData icon, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.borderColor),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppTheme.textPrimary),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  /// 标签栏
  Widget _buildTabBar(EditorState editorState) {
    return Container(
      height: 35,
      color: AppTheme.surfaceColor,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: editorState.openFiles.length,
        itemBuilder: (context, index) {
          final file = editorState.openFiles[index];
          final isActive = index == editorState.activeIndex;

          return GestureDetector(
            onTap: () => ref.read(editorProvider.notifier).switchTab(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isActive ? AppTheme.editorBackground : AppTheme.surfaceColor,
                border: Border(
                  bottom: BorderSide(
                    color: isActive ? AppTheme.primaryColor : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.insert_drive_file,
                    size: 16,
                    color: file.modified ? Colors.orange : AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    file.name,
                    style: TextStyle(
                      color: isActive ? AppTheme.textPrimary : AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  if (file.modified) ...[
                    const SizedBox(width: 4),
                    const Text(
                      '●',
                      style: TextStyle(color: Colors.orange, fontSize: 10),
                    ),
                  ],
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => ref.read(editorProvider.notifier).closeFile(index),
                    child: Icon(
                      Icons.close,
                      size: 16,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// 编辑器内容
  Widget _buildEditorContent(EditorState editorState) {
    final file = editorState.activeFile;
    if (file == null) return const SizedBox.shrink();

    return Container(
      color: AppTheme.editorBackground,
      child: Row(
        children: [
          // 行号
          _buildLineNumbers(file.content),

          // 代码区域
          Expanded(
            child: TextField(
              controller: TextEditingController(text: file.content),
              maxLines: null,
              expands: true,
              style: const TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 14,
                color: AppTheme.textPrimary,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(8),
              ),
              onChanged: (value) {
                ref.read(editorProvider.notifier).updateContent(value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineNumbers(String content) {
    final lines = content.split('\n').length;
    return Container(
      width: 50,
      color: AppTheme.editorBackground,
      child: Column(
        children: List.generate(lines, (index) {
          return Container(
            height: 20,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 12,
                color: AppTheme.lineNumberColor,
              ),
            ),
          );
        }),
      ),
    );
  }

  /// 状态栏
  Widget _buildStatusBar(BuildContext context, EditorState editorState) {
    final file = editorState.activeFile;

    return Container(
      height: 22,
      color: AppTheme.statusBarBg,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          // 左侧信息
          Row(
            children: [
              const Icon(Icons.code, size: 14, color: AppTheme.statusBarFg),
              const SizedBox(width: 6),
              Text(
                file?.language ?? 'Plain Text',
                style: const TextStyle(color: AppTheme.statusBarFg, fontSize: 12),
              ),
            ],
          ),
          const Spacer(),

          // 右侧信息
          Row(
            children: [
              Text(
                'UTF-8',
                style: const TextStyle(color: AppTheme.statusBarFg, fontSize: 12),
              ),
              const SizedBox(width: 16),
              Text(
                'LF',
                style: const TextStyle(color: AppTheme.statusBarFg, fontSize: 12),
              ),
              const SizedBox(width: 16),
              Text(
                'Spaces: 4',
                style: const TextStyle(color: AppTheme.statusBarFg, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 打开文件
  Future<void> _openFile(BuildContext context) async {
    // 使用 file_selector 选择文件
    // 简化实现
  }

  /// 打开文件夹
  Future<void> _openFolder(BuildContext context) async {
    // 使用 file_selector 选择文件夹
    // 简化实现
  }
}