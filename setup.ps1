#  Script de configuration Boxstarter
#---------------------------------------

<#
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope LocalMachine -Force
Invoke-Expression -Command ((New-Object System.Net.WebClient).DownloadString('https://boxstarter.org/bootstrapper.ps1'))
Get-Boxstarter -Force

$cred = Get-Credential francois
Install-BoxstarterPackage -Credential $cred -DisableRestart -PackageName https://https://raw.githubusercontent.com/fstemarie/bs_scripts/main/setup.ps1


https://gist.github.com/kfalconspb/ccd0a670bef18d05f78a1dad68783531
https://github.com/treffynnon/Windows-Boxstarter-with-WSL-Ubuntu/blob/master/install.ps1
https://gist.github.com/flcdrg/87802af4c92527eb8a30
https://github.com/hugmanrique/Boxstarter
https://gist.github.com/jessfraz/7c319b046daa101a4aaef937a20ff41f
https://gist.github.com/NickCraver/7ebf9efbfd0c3eab72e9
#>

function beep {
    [console]::beep(200,250); [console]::beep(200,250)
}

Update-ExecutionPolicy Unrestricted

# Ajustement de l'heure
Set-TimeZone -Id "US Eastern Standard Time"

#---------------------------------------
#region Pre-configuration
#---------------------------------------
#region Config Misc Registry hacks
Write-BoxstarterMessage -color Magenta "Config Misc Registry hacks"

# Remove Weather Taskbar Feed
$key = 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Feeds'
Set-ItemProperty -Path $key -Name ShellFeedsTaskbarViewMode -Type DWord -Value 2

# Privacy: Let apps use my advertising ID: Disable
$key = 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo'
If (-not (Test-Path -Path $key)) { New-Item -Path $key }
Set-ItemProperty -Path $key -Name Enabled -Type DWord -Value 0 -Force

# Start Menu: Disable Bing Search Results
Set-ItemProperty -Path HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search -Name BingSearchEnabled -Type DWord -Value 0

# Disable Telemetry (requires a reboot to take effect)
# Note this may break Insider builds for your organization
$key = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection'
Set-ItemProperty -Path $key -Name AllowTelemetry -Type DWord -Value 0 -Force
Get-Service DiagTrack,Dmwappushservice | Stop-Service | Set-Service -StartupType Disabled
# Disables Windows Search
$key = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search'
If (-not (Test-Path -Path $key)) { New-Item -Path $key -ItemType Key }
Set-ItemProperty -Path $key -Name AllowCortana -Type DWORD -Value 0 -Force
# Pour enlever "3D Objects" de l'explorer
# 3D Objects a ete enleve dans Windows 11
$key = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{0DB7E03F-FC29-4DC6-9020-FF41B59E513A}'
if (Test-Path -Path $key) { Remove-Item -Path $key }
$key = 'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{0DB7E03F-FC29-4DC6-9020-FF41B59E513A}'
if (Test-Path -Path $key) { Remove-Item -Path $key }

# Pour pouvoir utiliser le blank password dans Task Scheduler
$key = 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa'
Set-ItemProperty -Path $key -Name LimitBlankPasswordUse -Value 0 -Force
# Pour empecher les suggestions dans le menu demarrer
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
Set-ItemProperty -Path $key -Name SubscribedContent-338388Enabled -Value 0 -Force
# Disable Xbox Gamebar
$key = 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR'
Set-ItemProperty -Path $key -Name AppCaptureEnabled -Type DWord -Value 0 -Force
$key = 'HKCU:\System\GameConfigStore'
Set-ItemProperty -Path $key -Name GameDVR_Enabled -Type DWord -Value 0 -Force
# Disable the Lock Screen (the one before password prompt - to prevent dropping the first character)
$key = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization'
If (-Not (Test-Path $key)) { New-Item -Path $key }
Set-ItemProperty -Path $key -Name NoLockScreen -Type DWord -Value 1 -Force
# Turn off "People" in Taskbar
$key = 'HKCU:SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced\People'
If (-Not (Test-Path -Path $key)) { New-Item -Path $key }
Set-ItemProperty -Path $key -Name PeopleBand -Type DWord -Value 0
# Change Explorer home screen back to "Quick Access"
$key = 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
Set-ItemProperty -Path $key -Name LaunchTo -Type DWord -Value 2 -Force
# Remove "Chat" from the taskbar
Set-ItemProperty -Path $key -Name TaskbarMn -Value 0
# Remove "Widgets" from the taskbar
Set-ItemProperty -Path $key -Name TaskbarDa -Value 0
# Remove "Taskview" Button from the taskbar
Set-ItemProperty -Path $key -Name ShowTaskViewButton -Value 1
# Combine icons/hide labels or show labels/never combine icons on the Taskbar
Set-ItemProperty -Path $key -Name TaskbarGlomLevel -Value 0
# 0 = Combine icons/hide labels (default)
# 1 = Combine icons when full/Show labels
# 3 = Never combine icons/Show labels
#endregion

