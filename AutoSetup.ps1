<#
.SYNOPSIS
Automates WSL installation, Windows Terminal configuration, and Oh-My-Posh setup for Windows and Ubuntu.
#>

param(
    [switch]$PostReboot,
    [string]$WslDistroName = "Ubuntu"
)

# Strip any literal single or double quotes that might have been passed via the shortcut or bat file
$WslDistroName = $WslDistroName.Trim("'").Trim('"')

$StartupFolder = [Environment]::GetFolderPath('Startup')
$ScriptPath = $MyInvocation.MyCommand.Path
$ScriptName = [System.IO.Path]::GetFileName($ScriptPath)

# Function to check for admin privileges
function Test-IsAdmin {
    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# --- STAGE 1: Pre-reboot (WSL Installation) ---
if (-not $PostReboot) {
    Write-Host "Checking WSL and $WslDistroName installation status..." -ForegroundColor Cyan

    $wslStatus = wsl --status 2>&1
    # Convert array output to single string and check if it contains the keywords safely without regex
    $wslStatusStr = $wslStatus | Out-String
    $isWslInstalled = ($wslStatusStr -like "*Default Distribution*" -or $wslStatusStr -like "*預設發行版本*")
    
    $distroInstalled = $false
    if ($isWslInstalled) {
        $distroList = wsl -l -q 2>&1
        # Convert output to string array, decode UTF-16 LE which WSL sometimes outputs, and trim
        $distroListStr = ($distroList | Out-String).Replace("`0", "").Trim()
        if ($distroListStr -match "(?i)\b$WslDistroName\b") {
            $distroInstalled = $true
        }
    }

    if ($isWslInstalled -and $distroInstalled) {
        Write-Host "WSL and $WslDistroName are already installed. Proceeding to environment setup..." -ForegroundColor Green
        # Proceed to next stage directly if already installed
    } else {
        if (-not (Test-IsAdmin)) {
            Write-Host "Administrator privileges are required to install WSL or a new distribution. Please run this script as Administrator." -ForegroundColor Red
            Exit
        }

        Write-Host "Preparing for installation..." -ForegroundColor Yellow
        
        # Copy script to Startup folder with PostReboot flag via a shortcut
        $ShortcutPath = Join-Path -Path $StartupFolder -ChildPath "WSLAutoSetup.lnk"
        $WshShell = New-Object -ComObject WScript.Shell
        $Shortcut = $WshShell.CreateShortcut($ShortcutPath)
        $Shortcut.TargetPath = "powershell.exe"
        $Shortcut.Arguments = "-ExecutionPolicy Bypass -NoExit -File `"$ScriptPath`" -PostReboot -WslDistroName '$WslDistroName'"
        $Shortcut.Save()
        
        Write-Host "Added resume task to Startup folder." -ForegroundColor Green
        
        if (-not $isWslInstalled) {
            Write-Host "Initiating full WSL installation with $WslDistroName..." -ForegroundColor Cyan
            wsl --install -d $WslDistroName
        } else {
            Write-Host "WSL is installed, but $WslDistroName is missing. Installing $WslDistroName..." -ForegroundColor Cyan
            wsl --install -d $WslDistroName
        }
        
        Write-Host "==========================================================" -ForegroundColor Yellow
        Write-Host "Installation initiated. A system reboot might be required." -ForegroundColor Yellow
        Write-Host "If Windows prompts you to restart, please do so." -ForegroundColor Yellow
        Write-Host "After rebooting, this script will automatically resume." -ForegroundColor Yellow
        Write-Host "If no restart is needed, close this window, open a new Terminal and re-run with -PostReboot" -ForegroundColor Yellow
        Write-Host "==========================================================" -ForegroundColor Yellow
        Exit
    }
}

# --- STAGE 2: Post-reboot (Wait for Ubuntu initialization) ---
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "WSL Setup Resumed." -ForegroundColor Cyan
Write-Host "If the Ubuntu terminal window just popped up, please complete" -ForegroundColor Yellow
Write-Host "the initial setup (enter new UNIX username and password)." -ForegroundColor Yellow
Write-Host "==========================================================" -ForegroundColor Cyan
Pause

# --- STAGE 3: Windows Setup (Oh-My-Posh, Font, Theme) ---
Write-Host "`n[1/4] Setting up Windows environment..." -ForegroundColor Cyan

Write-Host "Installing Oh-My-Posh via winget..."
winget install JanDeDobbeleer.OhMyPosh --source winget --accept-package-agreements --accept-source-agreements

$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

Write-Host "Installing Meslo Font..."
oh-my-posh.exe font install meslo

$ThemeDir = "$HOME\.poshthemes"
if (!(Test-Path -Path $ThemeDir)) { 
    New-Item -ItemType Directory -Path $ThemeDir -Force | Out-Null 
    Write-Host "Created theme directory at $ThemeDir" -ForegroundColor Green
}

$ThemePath = "$ThemeDir\hul10.omp.json"
Write-Host "Downloading hul10 theme to $ThemePath..."
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/hul10.omp.json" -OutFile $ThemePath

Write-Host "Configuring PowerShell Profile..."
if (!(Test-Path -Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }
$ProfileContent = Get-Content -Path $PROFILE -ErrorAction SilentlyContinue
$OmpInitStr = "oh-my-posh.exe init pwsh --config `"$ThemePath`" | Invoke-Expression"

if ($ProfileContent -notcontains $OmpInitStr) {
    Add-Content -Path $PROFILE -Value "`n$OmpInitStr"
    Write-Host "Added Oh-My-Posh initialization to profile." -ForegroundColor Green
} else {
    Write-Host "Oh-My-Posh initialization already exists in profile." -ForegroundColor Yellow
}

# --- STAGE 4: Windows Terminal Config ---
Write-Host "`n[2/4] Configuring Windows Terminal..." -ForegroundColor Cyan
$TerminalSettingsPath = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"

if (Test-Path $TerminalSettingsPath) {
    Copy-Item -Path $TerminalSettingsPath -Destination "$TerminalSettingsPath.bak" -Force
    
    $settings = Get-Content -Path $TerminalSettingsPath -Raw | ConvertFrom-Json
    
    # Ensure we are operating on the 'list' array inside 'profiles'
    if ($null -ne $settings.profiles.list) {
        $profilesList = $settings.profiles.list
    } elseif ($settings.profiles -is [array]) {
        # Fallback for older Windows Terminal versions where profiles is just an array
        $profilesList = $settings.profiles
    } else {
        Write-Host "Could not determine Windows Terminal profiles structure. Skipping Terminal config." -ForegroundColor Red
        $profilesList = $null
    }

    if ($null -ne $profilesList) {
        $pwshProfile = $profilesList | Where-Object { $_.name -eq "PowerShell_OhMyPosh" }
        if (-not $pwshProfile) {
            $newPwshProfile = [PSCustomObject]@{
                commandline = "powershell.exe"
                font = [PSCustomObject]@{ face = "MesloLGL Nerd Font" }
                guid = "{e012ac23-e18e-4a49-9c17-1f4d8a1e2f9d}"
                hidden = $false
                name = "PowerShell_OhMyPosh"
            }
            $profilesList += $newPwshProfile
            Write-Host "Added PowerShell_OhMyPosh profile to Windows Terminal." -ForegroundColor Green
        } else {
            $pwshProfile.font = [PSCustomObject]@{ face = "MesloLGL Nerd Font" }
            Write-Host "Updated existing PowerShell_OhMyPosh profile in Windows Terminal." -ForegroundColor Green
        }

        $ubuntuProfileObj = $profilesList | Where-Object { $_.name -eq $WslDistroName -or $_.source -match "Wsl" } | Select-Object -First 1
        if (-not $ubuntuProfileObj) {
            $ubuntuProfileObj = [PSCustomObject]@{
                commandline = "C:\WINDOWS\system32\wsl.exe -d $WslDistroName"
                colorScheme = "Ubuntu"
                font = [PSCustomObject]@{ face = "MesloLGS Nerd Font" }
                source = "Windows.Terminal.Wsl"
                hidden = $false
                icon = "https://assets.ubuntu.com/v1/49a1a858-favicon-32x32.png"
                name = $WslDistroName
                startingDirectory = "~"
            }
            [void]$profilesList.Add($ubuntuProfileObj)
            Write-Host "Added $WslDistroName profile to Windows Terminal." -ForegroundColor Green
        } else {
            $ubuntuProfileObj.font = [PSCustomObject]@{ face = "MesloLGS Nerd Font" }
            
            if ($null -eq $ubuntuProfileObj.colorScheme) {
                $ubuntuProfileObj | Add-Member -MemberType NoteProperty -Name "colorScheme" -Value "Ubuntu" -Force
            } else {
                $ubuntuProfileObj.colorScheme = "Ubuntu"
            }
            
            if ($null -eq $ubuntuProfileObj.icon) {
                $ubuntuProfileObj | Add-Member -MemberType NoteProperty -Name "icon" -Value "https://assets.ubuntu.com/v1/49a1a858-favicon-32x32.png" -Force
            } else {
                $ubuntuProfileObj.icon = "https://assets.ubuntu.com/v1/49a1a858-favicon-32x32.png"
            }

            Write-Host "Updated existing WSL profile in Windows Terminal." -ForegroundColor Green
        }

        # Reorder profiles to put WSL and PowerShell_OhMyPosh at the top of the list safely
        $newList = New-Object System.Collections.ArrayList
        
        if ($ubuntuProfileObj) { [void]$newList.Add($ubuntuProfileObj) }
        if ($pwshProfileObj) { [void]$newList.Add($pwshProfileObj) }
        
        foreach ($prof in $profilesList) {
            if ($prof -ne $ubuntuProfileObj -and $prof -ne $pwshProfileObj) {
                [void]$newList.Add($prof)
            }
        }
        
        # Safely assign back to the correct structure
        if ($null -ne $settings.profiles.list) {
            $settings.profiles.list = $newList.ToArray()
        } else {
            $settings.profiles = $newList.ToArray()
        }

        $settings | ConvertTo-Json -Depth 10 | Set-Content -Path $TerminalSettingsPath
        Write-Host "Windows Terminal settings saved safely." -ForegroundColor Green
    }
} else {
    Write-Host "Windows Terminal settings.json not found at $TerminalSettingsPath. Please install Windows Terminal first." -ForegroundColor Red
}

# --- STAGE 5: WSL Setup ---
Write-Host "`n[3/4] Configuring WSL (Ubuntu) environment..." -ForegroundColor Cyan

Write-Host "Executing root-level dependencies installation inside WSL..."
$wslRootCommands = @"
apt-get update
apt-get install -y unzip wget curl
curl -s https://ohmyposh.dev/install.sh | bash -s
"@
$wslRootCommands | wsl -d $WslDistroName -u root -e bash

Write-Host "Executing user-level theme configuration inside WSL..."
$wslUserCommands = @"
mkdir -p ~/.poshthemes
wget https://github.com/JanDeDobbeleer/oh-my-posh/releases/latest/download/themes.zip -O ~/.poshthemes/themes.zip
unzip -o ~/.poshthemes/themes.zip -d ~/.poshthemes
chmod u+rw ~/.poshthemes/*.omp.json
rm ~/.poshthemes/themes.zip

if ! grep -q 'oh-my-posh init bash' ~/.bashrc; then
    echo '' >> ~/.bashrc
    echo 'export PATH=`$PATH:`$HOME/.local/bin' >> ~/.bashrc
    echo 'eval "`$(oh-my-posh init bash --config '"'"'~/.poshthemes/hul10.omp.json'"'"')"' >> ~/.bashrc
fi
"@
$wslUserCommands | wsl -d $WslDistroName -e bash

Write-Host "WSL configuration completed." -ForegroundColor Green

# --- STAGE 6: Cleanup ---
Write-Host "`n[4/4] Cleaning up..." -ForegroundColor Cyan
$ShortcutPath = Join-Path -Path $StartupFolder -ChildPath "WSLAutoSetup.lnk"
if (Test-Path $ShortcutPath) {
    Remove-Item -Path $ShortcutPath -Force
    Write-Host "Removed startup task." -ForegroundColor Green
}

Write-Host "`n==========================================================" -ForegroundColor Green
Write-Host "All environment setup steps have been completed!" -ForegroundColor Green
Write-Host "Please restart Windows Terminal to enjoy your new themes." -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green
Pause
