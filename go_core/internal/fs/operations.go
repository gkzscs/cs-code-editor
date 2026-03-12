// Package fs provides file system operations
package fs

import (
	"os"
	"path/filepath"
)

// ReadFile reads the content of a file
func ReadFile(path string) ([]byte, error) {
	return os.ReadFile(path)
}

// WriteFile writes content to a file
func WriteFile(path string, content []byte) error {
	// Ensure parent directory exists
	dir := filepath.Dir(path)
	if err := os.MkdirAll(dir, 0755); err != nil {
		return err
	}
	return os.WriteFile(path, content, 0644)
}

// DeleteFile removes a file
func DeleteFile(path string) error {
	return os.Remove(path)
}

// Exists checks if a file or directory exists
func Exists(path string) bool {
	_, err := os.Stat(path)
	return err == nil
}

// ListDir lists directory entries
func ListDir(path string) ([]os.DirEntry, error) {
	return os.ReadDir(path)
}

// CreateDir creates a directory
func CreateDir(path string) error {
	return os.MkdirAll(path, 0755)
}

// IsDir checks if path is a directory
func IsDir(path string) bool {
	info, err := os.Stat(path)
	if err != nil {
		return false
	}
	return info.IsDir()
}