#---------------------------------------
#region Options Explorer
Write-BoxstarterMessage -color Magenta "Options Explorer"
# Fait afficher les extensions de fichier dans explorer
# Set-ItemProperty -Path HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced -Name HideFileExt -Value 0
# Cache les fichiers caches dans explorer
# Set-ItemProperty -Path HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced -Name Hidden -Value 1
# N'affiche pas de case a cocher dans explorer
# Set-ItemProperty -Path HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced -Name AutoCheckSelect -Value 0
Set-ItemProperty -Path HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced -Name NavPaneExpandToCurrentFolder -Value 1
Set-ItemProperty -Path HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced -Name NavPaneShowAllFolders -Value 1
Set-ItemProperty -Path HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced -Name MMTaskbarEnabled -Value 1
# 0 = Don't show taskbar on multiple displays
# 1 = Show taskbar on multiple displays

Set-ItemProperty -Path HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced -Name MMTaskbarMode -Value 2
# 0 = Show taskbar buttons on all taskbars
# 1 = Show taskbar buttons on main taskbar and taskbar where window is open
# 2 = Show taskbar buttons on taskbar where window is open

# Cache Gallery
$key = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Desktop\NameSpace_41040327\{e88865ea-0e1c-4e20-9aa6-edcd0212c87c}'
Remove-Item -Path $key -Force

