// Package terminal provides PTY terminal support
package terminal

import (
	"os"
	"os/exec"

	"github.com/creack/pty"
)

// Terminal represents a PTY terminal
type Terminal struct {
	ptyFile *os.File
	cmd     *exec.Cmd
}

// NewTerminal creates a new terminal instance
func NewTerminal(shell string) (*Terminal, error) {
	if shell == "" {
		shell = os.Getenv("SHELL")
		if shell == "" {
			shell = "/bin/bash"
		}
	}

	cmd := exec.Command(shell)
	cmd.Env = os.Environ()

	ptyFile, err := pty.Start(cmd)
	if err != nil {
		return nil, err
	}

	return &Terminal{
		ptyFile: ptyFile,
		cmd:     cmd,
	}, nil
}

// Read reads data from the terminal
func (t *Terminal) Read(b []byte) (int, error) {
	return t.ptyFile.Read(b)
}

// Write writes data to the terminal
func (t *Terminal) Write(b []byte) (int, error) {
	return t.ptyFile.Write(b)
}

// Close closes the terminal
func (t *Terminal) Close() error {
	if t.ptyFile != nil {
		t.ptyFile.Close()
	}
	if t.cmd != nil && t.cmd.Process != nil {
		t.cmd.Process.Kill()
	}
	return nil
}

// Resize resizes the terminal
func (t *Terminal) Resize(cols, rows int) error {
	return pty.Setsize(t.ptyFile, &pty.Winsize{
		Cols: uint16(cols),
		Rows: uint16(rows),
	})
}