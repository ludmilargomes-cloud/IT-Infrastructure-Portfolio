param([string]$OutputPath = "$HOME\lab-results.csv")
# Run as CORP\lab.user on a lab client after policy refresh.
$rows = @()
function Result($Test,$Expected,$Observed,$Pass) {
 [pscustomobject]@{ UTC=(Get-Date).ToUniversalTime().ToString('o'); Test=$Test; Expected=$Expected; Observed=([string]$Observed); Status=$(if($Pass){'PASS'}else{'FAIL'}) }
}
$ips = @((Resolve-DnsName dc01.corp.example.test -Type A -ErrorAction SilentlyContinue | Where-Object Type -eq A).IPAddress)
$rows += Result 'DNS A record' '192.168.50.10' ($ips -join ',') ($ips -contains '192.168.50.10')
$ldap = Test-NetConnection dc01.corp.example.test -Port 389 -InformationLevel Quiet -WarningAction SilentlyContinue
$rows += Result 'LDAP TCP' 'True' $ldap ($ldap -eq $true)
$cs = Get-CimInstance Win32_ComputerSystem
$rows += Result 'Domain join' 'corp.example.test' $cs.Domain ($cs.PartOfDomain -and $cs.Domain -eq 'corp.example.test')
$user = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
$rows += Result 'Domain login' 'CORP\lab.user' $user ($user -eq 'CORP\lab.user')
$policy = Get-ItemPropertyValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer' -Name NoControlPanel -ErrorAction SilentlyContinue
$rows += Result 'User policy' '1' $policy ($policy -eq 1)
$rows | Export-Csv -NoTypeInformation -Path $OutputPath
$rows | Format-Table -AutoSize
