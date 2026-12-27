param([string]$Name)
$ErrorActionPreference = "Stop"

if ($Name -cnotmatch '^[a-z][a-z0-9_-]{2,19}$') {
    Write-Host "Использование: onboard.ps1 -Name <имя латиницей, 3-20 символов>"
    exit 1
}
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    Write-Host "Ошибка: запустите PowerShell от имени администратора"
    exit 1
}
if (Get-LocalUser -Name $Name -ErrorAction SilentlyContinue) {
    Write-Host "Отказ: пользователь $Name уже существует. Ничего не изменено."
    exit 2
}

$password = Read-Host "Временный пароль для $Name" -AsSecureString
if ($password.Length -lt 8) {
    Write-Host "Ошибка: пароль должен быть не короче 8 символов"
    exit 1
}

if (-not (Get-LocalGroup -Name employees -ErrorAction SilentlyContinue)) {
    New-LocalGroup -Name employees | Out-Null
}
$user = New-LocalUser -Name $Name -Password $password
Add-LocalGroupMember -SID S-1-5-32-545 -Member $Name
Add-LocalGroupMember -Group employees -Member $Name
net user $Name /logonpasswordchg:yes | Out-Null

$dir = "C:\Employees\$Name"
New-Item -ItemType Directory -Path $dir -Force | Out-Null
icacls $dir /inheritance:r /grant:r "*$($user.SID):(OI)(CI)M" "*S-1-5-32-544:(OI)(CI)F" "*S-1-5-18:(OI)(CI)F" | Out-Null
Write-Host "Готово: создан пользователь $Name"