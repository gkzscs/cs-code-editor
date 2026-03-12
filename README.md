# CS Code Editor

A modern code editor built with Go + Flutter for Linux desktop.

## Features

- 📁 File tree navigation
- 📝 Multi-tab editing
- 🎨 Syntax highlighting
- 🔍 Search in files
- 💻 Integrated terminal
- ⚙️ Customizable settings

## Tech Stack

| Component | Technology |
|-----------|------------|
| Frontend | Flutter 3.x |
| Backend | Go (FFI) |
| Platform | Linux |

## Prerequisites

- Go 1.22+
- Flutter 3.24+
- GTK 3.0

## Quick Start

```bash
# Clone the repository
git clone https://github.com/gkzscs/cs-code-editor.git
cd cs-code-editor

# Build and run
./dev.sh
```

## Build

```bash
./build.sh
```

## Project Structure

```
cs-code-editor/
├── go_core/           # Go backend (FFI)
│   ├── core.go        # Exported API
│   └── internal/      # Internal packages
├── lib/               # Flutter frontend
│   ├── main.dart
│   ├── screens/
│   ├── widgets/
│   └── services/
├── linux/             # Linux platform config
└── build.sh           # Build script
```

## License

MIT