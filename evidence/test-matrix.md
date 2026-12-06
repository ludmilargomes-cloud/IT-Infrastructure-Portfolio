# Validation record

Status: Not executed. Record real results below after implementation. The Windows validation script generates a CSV; manually record Linux and recovery checks.

| ID | Test | Procedure | Expected | Actual | Status |
|---|---|---|---|---|---|
| T01 | DNS | Resolve-DnsName dc01.corp.example.test | 192.168.50.10 | — | Pending |
| T02 | LDAP | Test-NetConnection dc01.corp.example.test -Port 389 | True | — | Pending |
| T03 | Domain join | Get-CimInstance Win32_ComputerSystem | PartOfDomain True | — | Pending |
| T04 | Login | whoami | CORP\\lab.user | — | Pending |
| T05 | GPO | gpresult /r and registry check | Lab GPO applied, NoControlPanel=1 | — | Pending |
| T06 | Linux DNS | getent hosts dc01.corp.example.test | 192.168.50.10 | — | Pending |
| T07 | SSH | ssh labuser@192.168.50.30 | Successful login | — | Pending |
| T08 | Linux identity | id labuser | Non-root account | — | Pending |
| T09 | Recovery | Rebuild disposable VM from guide | Configuration restored and retested | — | Pending |