# These make "Quick Access" behave much closer to the old "Favorites"
# Disable Quick Access: Recent Files
Set-ItemProperty -Path HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer -Name ShowRecent -Type DWord -Value 0
# Set-ItemProperty -Path HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer -Name ShowRecent -Type DWord -Value 1
# Disable Quick Access: Frequent Folders
Set-ItemProperty -Path HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer -Name ShowFrequent -Type DWord -Value 0
# Set-ItemProperty -Path HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer -Name ShowFrequent -Type DWord -Value 1
Set-WindowsExplorerOptions `
    -EnableOpenFileExplorerToQuickAccess `
    -EnableShowFileExtensions `
    -EnableExpandToOpenFolder `
    -DisableShowFullPathInTitleBar `
    -DisableShowRecentFilesInQuickAccess `
    -DisableShowFrequentFoldersInQuickAccess `
    -DisableShowHiddenFilesFoldersDrives `
    -DisableShowRibbon `
    -DisableShowProtectedOSFiles

[Environment]::SetEnvironmentVariable("APPLICATIONS", "D:\applications", "Machine")
[Environment]::SetEnvironmentVariable("SERVICES", "D:\services", "Machine")
[Environment]::SetEnvironmentVariable("AUTOMATION", "D:\automation", "Machine")
#endregion Options Explorer

#---------------------------------------
#region movefolders
Write-BoxstarterMessage -color Magenta "Deplace les dossiers Utilisateur"
Move-LibraryDirectory -libraryName "Desktop" -newPath D:\$env:USERNAME\Desktop
Move-LibraryDirectory -libraryName "Favorites" -newPath D:\$env:USERNAME\Favorites
Move-LibraryDirectory -libraryName "My Music" -newPath D:\$env:USERNAME\Music
Move-LibraryDirectory -libraryName "My Pictures" -newPath D:\$env:USERNAME\Pictures
Move-LibraryDirectory -libraryName "My Video" -newPath D:\$env:USERNAME\Videos
Move-LibraryDirectory -libraryName "Personal" -newPath D:\$env:USERNAME\Documents
Move-LibraryDirectory -libraryName "{374DE290-123F-4565-9164-39C4925E467B}" -newPath D:\$env:USERNAME\Downloads
#endregion movefolders

#---------------------------------------
#region features
Write-BoxstarterMessage -message "Removing unwanted features"
Disable-WindowsOptionalFeature -Online -NoRestart -FeatureName WorkFolders-Client
Disable-WindowsOptionalFeature -Online -NoRestart -FeatureName SMB1Protocol
#endregion features

#---------------------------------------
#region Enleve les applications non desirees
Write-BoxstarterMessage -color Magenta "Enleve les applications non desirees"
$ErrPref = $ErrorActionPreference
$ErrorActionPreference = "SilentlyContinue"
Get-AppxPackage Microsoft.3DBuilder | Remove-AppxPackage
Get-AppxPackage Microsoft.BingFinance | Remove-AppxPackage
Get-AppxPackage Microsoft.BingNews | Remove-AppxPackage
Get-AppxPackage Microsoft.BingSports | Remove-AppxPackage
Get-AppxPackage Microsoft.BingWeather | Remove-AppxPackage
Get-AppxPackage *BubbleWitch* | Remove-AppxPackage
Get-AppxPackage *Disney* | Remove-AppxPackage
Get-AppxPackage *CandyCrush* | Remove-AppxPackage
Get-AppxPackage Microsoft.CommsPhone | Remove-AppxPackage
Get-AppxPackage *Autodesk* | Remove-AppxPackage
Get-AppxPackage *Dropbox* | Remove-AppxPackage
Get-AppxPackage *Facebook* | Remove-AppxPackage
Get-AppxPackage Microsoft.WindowsFeedbackHub | Remove-AppxPackage
Get-AppxPackage Microsoft.Getstarted | Remove-AppxPackage
Get-AppxPackage *Keeper* | Remove-AppxPackage
Get-AppxPackage Microsoft.WindowsMaps | Remove-AppxPackage
Get-AppxPackage *MarchofEmpires* | Remove-AppxPackage
Get-AppxPackage *McAfee* | Remove-AppxPackage
Get-AppxPackage Microsoft.Messaging | Remove-AppxPackage
Get-AppxPackage *Minecraft* | Remove-AppxPackage
Get-AppxPackage *Netflix* | Remove-AppxPackage
Get-AppxPackage Microsoft.MicrosoftOfficeHub | Remove-AppxPackage
Get-AppxPackage Microsoft.OneConnect | Remove-AppxPackage
Get-AppxPackage Microsoft.Office.OneNote | Remove-AppxPackage
Get-AppxPackage Microsoft.WindowsPhone | Remove-AppxPackage
Get-AppxPackage Microsoft.Windows.Photos | Remove-AppxPackage
Get-AppxPackage *Plex* | Remove-AppxPackage
Get-AppxPackage *Solitaire* | Remove-AppxPackage
Get-AppxPackage Microsoft.Office.Sway | Remove-AppxPackage
Get-AppxPackage *Twitter* | Remove-AppxPackage
Get-AppxPackage Microsoft.XboxApp | Remove-AppxPackage
Get-AppxPackage Microsoft.XboxIdentityProvider | Remove-AppxPackage
Get-AppxPackage Microsoft.ZuneMusic | Remove-AppxPackage
Get-AppxPackage Microsoft.ZuneVideo | Remove-AppxPackage
Get-AppxPackage Facebook.Facebook | Remove-AppxPackage
Get-AppxPackage TuneIn.TuneInRadio | Remove-AppxPackage
Get-AppxPackage Microsoft.MinecraftUWP | Remove-AppxPackage
Get-AppxPackage Microsoft.MicrosoftSolitaireCollection | Remove-AppxPackage
Get-AppxPackage KeeperSecurityInc.Keeper | Remove-AppxPackage
Get-AppxPackage 2FE3CB00.PicsArt-PhotoStudio | Remove-AppxPackage
Get-AppxPackage 9E2F88E3.Twitter | Remove-AppxPackage
Get-AppxPackage *Twitter | Remove-AppxPackage
Get-AppxPackage *MarchofEmpires | Remove-AppxPackage
Get-AppxPackage king.com.* | Remove-AppxPackage
Get-AppxPackage Microsoft.3DBuilder | Remove-AppxPackage
Get-AppxPackage *Bing* | Remove-AppxPackage
Get-AppxPackage Microsoft.Office.Word | Remove-AppxPackage
Get-AppxPackage Microsoft.Office.PowerPoint | Remove-AppxPackage
Get-AppxPackage Microsoft.Office.Excel | Remove-AppxPackage
Get-AppxPackage Microsoft.MicrosoftOfficeHub | Remove-AppxPackage
Get-AppxPackage DellInc.PartnerPromo | Remove-AppxPackage
Get-AppxPackage Microsoft.Office.OneNote | Remove-AppxPackage
Get-AppxPackage Microsoft.MicrosoftSolitaireCollection | Remove-AppxPackage
Get-AppxPackage Microsoft.YourPhone | Remove-AppxPackage
Get-AppxPackage *XBox* | Remove-AppxPackage
Get-AppxPackage Microsoft.MixedReality.Portal | Remove-AppxPackage
Get-AppxPackage Microsoft.Microsoft3DViewer | Remove-AppxPackage
Get-AppxPackage SpotifyAB.SpotifyMusic | Remove-AppxPackage
Get-AppxPackage Microsoft.MSPaint | Remove-AppxPackage
Get-AppxPackage Microsoft.People | Remove-AppxPackage
Get-AppxPackage Microsoft.SkypeApp | Remove-AppxPackage
$ErrorActionPreference = $ErrPref
#endregion

#---------------------------------------
#region Installe les applications choco
Write-BoxstarterMessage -color Magenta "Installe les applications"
choco install chocolateyGUI -y
choco install 7zip.install -y
choco install powershell-core -y
choco install oh-my-posh -y
choco install poshgit -y
choco install sudo -y
choco install firefox -y
choco install thunderbird -y
choco install vlc -y
#endregion

#---------------------------------------
#region Installe les applications du Store Microsoft
winget install --id Microsoft.WindowsTerminal # Windows Terminal
winget install --id TheDocumentFoundation.LibreOffice
#endregion

#---------------------------------------
#region Git
Write-BoxstarterMessage -color Magenta "Installation de Git"
choco install git.install -y
choco install git-credential-manager-for-windows -y

git config --global --replace-all core.editor C:/Windows/gvim.bat
git config --global --replace-all user.name fstemarie
git config --global --replace-all user.email 14352349+fstemarie@users.noreply.github.com
git config --global --replace-all user.signingkey 2BADB96BFA63C75C
git config --global --replace-all commit.gpgsign true
git config --global --replace-all url.francois@sklad:/l/git/francois/.insteadof sklad:
git config --global --replace-all filter.encrypt.clean 'gpg -v -e -a --batch -r 2BADB96BFA63C75C'
git config --global --replace-all filter.encrypt.smudge 'gpg -d --batch'
git config --global --replace-all filter.encrypt.required true
git config --global --replace-all credential.helper manager
git config --global --replace-all init.defaultbranch master
#endregion

#---------------------------------------
#region Vim
Write-BoxstarterMessage -color Magenta "Installation de gVim"
choco install vim -y
$vimfiles = "D:\francois\vimfiles"
# Cree la structure des fichiers de configuration
New-Item -Force -ItemType Directory -Path "$vimfiles\autoload"
New-Item -Force -ItemType Directory -Path "$vimfiles\plugged"
# Cree le lien symbolique du profile vers la configuration vim
$name = "vimfiles"
if (-not (Test-Path -Path "$path\$name")) {
    New-Item -Force -ItemType SymbolicLink `
        -Path $env:USERPROFILE -Name $name -Target $vimfiles
}
$desktop = [Environment]::GetFolderPath("CommonDesktopDirectory")
Remove-Item -Path "$desktop\gVim Easy*.lnk" -ErrorAction SilentlyContinue
Remove-Item -Path "$desktop\gVim Read*.lnk" -ErrorAction SilentlyContinue
#endregion

