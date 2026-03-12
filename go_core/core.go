// Package main provides FFI bindings for Flutter to call Go functions
package main

/*
#include <stdlib.h>
*/
import "C"
import (
	"encoding/json"
	"unsafe"

	"github.com/gkzscs/cs-code-editor/go_core/internal/config"
	"github.com/gkzscs/cs-code-editor/go_core/internal/fs"
	"github.com/gkzscs/cs-code-editor/go_core/internal/search"
)

// ============================================
// 文件操作 API
// ============================================

// OpenFile 打开指定路径的文件并返回内容
//export OpenFile
func OpenFile(path *C.char) *C.char {
	content, err := fs.ReadFile(C.GoString(path))
	if err != nil {
		return C.CString("")
	}
	return C.CString(string(content))
}

// SaveFile 保存内容到指定文件
//export SaveFile
func SaveFile(path *C.char, content *C.char) C.int {
	err := fs.WriteFile(C.GoString(path), []byte(C.GoString(content)))
	if err != nil {
		return -1
	}
	return 0
}

// DeleteFile 删除指定文件
//export DeleteFile
func DeleteFile(path *C.char) C.int {
	err := fs.DeleteFile(C.GoString(path))
	if err != nil {
		return -1
	}
	return 0
}

// FileExists 检查文件是否存在
//export FileExists
func FileExists(path *C.char) C.int {
	if fs.Exists(C.GoString(path)) {
		return 1
	}
	return 0
}

// ============================================
// 目录操作 API
// ============================================

// FileInfo 文件信息结构
type FileInfo struct {
	Name    string `json:"name"`
	Path    string `json:"path"`
	IsDir   bool   `json:"isDir"`
	Size    int64  `json:"size"`
	ModTime string `json:"modTime"`
}

// ListDirectory 列出目录内容
//export ListDirectory
func ListDirectory(path *C.char) *C.char {
	entries, err := fs.ListDir(C.GoString(path))
	if err != nil {
		return C.CString("[]")
	}

	infos := make([]FileInfo, len(entries))
	for i, entry := range entries {
		info, err := entry.Info()
		if err != nil {
			continue
		}
		infos[i] = FileInfo{
			Name:    entry.Name(),
			Path:    pathJoin(C.GoString(path), entry.Name()),
			IsDir:   entry.IsDir(),
			Size:    info.Size(),
			ModTime: info.ModTime().Format("2006-01-02 15:04:05"),
		}
	}

	result, _ := json.Marshal(infos)
	return C.CString(string(result))
}

// CreateDirectory 创建目录
//export CreateDirectory
func CreateDirectory(path *C.char) C.int {
	err := fs.CreateDir(C.GoString(path))
	if err != nil {
		return -1
	}
	return 0
}

// ============================================
// 搜索 API
// ============================================

// SearchResult 搜索结果结构
type SearchResult struct {
	File    string `json:"file"`
	Line    int    `json:"line"`
	Column  int    `json:"column"`
	Content string `json:"content"`
}

// SearchInDirectory 在目录中搜索文本
//export SearchInDirectory
func SearchInDirectory(dir *C.char, pattern *C.char) *C.char {
	results := search.RipgrepSearch(C.GoString(dir), C.GoString(pattern))
	result, _ := json.Marshal(results)
	return C.CString(string(result))
}

// ============================================
// 配置 API
// ============================================

// GetConfig 获取配置值
//export GetConfig
func GetConfig(key *C.char) *C.char {
	value := config.Get(C.GoString(key))
	return C.CString(value)
}

// SetConfig 设置配置值
//export SetConfig
func SetConfig(key *C.char, value *C.char) C.int {
	err := config.Set(C.GoString(key), C.GoString(value))
	if err != nil {
		return -1
	}
	return 0
}

// ============================================
// 内存管理
// ============================================

// FreeString 释放C字符串内存
//export FreeString
func FreeString(s *C.char) {
	C.free(unsafe.Pointer(s))
}

// ============================================
// 辅助函数
// ============================================

func pathJoin(base, name string) string {
	if base[len(base)-1] == '/' {
		return base + name
	}
	return base + "/" + name
}

func main() {}