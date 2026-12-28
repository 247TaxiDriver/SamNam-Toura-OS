#Requires -RunAsAdministrator
$ErrorActionPreference = 'Continue'
$Owner = 'Sami Slman Toura'
$Org = 'QOSAMI-TOURA'
$Label = 'QOSAMI-Core'
$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$Backup = Join-Path $env:USERPROFILE "QOSAMI-Backup-$Stamp"
New-Item -ItemType Directory -Force -Path $Backup | Out-Null
Start-Transcript -Path (Join-Path $Backup 'QOSAMI-Core-Brand.log') -Force | Out-Null
Write-Host "QLANG::QOSAMI-Core|OWNER=SamiSlmanToura|BRAND"
reg export 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\OEMInformation' (Join-Path $Backup 'OEMInformation.reg') /y | Out-Null
reg export 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion' (Join-Path $Backup 'CurrentVersion.reg') /y | Out-Null
Get-Volume | Format-Table -AutoSize | Out-File (Join-Path $Backup 'volumes-before.txt')
Get-Service | Select-Object Name,Status,StartType | Export-Csv (Join-Path $Backup 'services-before.csv') -NoTypeInformation
try { Set-Volume -DriveLetter C -NewFileSystemLabel $Label; Write-Host "C_LABEL=$Label" } catch { Write-Warning $_ }
$Oem = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\OEMInformation'
New-Item -Path $Oem -Force | Out-Null
Set-ItemProperty $Oem Manufacturer "$Org ($Owner)"
Set-ItemProperty $Oem Model 'QOSAMI-Core Sovereign System'
Set-ItemProperty $Oem SupportHours '24/7 Quantum Mesh'
Set-ItemProperty $Oem SupportURL 'https://qosamicore.io'
$Cv = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
Set-ItemProperty $Cv RegisteredOwner $Owner
Set-ItemProperty $Cv RegisteredOrganization $Org
$Safe = @('EventLog','Schedule','W32Time','Dhcp','Dnscache','BFE','MpsSvc','LanmanWorkstation','Themes','Audiosrv','Spooler','wuauserv')
foreach ($Name in $Safe) {
  $Svc = Get-Service -Name $Name -ErrorAction SilentlyContinue
  if (-not $Svc) { Write-Host "SERVICE_MISSING=$Name"; continue }
  if ($Svc.StartType -eq 'Disabled') {
    $Mode = if ($Name -eq 'wuauserv') { 'Manual' } else { 'Automatic' }
    Set-Service -Name $Name -StartupType $Mode
    Write-Host "SERVICE_ENABLED=$Name $Mode"
  }
  if ($Svc.Status -ne 'Running' -and $Name -ne 'wuauserv') {
    Start-Service -Name $Name -ErrorAction SilentlyContinue
    Write-Host "SERVICE_STARTED=$Name"
  }
}
Get-Volume -DriveLetter C | Format-List DriveLetter,FileSystemLabel,FileSystem,Size,SizeRemaining
Get-ItemProperty $Oem | Format-List Manufacturer,Model,SupportHours,SupportURL
Get-ItemProperty $Cv | Format-List RegisteredOwner,RegisteredOrganization,ProductName
Get-Service -Name $Safe -ErrorAction SilentlyContinue | Format-Table Name,Status,StartType -AutoSize
$Manifest = Join-Path $Backup 'QOSAMI-Core-SIGN.txt'
"QLANG::SIGN|OWNER=$Owner|LABEL=$Label|TIME=$Stamp" | Out-File $Manifest
Get-FileHash $PSCommandPath -Algorithm SHA512 | Format-List | Out-File $Manifest -Append
Get-FileHash $Manifest -Algorithm SHA512 | Format-List
$Cert = Get-ChildItem Cert:\LocalMachine\My -CodeSigningCert -ErrorAction SilentlyContinue | Where-Object Subject -match 'TouraSami|QOSAMI' | Select-Object -First 1
if ($Cert) { Set-AuthenticodeSignature -FilePath $PSCommandPath -Certificate $Cert -HashAlgorithm SHA256 | Format-List Status,StatusMessage }
else { Write-Host 'SIGN_HASH_ONLY_NO_CODESIGN_CERT' }
Write-Host "BACKUP=$Backup"
Write-Host 'QLANG::QOSAMI-Core_DONE'
Stop-Transcript | Out-Null
