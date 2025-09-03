# Enable Windows Sandbox
Enable-WindowsOptionalFeature -FeatureName Containers-DisposableClientVM -Online -NoRestart

# Add French keyboard
$currentLangList = Get-WinUserLanguageList
$french = New-WinUserLanguageList fr-FR
$currentLangList.Add($french[0])
Set-WinUserLanguageList $currentLangList -Force

# Set the short date and time format
Set-ItemProperty -Path "HKCU:\Control Panel\International" -Name sShortDate -Value "dd/MM/yyyy"
Set-ItemProperty -Path "HKCU:\Control Panel\International" -Name sTimeFormat -Value "HH:mm:ss"
