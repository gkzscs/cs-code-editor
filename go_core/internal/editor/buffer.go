// Package editor provides text buffer management
package editor

import (
	"strings"
	"sync"
)

// Buffer represents a text buffer
type Buffer struct {
	lines    []string
	modified bool
	mu       sync.RWMutex
}

// NewBuffer creates a new text buffer
func NewBuffer() *Buffer {
	return &Buffer{
		lines:    []string{""},
		modified: false,
	}
}

// NewBufferFromContent creates a buffer from string content
func NewBufferFromContent(content string) *Buffer {
	lines := strings.Split(content, "\n")
	return &Buffer{
		lines:    lines,
		modified: false,
	}
}

// Content returns the entire buffer content
func (b *Buffer) Content() string {
	b.mu.RLock()
	defer b.mu.RUnlock()
	return strings.Join(b.lines, "\n")
}

// LineCount returns the number of lines
func (b *Buffer) LineCount() int {
	b.mu.RLock()
	defer b.mu.RUnlock()
	return len(b.lines)
}

// Line returns a specific line (0-indexed)
func (b *Buffer) Line(index int) string {
	b.mu.RLock()
	defer b.mu.RUnlock()
	if index < 0 || index >= len(b.lines) {
		return ""
	}
	return b.lines[index]
}

// Insert inserts text at position
func (b *Buffer) Insert(line, col int, text string) {
	b.mu.Lock()
	defer b.mu.Unlock()

	if line < 0 || line >= len(b.lines) {
		return
	}

	l := b.lines[line]
	if col < 0 {
		col = 0
	}
	if col > len(l) {
		col = len(l)
	}

	b.lines[line] = l[:col] + text + l[col:]
	b.modified = true
}

// Delete deletes text at position
func (b *Buffer) Delete(line, col, length int) {
	b.mu.Lock()
	defer b.mu.Unlock()

	if line < 0 || line >= len(b.lines) {
		return
	}

	l := b.lines[line]
	if col < 0 || col >= len(l) {
		return
	}

	end := col + length
	if end > len(l) {
		end = len(l)
	}

	b.lines[line] = l[:col] + l[end:]
	b.modified = true
}

// InsertLine inserts a new line
func (b *Buffer) InsertLine(index int, text string) {
	b.mu.Lock()
	defer b.mu.Unlock()

	if index < 0 {
		index = 0
	}
	if index > len(b.lines) {
		index = len(b.lines)
	}

	b.lines = append(b.lines[:index], append([]string{text}, b.lines[index:]...)...)
	b.modified = true
}

// DeleteLine deletes a line
func (b *Buffer) DeleteLine(index int) {
	b.mu.Lock()
	defer b.mu.Unlock()

	if index < 0 || index >= len(b.lines) {
		return
	}

	b.lines = append(b.lines[:index], b.lines[index+1:]...)
	b.modified = true
}

// IsModified returns whether the buffer has been modified
func (b *Buffer) IsModified() bool {
	b.mu.RLock()
	defer b.mu.RUnlock()
	return b.modified
}

// SetModified sets the modified flag
func (b *Buffer) SetModified(modified bool) {
	b.mu.Lock()
	defer b.mu.Unlock()
	b.modified = modified
}