# Run on disposable lab DC only, after forest creation.
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory
Import-Module GroupPolicy
$domain = Get-ADDomain
if ($domain.DNSRoot -ne 'corp.example.test') { throw 'Wrong domain; refusing to run.' }
$base = $domain.DistinguishedName
$ou = "OU=Lab Users,$base"
if (-not (Get-ADOrganizationalUnit -Filter "Name -eq 'Lab Users'" -SearchBase $base -SearchScope OneLevel)) { New-ADOrganizationalUnit -Name 'Lab Users' -Path $base }
if (-not (Get-ADGroup -Filter "SamAccountName -eq 'Lab-Staff'")) { New-ADGroup -Name 'Lab-Staff' -SamAccountName 'Lab-Staff' -GroupScope Global -Path $ou }
if (-not (Get-ADUser -Filter "SamAccountName -eq 'lab.user'")) {
  $password = Read-Host 'Unique lab user password' -AsSecureString
  New-ADUser -Name 'Lab User' -SamAccountName 'lab.user' -UserPrincipalName 'lab.user@corp.example.test' -Path $ou -AccountPassword $password -Enabled $true
}
Add-ADGroupMember -Identity 'Lab-Staff' -Members 'lab.user'
$name = 'Lab - Restrict Control Panel'
if (-not (Get-GPO -Name $name -ErrorAction SilentlyContinue)) { New-GPO -Name $name | Out-Null }
Set-GPRegistryValue -Name $name -Key 'HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer' -ValueName NoControlPanel -Type DWord -Value 1 | Out-Null
if (-not ((Get-GPInheritance -Target $ou).GpoLinks | Where-Object DisplayName -eq $name)) { New-GPLink -Name $name -Target $ou | Out-Null }
Get-ADUser -Identity 'lab.user' | Select-Object SamAccountName,Enabled,DistinguishedName
Get-GPO -Name $name | Select-Object DisplayName,Id,GpoStatus