#---------------------------------------
#region WSL
# Write-BoxstarterMessage -message "Setting up WSL"
# wsl --install
# wsl --update
# wsl --set-default-version 2
#endregion

#------------------------------------
#region rclone

Write-BoxstarterMessage -color Magenta "Installation de rclone"
choco install rclone -y
choco install winfsp -y

$rclone = "D:\services\rclone"
$DesktopIniContent = @"
[.ShellClassInfo]
IconResource=rclone.ico
IconIndex=0
ConfirmFileOp=0
"@
$iconData = @"
Qk02MAAAAAAAADYAAAAoAAAAQAAAAEAAAAABABgAAAAAAAAwAADEDgAAxA4AAAAAAAAAAAAA////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////+vby7uPX6dvL5NK/6tzN8Ofc9/Lt/////////////////////////////////////////////////////////////////////////vry/PTg+/DY++3P+/DW/PTh/vv1/////////////////////////////////////////////////////////////////////////////////////////////////////////////////Pr34tC7yqmEtodTrXk/rXk/rXk/rXk/rXk/rXk/rXk/tohVyqiC38q0+vj0/////////////////////////////////////////vv0+uvI9tud88998spw8spw8spw8spw8spw8spw8spw89CA992k+uzN/v35////////////////////////////////////////////////////////////////////////////////////////9vDp0LKRsYBJrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/sX9Iza2K8uvi/////////////////////////fbn996l8st08spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8814+OGu/vnw/////////////////////////////////////////////////////////////////////////Pr31bqcr31ErXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/r3xD0bOT+vby/////////vv199+o8sty8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8sx0+OO0//37////////////////////////////////////////////////////////////8enfu5BfrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/t4lW9O7m////+/HY889+8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw9NOH/fbm////////////////////////////////////////////////////5dTCsH5GrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/t4lW9e7n////+ejB8sty8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw88x3++7S////////////////////////////////////////////4c65rntBrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/tIVQ9O3l////+ee+8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8sty+uzL////////////////////////////////////6NnIr3xDrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rntB6dzN////+unF8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8sty/PHZ////////////////////////////9e/os4JNrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/0rWV/////PPe8stz8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8815/fjs/////////////////////v79wJdrrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/t4lW+/n3//369NGE8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw9daS///+////////////////38qzrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/49G9////+OOz8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw+uvK/////////////Pv5tYdTrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/sH5Hu5Fhw51yv5ZosYBJrXk/rXk/wZlt//7+/ffq8stz8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw88x39dWN9diW9NSK8stz8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw89CA//77////////3smyrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/v5Zo5tXE/Pr4/////////////v796dzNxaF47+Xa////9tqb8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw9tqa+/DY//79//////////////37++7R9daQ8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw+uzL////////vpVorXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/r3xD3ceu//7+////////////////////////////////////+/DX8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw88x3++7R///////////////////////////////////++ejA8stz8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw9daR////9O3lrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rnpB5tXE//////////////////////////////////////////789NOH8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw88x2/PTg////////////////////////////////////////////++3P8sty8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spx/vnv3smxrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/1bud////////////////////////////////////////////+ejB8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw+urH////////////////////////////////////////////////////+OO08spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw+urHy6qGrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/tYdT/Pr3/////////////////////////////////////////vv088568spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw9deU/////////////////////////////////////////////////////////v3588998spw8spw8spw8spw8spw8spw8spw8spw8spw8spw99+ovpVnrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/1LiZ////////////////////////////////////////////++/V8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8sty/fXl////////////////////////////////////////////////////////////+OOy8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw9daQtIVQrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/697Q///////////////////////////////////////////////+9deS8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw9+Cq/////////////////////////////////////////////////////////////////PHZ8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw889/sH1FrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/9e/o/////////////////////////////////////////////////PXk8spx8spw8spw8spw8spw8spw8spw8spw8spw8856/vv0/////////////////////////////////////////////////////////////////vnv8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw88x2rntCrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/+fXx////////////////////////////////////////////////////99+o8spw8spw8spw8spw8spw8spw8spw8spw+ejB/////////////////////////////////////////////////////////////////////vry8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8stzsoFLrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/8ejf/////////////////////////////////////////////////////vrz88148spw8spw8spw8spw8spw8spw9NOH//78/////////////////////////////////////////////////////////////////////fbn8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8856uYxarXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/38u1////////////////////////////////////////////////////////+unF9dWN9dWN9dWN9dWN9dWN9dWN+/HY////////////////////////////////////////////////////////////////////////+urH8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw9NKFxaB3rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/xJ91////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////9diV8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw9tqb1LmbrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXpA7eHU/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////PPg8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw+OS26dvLrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/uo1c+vfz/////////////////////////////////////////////////////////////////////////////////////////////////PDX+ue++ue++ue++ue++ue++ue+/vnv/////////////////vz39NOH8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw/PLc/fv6soJMrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/wZlt+fXx/////////////////////////////////////////////////////////////////////////////////////////vrz+eS1+eO0+eO0+eO0+eO0+eO0+eO0+unF/////////////vv19daS8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8856//78////zrCNrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/uIpY5dXD////////////////////////////////////////////////////////////////////////////////////++vJ+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/fXl/////fbn9NCB8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw+OGu////////8ungrnpBrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/uo9e1Lma4s+66dvM6dvM6dvM6dvM6dvM6dvM6dvM6dvM9O3l/////////////////////////////////fbn+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+ua8//78/vz4889+8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8sty/ffp////////////yaaArXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/uYxa/fv6//////////////////////////79+ue/+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/PHZ////+uvJ8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw8spw992k////////////////9vDpsX9IrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/2cGm/////////////////////////fTh+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eS3/vz2///+9dWO8spw8spw8spw8spw8spw8spw8spw8spw8spw8814/vnv////////////////////3MaurXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/sYBJ9/Lt/////////////////////vz2+eS3+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0++3O/////PLc8spw8spw8spw8spw8spw8spw8spw8spw8spw+uzL////////////////////////////yKV+rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/zKyI/////////////////////////PHZ+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/vnv////9diW8spw8spw8spw8spw8spw8spw8spw992j/////////////////////////////////Pr4wZpurXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rnpB7uPX//////////////////////78+ua8+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0++vK////++/V8spw8spw8spw8spw8spw8spw9diW//77////////////////////////////////////+vj0wptvrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/2L+k/////////////////////////fXk+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/vv0///+89CA8spw8spw8spw8spw9diU/v35/////////////////////////////////////////////Pv5zKuHrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/tYdT+/n2////////////////////////////+unF+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/PHY////996n8spw8spw8spw99+p//78////////////////////////////////////////////////////////4c+6s4ROrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/4c65/////////////////////////////////vrw+eO1+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+ujC////++3P8spw889+++3O////////////////////////////////////////////////////////////////////+fXx0LOSsH5HrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/v5Zp//7+////////////////////////////////////++3P+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0//35/vv1+OOz/vz4////////////////////////////////////////////////////////////////////////////////+PPu2cClu5BfrXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXk/rXpA7eLW/////////////////////////////////////////vry+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/fjs////////////////////////////////////////////////////////////////////////////////////////////////////////9e/o4c6507eYx6N7w5xxvZRlvZRlvZRlvZRlvZRlvZRlvZRlvZRl0rWV////////////////////////////////////////////////+ujB+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/PPg/////////////////////////////////////////////////////////////////////////////////////////////////fjr/fbn//36////////////////////////////////////////////////////////////////////////////////////////////////////++7S+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/PHa/////////////////////////////////////////////////////////////////////////////////////////////////PHY+eO0+eO1+unE++7S/PHb/fTh/fTh/fTh/fTh/fTh/vnw/////////////////////////////////////////////////////////////////PDX+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/PDW/////////////////////////////////////////////////////////////////////////////////////////////////PHY+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0++/T/////////////////////////////////////////////////////////////////PDW+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/PDY/////////////////////////////////////////////////////////////////////////////////////////////////PLb+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0++vL////////////////////////////////////////////////////////////////++zL+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/PLc/////////////////////////////////////////////////////////////////////////////////////////////////fbm+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eW6///+//////////////////////////////////////////////////////////79+eW5+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/fXl/////////////////////////////////////////////////////////////////////////////////////////////////vrx+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/fXk/////////////////////////////////////////////////////////fXj+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/vrx//////////////////////////////////////////////////////////////////////////////////////////////////79+eW4+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+ua9//36//////////////////////////////////////////////////37+ua8+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eS4///+////////////////////////////////////////////////////////////////////////////////////////////////////++3O+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0++vK//79//////////////////////////////////////////79++vJ+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0++zM/////////////////////////////////////////////////////////////////////////////////////////////////////////fXl+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0++rI/vz4/////////////////////////////////vz3++rH+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/fXl//////////////////////////////////////////////////////////////////////////////////////////////////////////79+ua7+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eW5/PHb/vz3/////////////////vz3/PHZ+eW5+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+uW6//79/////////////////////////////////////////////////////////////////////////////////////////////////////////////PLd+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+ue9++rH++rI+ue9+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/PHb//////////////////////////////////////////////////////////////////////////////////////////////////////////////////77+ua7+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+ua7//77/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////fXl+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/fXl////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////++3O+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0++3P//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////78+ujC+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+unD//78/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////v35+ufA+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+ujB/v35/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////vz4+unF+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+unF//35//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////79++7T+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0/O/T//79/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////ffq+ufA+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+ufA/fjs///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////+/fTi+ujB+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+eO0+ujB/fXj///+/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////vnv/PDX+unE+eS1+eO0+eO0+eO0+eO0+eO0+eO0+eS1+unD/PDX/vnv//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////79/vrz/fjr/fbm/fbm/fjs/vrz//7+////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
"@
$iconData = [System.Convert]::FromBase64String($iconData)

