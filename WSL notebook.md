# WSL notebook

> This note includes steps I create WSL env, themes of terminal(both Win and Ubuntu)
> 

---

## Initial the WSL service

---

> 
> 
> 
> Preconditions:
> 
> 1. Under Windows 11
> 2. Windows Terminal downloaded.

### WSL install

> Under Windows Terminal(PowerShell), run below command to initial the WSL
> 

```jsx
> wsl --install
```

> After installation completed, restart system then do what ever system told you to do.
> 

## Config the Windows Terminal

---

> After WSL created the Ubuntu or any other Linux system, it will automatically create a setting for that specific OS. But I want something else. So I will refer it then create my own setting for use.
> 

### Make the Terminal pretty

---

> I use oh-my-posh to color the terminal. 
**configs:**
- Font: meslo
- Themes: hul10
> 

> **Installation (In Win - PowerShell)**
> 

```jsx
> winget install JanDeDobbeleer.OhMyPosh --source winget
```

> **Install font (Under PowerShell)**
> 

```jsx
> oh-my-posh.exe font install meslo
```

> **Get the Theme**
In this case, I chose to download the Theme json to local storage.
> 
1. Download the json by below link.

```jsx
https://github.com/JanDeDobbeleer/oh-my-posh/blob/main/themes/hul10.omp.json
```

1. Config the theme
    
    > Run PowerShell for creating the profile doc
    > 
    
    ```jsx
    > if (!(Test-Path -Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force }
    ```
    
    > Edit profile doc
    > 
    
    ```jsx
    > notepad $PROFILE
    ```
    
    > Paste blow to the profile doc (Please replace the path to the precise directory in your case)
    > 
    
    ```jsx
    oh-my-posh.exe init pwsh --config "C:\Users\BrianHsu\Downloads\hul10.omp.json" | Invoke-Expression
    ```
    

> Edit Terminal settings to make sure the font was right.
Go to below path for editing the Terminal settings.
> 

```jsx
%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\
```

```jsx
            {
                "commandline": "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe",
                "font": 
                {
                    "face": "MesloLGL Nerd Font"
                },
                "guid": "{afcc60eb-ef6c-407f-a933-ebe99aac2107}",
                "hidden": false,
                "name": "PowerShell"
            },
```

> Now, the oh-my-posh is settle up. Just need to select the “PowerShell” config we just created to enjoy the theme.
> 

---

### Make the Ubuntu colorful

**<Windows side>**

> Go to below path for editing the Terminal settings.
> 

```jsx
%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\
```

> Add below config to the list of profile (GUID was randomly created)
> 

```jsx
            {
                "commandline": "C:\\WINDOWS\\system32\\wsl.exe -d Ubuntu",
                "font": 
                {
                    "face": "MesloLGS Nerd Font"
                },
                "guid": "{b453ae62-c2c6-4839-a966-009a87ff44bf}",
                "hidden": false,
                "icon": "https://assets.ubuntu.com/v1/49a1a858-favicon-32x32.png",
                "name": "Ubuntu",
                "startingDirectory": "~"
            },	    

```

**<Ubuntu side>**

> Install oh-my-posh
> 

Install unzip before getting ohmyposh.

```jsx
> sudo apt-get install unzip
```

Run below command to install ohmyposh

```jsx
> curl -s https://ohmyposh.dev/install.sh | bash -s
```

Install font that we need.

```jsx
>  oh-my-posh font install Meslo
```

> Get/Set the Themes
> 

Make a directory for storing the themes

```jsx
> mkdir ~/.poshthemes
```

Get themes

```jsx
> wget https://github.com/JanDeDobbeleer/oh-my-posh/releases/latest/download/themes.zip -O ~/.poshthemes/themes.zip
unzip ~/.poshthemes/themes.zip -d ~/.poshthemes
chmod u+rw ~/.poshthemes/*.omp.json
rm ~/.poshthemes/themes.zip
```

Add below code to the bottom of .bashrc to make the theme works whenever the terminal was opened.

```jsx
> vim ~/.bashrc
```

```jsx
export PATH=$PATH:$HOME/.local/bin
eval "$(oh-my-posh init bash --config '~/.poshthemes/hul10.omp.json')"
```

> Now, Ubuntu have the same pretty terminal.
> 

---