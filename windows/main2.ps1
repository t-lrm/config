$json = Get-Content -Path "config.json" -Raw | ConvertFrom-Json

$configName = Read-Host "Enter the configuration name (leave empty to run with the default config)"

if ([string]::IsNullOrEmpty($configName)) {
    $configName = "default"
}

function Get-Config {
    param (
        [string]$configName = "default"
    )
    
    # Check that the provided config exists
    if (-not ($json.PSObject.Properties.Name -contains $configName)) {
        throw "Invalid config: '$configName' does not exist."
    }

    # Checks that a default config exists
    if (-not ($json.PSObject.Properties.Name -contains $configName)) {
        throw "Invalid config: no default config found"
    }


    # Check each config with their required properties
    $requiredProperties = "description", "version", "author"
    foreach ($config in $json.PSObject.Properties) {
        foreach ($prop in $requiredProperties) {
            if (-not ($config.Value.PSObject.Properties.Name -contains $prop)) {
                throw "Invalid config: '$($config.Name)' has no '$prop' property"
            }
        }
    } 

    # List of other mandatory properties for the default config
    $defaultProperties = "settings", "packages", "wsl"
    foreach ($prop in $defaultProperties) {
        if (-not ($json.default.Value.PSObject.Properties.Name -contains $prop)) {
            throw "Invalid config: 'default' has no '$prop' property"
        }
    }
}


# This functions returns the content of the specified property
# If the property is not defined in the specified config, then we return the property in the default config
# Available properties are (for now) settings, packages and features
function Get-First-Degree-Property {
    param (
        [string]$configName,
        [string]$property
    )

    if (-not ($json.PSObject.Properties.Name -contains $configName)) {
        throw "Invalid config: '$configName' does not exist."
    }

    if (-not ($json.default.PSObject.Properties.Name -contains $property)) {
        throw "Invalid config: 'default' has no '$property' property"
    }

    if ($json[$configName].PSObject.Properties.Name -contains $configName) {
        return $json[$configName][$property]
    }

    return $json.default[$property]
}

function Install-Packages() {
    param (
        [string]$configName
    )

    # Install chocolatey if it's not already the case
    if (-not (Get-Command choco -ErrorAction SilentlyContinue)) {
        Set-ExecutionPolicy AllSigned -Force
        Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
    }

    # Select the correct package list
    $packages = $json.default.packages
    if ($json[$configName].PSObject.Properties.Name -contains "packages") {
        $packages = $json[$configName].packages
    }

    # Install the packages
    foreach ($pkg in $packages) {
        & choco install $pkg -y
    }

    # Discord installation is specific because of bugs in the installer
    if ($packages -contains "discord") {
        $discordPath = Get-ChildItem "$env:LOCALAPPDATA\Discord\app-*\discord.exe" | Select-Object -First 1
        & $discordPath.FullName --squirrel-firstrun
    }

    # Apply git settings
    $settings = Get-First-Degree-Property -configName $configName -property "settings"
    if ($settings.PSObject.Properties.Name -contains "git") {
        foreach ($prop in $settings.git.PSObject.Properties) {
            & git config --global $prop.Name $prop.Value
        }        
    }
}

function Install-Wsl {
    param (
        [string]$configName
    )

    $wsl = Get-First-Degree-Property -configName $configName -property "wsl"

    if (-not ($wsl.PSObject.Peoperties.Name -contains "enabled")) {
        return
    }

    if ($wsl.enabled) {
        wsl --install --no-distribution
    }

    if (-not ($wsl.PSObject.Peoperties.Name -contains "distros")) {
        return
    }


    foreach ($dist in $wsl.distros) {
        
    }
}

function Install-Wsl-Distro {
    param (
        [string]$DistroName,
        [string]$DownloadUrl,
        [string]$ConfigScript
    )

    $InstallPath = Join-Path "C:\WSL" $DistroName
    $WSLFile  = Join-Path $InstallPath (Split-Path -Path $DownloadUrl -Leaf).ToLower()

    # Create directory if it doesn't exist
    if (-Not (Test-Path $InstallPath)) {
        New-Item -ItemType Directory -Path $InstallPath | Out-Null
    }

    Write-Host "Downloading distro $DistroName..."
    Invoke-WebRequest -Uri $DownloadUrl -OutFile $WSLFile

    foreach($cmd in $ConfigScript) {
        wsl -d $DistroName -- bash -c $instruction
    }

}

function Apply-Regional-Settings {
    param (
        [string]$configName
    )

    $settings = Get-First-Degree-Property -configName $configName -property "settings"

    # Add languages
    if ($settings.PSObject.Properties.Name -contains "languages") {
        $currentLangList = Get-WinUserLanguageList
        foreach ($lang in $settings.languages) {
            $newLanguage = New-WinUserLanguageList $lang
            $currentLangList.Add($newLanguage[0])
        }
        Set-WinUserLanguageList $currentLangList -Force
    }

    # Set date format
    if ($settings.PSObject.Properties.Name -contains "dateFormat") {
        Set-ItemProperty -Path "HKCU:\Control Panel\International" -Name sShortDate -Value $settings.dateFormat
    }
    
    # Set time format
    if ($settings.PSObject.Properties.Name -contains "timeFormat") {
        Set-ItemProperty -Path "HKCU:\Control Panel\International" -Name sTimeFormat -Value $settings.timeFormat
    }
}