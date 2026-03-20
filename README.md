# WSL & Terminal Theme Automation

This project provides an automated, unified setup for installing the Windows Subsystem for Linux (WSL) and configuring aesthetic, unified terminal themes across both Windows PowerShell and WSL Ubuntu. It leverages [Oh-My-Posh](https://ohmyposh.dev/) to bring a consistent, modern CLI experience to your development workflow.

## Features

- **Automated WSL Installation**: Handles the entire `wsl --install` process, including surviving system reboots using a temporary Windows Startup task.
- **Unified Theme Configuration**: Downloads and configures the `hul10` Oh-My-Posh theme for both PowerShell and Bash.
- **Font Setup**: Automatically installs the `Meslo Nerd Font` required for modern terminal icons and glyphs.
- **Windows Terminal Integration**: Safely parses and modifies your Windows Terminal `settings.json` to configure the correct fonts and add a dedicated Ubuntu profile.
- **Cross-Platform Idempotency**: Automatically handles repeated runs safely, preventing duplicated configurations in `$PROFILE` or `~/.bashrc`.

## Prerequisites

- **Windows 11** (or compatible Windows 10 versions supporting WSL 2).
- **Windows Terminal** installed.
- **Administrator Privileges** (required for the initial WSL installation).

## Quick Start

1. Download or clone this repository to your Windows machine.
2. Open Windows Terminal with **PowerShell as Administrator**.
3. Run the setup script using the `Bypass` execution policy:

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
.\AutoSetup.ps1
```

### Installation Flow

The script will guide you through the following automated stages:
1. **Pre-reboot**: Checks if WSL is installed. If not, it initiates the installation and prompts you to restart your computer.
2. **Post-reboot Resume**: After a restart, the script automatically resumes execution, pausing to allow you to set up your newly created Ubuntu UNIX username and password.
3. **Windows Environment**: Installs Oh-My-Posh via Winget, downloads fonts and themes to `$HOME\.poshthemes`, and updates your PowerShell `$PROFILE`.
4. **Terminal Settings**: Backs up and modifies your Windows Terminal settings.
5. **WSL Environment**: Interacts directly with your new Ubuntu distribution to install Linux-native dependencies, Oh-My-Posh, and configure your `~/.bashrc`.
6. **Cleanup**: Removes all temporary startup tasks used during the installation process.

## Customization

By default, the script uses the `hul10.omp.json` theme. To change the theme, you can modify the `$ThemePath` variable inside `AutoSetup.ps1` to point to any other Oh-My-Posh theme URL.

## Architecture & Conventions

- All terminal configurations (themes) are kept consistently in the `.poshthemes` hidden directory on both Windows (`$HOME\.poshthemes`) and Linux (`~/.poshthemes`).
- See [GEMINI.md](GEMINI.md) for more details on the project's structure and development conventions.

## License
MIT License
