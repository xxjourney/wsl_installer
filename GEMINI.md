# GEMINI.md

## Project Overview
This project provides an automated solution for setting up a Windows Subsystem for Linux (WSL) environment and configuring aesthetic terminal themes using Oh-My-Posh. It is designed to bridge the gap between Windows and Linux environments, ensuring a consistent and visually appealing development experience across both.

The core of the project is a PowerShell automation script that handles the entire lifecycle of WSL installation, font setup, and theme configuration.

## Building and Running

### Prerequisites
- Windows 11
- Windows Terminal installed
- Administrator privileges (for WSL installation)

### Running the Setup
To execute the automated setup, run the following command in an elevated PowerShell terminal:

```powershell
.\AutoSetup.ps1
```

### Script Logic
The script operates in several stages:
1.  **WSL Installation**: Checks for WSL status and triggers `wsl --install` if necessary. It handles reboots by placing a temporary link in the Windows Startup folder.
2.  **Windows Environment**: Installs Oh-My-Posh via `winget`, sets up the Meslo Nerd Font, and downloads the `hul10` theme.
3.  **Windows Terminal Configuration**: Automatically modifies the Terminal's `settings.json` to apply fonts and add a dedicated Ubuntu profile.
4.  **WSL Configuration**: Penetrates the WSL environment to install Linux-native Oh-My-Posh and configures `~/.bashrc`.
5.  **Cleanup**: Removes temporary startup tasks after completion.

## Development Conventions
- **Cross-Platform Consistency**: Configurations (like theme files) are stored in `$HOME\.poshthemes` on Windows and `~/.poshthemes` on Linux to maintain a unified structure.
- **Safety First**: The script performs backups of critical configuration files (e.g., `settings.json.bak`) before making modifications.
- **Idempotency**: The script checks for existing configurations (e.g., in `$PROFILE` or `.bashrc`) before appending new settings to avoid duplication.

## Key Files
- `AutoSetup.ps1`: The main automation engine.
- `WSL notebook.md`: The original documentation and requirements source for the setup process.