Write-BoxstarterMessage -color Magenta "Configuration de rclone"

# Creer la variable d'environnement RCLONE_CONFIG
[Environment]::SetEnvironmentVariable("RCLONE_CONFIG", "$rclone\rclone.conf", "Machine")

# Prepare le dossier et y applique l'icone
if (Test-Path -Path $rclone) {
    $dst = "$rclone.{0}" -f $(Get-Date -UFormat %s)
    Move-Item -Path $rclone -Destination $dst
}
New-Item -ItemType Directory -Force -Path $rclone
Set-ItemProperty -Path $rclone -Name Attributes -Value System
$DesktopIni = New-Item -Force -ItemType File -Path (Join-Path $rclone "desktop.ini")
$DesktopIni.Attributes = "System,Hidden"
Add-Content -Path $DesktopIni.FullName -Value $DesktopIniContent
[System.IO.File]::WriteAllBytes((Join-Path $rclone "rclone.ico"), $iconData)

# Donne plein acces a l'utilisateur francois
$Account = [System.Security.Principal.NTAccount]"francois"
$Acl = Get-Acl -Path $rclone
$Acl.SetAccessRuleProtection($false, $false)
$Acl.SetOwner($Account)
Set-Acl -Path $rclone -AclObject $Acl
Get-ChildItem -Path $rclone -Recurse | Set-Acl -AclObject $Acl

# Cree les services
$cmd = @(
'C:\ProgramData\chocolatey\bin\rclone.exe mount cloud:/ X:',
'--volname Cloud --links --network-mode',
'--vfs-cache-mode full',
'--vfs-cache-max-size 2G',
'--vfs-cache-max-age 1h',
'--vfs-read-ahead 128M',
'--buffer-size 32M',
'--dir-cache-time 72h',
'--poll-interval 15s',
'--cache-dir D:\services\rclone\cache'
)
$params = @{
    Name = "*rclone_cloud"
    DisplayName = "Rclone Cloud Mount Service"
    BinaryPathName = ($cmd -join ' ')
}
Remove-Service -Name '*rclone_cloud'
New-Service @params
#endregion

If (Test-PendingReboot) { Invoke-Reboot }
beep
