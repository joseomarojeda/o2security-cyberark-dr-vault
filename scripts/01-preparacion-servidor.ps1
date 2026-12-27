# Paso 1. Preparación del servidor del DR Vault O2SECURITYDR01
# Ejecutar en PowerShell como administrador, en el DR Vault.

Get-NetAdapter

New-NetIPAddress -InterfaceAlias "Ethernet0" -IPAddress 192.168.100.34 -PrefixLength 24 -DefaultGateway 192.168.100.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet0" -ServerAddresses 192.168.100.30

Set-TimeZone -Id "Central Standard Time (Mexico)"
Enable-NetFirewallRule -Name FPS-ICMP4-ERQ-In

Set-Service w32time -StartupType Automatic
w32tm /config /manualpeerlist:"192.168.100.30" /syncfromflags:manual /update
Restart-Service w32time
w32tm /resync /force

Rename-Computer -NewName "O2SECURITYDR01" -Restart

# Verificación (después del reinicio)
# hostname
# Get-NetIPConfiguration
# Get-TimeZone
# w32tm /query /status
# Resolve-DnsName o2security.com -Type A
# Test-NetConnection 192.168.100.31 -Port 1858
# Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending"
# (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager").PendingFileRenameOperations

# Desde el DC
# ping 192.168.100.34
