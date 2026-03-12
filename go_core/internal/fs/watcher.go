// Package fs provides file watching capabilities
package fs

import (
	"sync"

	"github.com/fsnotify/fsnotify"
)

// Watcher wraps fsnotify.Watcher
type Watcher struct {
	watcher *fsnotify.Watcher
	mu      sync.Mutex
	running bool
}

// NewWatcher creates a new file watcher
func NewWatcher() (*Watcher, error) {
	w, err := fsnotify.NewWatcher()
	if err != nil {
		return nil, err
	}
	return &Watcher{watcher: w}, nil
}

// Add starts watching a directory
func (w *Watcher) Add(path string) error {
	return w.watcher.Add(path)
}

// Remove stops watching a directory
func (w *Watcher) Remove(path string) error {
	return w.watcher.Remove(path)
}

// Events returns the event channel
func (w *Watcher) Events() <-chan fsnotify.Event {
	return w.watcher.Events
}

// Errors returns the error channel
func (w *Watcher) Errors() <-chan error {
	return w.watcher.Errors
}

// Close closes the watcher
func (w *Watcher) Close() error {
	w.mu.Lock()
	defer w.mu.Unlock()
	w.running = false
	return w.watcher.Close()
}