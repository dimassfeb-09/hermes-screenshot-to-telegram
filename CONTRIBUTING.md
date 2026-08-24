# Contributing to Screenshot to Telegram

Thank you for your interest in contributing! This document provides guidelines and instructions for contributing.

## How to Contribute

### 1. Fork the Repository

```bash
# Fork via GitHub UI, then clone
git clone https://github.com/dimassfeb-09/hermes-screenshot-to-telegram.git
cd hermes-screenshot-to-telegram
```

### 2. Create a Branch

```bash
git checkout -b feature/amazing-feature
```

### 3. Make Your Changes

- Follow existing code style
- Add comments for complex logic
- Update documentation if needed

### 4. Test Your Changes

```bash
# Test on Linux/macOS
bash scripts/screenshot-to-telegram.sh

# Test on Windows (if applicable)
.\scripts\screenshot-to-telegram.ps1
```

### 5. Commit and Push

```bash
git add .
git commit -m "Add amazing feature"
git push origin feature/amazing-feature
```

### 6. Open a Pull Request

- Describe your changes
- Reference any related issues
- Include screenshots if applicable

## Development Setup

### Prerequisites

- Hermes Agent installed
- Playwright MCP or CloakBrowser MCP configured
- Telegram Bot Token

### Local Development

1. Clone to your Hermes skills directory:
   ```bash
   rm -rf ~/.hermes/skills/communication/screenshot-to-telegram
   git clone https://github.com/dimassfeb-09/hermes-screenshot-to-telegram.git ~/.hermes/skills/communication/screenshot-to-telegram
   ```

2. Make changes and test

3. Push changes to your fork

## Code Style

### Bash Scripts

- Use `#!/bin/bash` shebang
- Set `set -e` for error handling
- Use meaningful variable names
- Add comments for complex logic

### PowerShell Scripts

- Use `#Requires -Version 5.1`
- Follow PowerShell naming conventions
- Use approved verbs

### Documentation

- Use clear, concise language
- Include examples
- Keep formatting consistent

## Reporting Issues

- Use GitHub Issues
- Include steps to reproduce
- Include error messages
- Specify your platform (Linux/macOS/Windows)

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

## Questions?

- Open a GitHub Issue
- Join [Hermes Discord](https://discord.gg/hermes)