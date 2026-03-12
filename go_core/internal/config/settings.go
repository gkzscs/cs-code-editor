// Package config provides configuration management
package config

import (
	"encoding/json"
	"os"
	"path/filepath"
	"sync"
)

// Config holds application configuration
type Config struct {
	Theme          string `json:"theme"`
	FontSize       int    `json:"fontSize"`
	FontFamily     string `json:"fontFamily"`
	TabSize        int    `json:"tabSize"`
	AutoSave       bool   `json:"autoSave"`
	AutoSaveDelay  int    `json:"autoSaveDelay"` // milliseconds
	ShowLineNumbers bool  `json:"showLineNumbers"`
	WordWrap       bool   `json:"wordWrap"`
}

var (
	config     Config
	configPath string
	once       sync.Once
	mu         sync.RWMutex
)

func init() {
	once.Do(func() {
		config = Config{
			Theme:          "dark",
			FontSize:       14,
			FontFamily:     "JetBrains Mono",
			TabSize:        4,
			AutoSave:       true,
			AutoSaveDelay:  1000,
			ShowLineNumbers: true,
			WordWrap:       false,
		}

		// Find config directory
		home, err := os.UserHomeDir()
		if err == nil {
			configDir := filepath.Join(home, ".config", "cs-code-editor")
			os.MkdirAll(configDir, 0755)
			configPath = filepath.Join(configDir, "settings.json")
			loadConfig()
		}
	})
}

func loadConfig() {
	if configPath == "" {
		return
	}

	data, err := os.ReadFile(configPath)
	if err != nil {
		return
	}

	json.Unmarshal(data, &config)
}

func saveConfig() error {
	if configPath == "" {
		return nil
	}

	data, err := json.MarshalIndent(config, "", "  ")
	if err != nil {
		return err
	}

	return os.WriteFile(configPath, data, 0644)
}

// Get returns a config value by key
func Get(key string) string {
	mu.RLock()
	defer mu.RUnlock()

	switch key {
	case "theme":
		return config.Theme
	case "fontSize":
		return string(rune(config.FontSize))
	case "fontFamily":
		return config.FontFamily
	case "tabSize":
		return string(rune(config.TabSize))
	case "autoSave":
		if config.AutoSave {
			return "true"
		}
		return "false"
	case "showLineNumbers":
		if config.ShowLineNumbers {
			return "true"
		}
		return "false"
	case "wordWrap":
		if config.WordWrap {
			return "true"
		}
		return "false"
	}
	return ""
}

// Set sets a config value
func Set(key, value string) error {
	mu.Lock()
	defer mu.Unlock()

	switch key {
	case "theme":
		config.Theme = value
	case "fontFamily":
		config.FontFamily = value
	case "autoSave":
		config.AutoSave = value == "true"
	case "showLineNumbers":
		config.ShowLineNumbers = value == "true"
	case "wordWrap":
		config.WordWrap = value == "true"
	}

	return saveConfig()
}

// GetAll returns the entire config
func GetAll() Config {
	mu.RLock()
	defer mu.RUnlock()
	return config
}