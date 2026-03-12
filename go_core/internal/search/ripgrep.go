// Package search provides text search functionality
package search

import (
	"bufio"
	"os"
	"path/filepath"
	"regexp"
	"strings"
)

// Result represents a search result
type Result struct {
	File    string `json:"file"`
	Line    int    `json:"line"`
	Column  int    `json:"column"`
	Content string `json:"content"`
}

// RipgrepSearch performs a search similar to ripgrep
// This is a simplified implementation; for better performance,
// consider using actual ripgrep binary
func RipgrepSearch(dir, pattern string) []Result {
	var results []Result

	// Compile regex
	re, err := regexp.Compile(pattern)
	if err != nil {
		return results
	}

	// Walk directory
	filepath.Walk(dir, func(path string, info os.FileInfo, err error) error {
		if err != nil {
			return nil
		}
		if info.IsDir() {
			// Skip hidden directories
			if strings.HasPrefix(info.Name(), ".") {
				return filepath.SkipDir
			}
			return nil
		}

		// Skip binary files and common non-text files
		if isBinaryFile(path) {
			return nil
		}

		// Search in file
		fileResults := searchInFile(path, re)
		results = append(results, fileResults...)
		return nil
	})

	return results
}

func searchInFile(path string, re *regexp.Regexp) []Result {
	var results []Result

	file, err := os.Open(path)
	if err != nil {
		return results
	}
	defer file.Close()

	scanner := bufio.NewScanner(file)
	lineNum := 0

	for scanner.Scan() {
		lineNum++
		line := scanner.Text()

		matches := re.FindAllStringIndex(line, -1)
		for _, match := range matches {
			results = append(results, Result{
				File:    path,
				Line:    lineNum,
				Column:  match[0] + 1,
				Content: strings.TrimSpace(line),
			})
		}
	}

	return results
}

func isBinaryFile(path string) bool {
	ext := strings.ToLower(filepath.Ext(path))
	binaryExts := map[string]bool{
		".so": true, ".dll": true, ".dylib": true,
		".exe": true, ".bin": true,
		".png": true, ".jpg": true, ".jpeg": true, ".gif": true,
		".pdf": true, ".zip": true, ".tar": true, ".gz": true,
	}
	return binaryExts[ext]
}