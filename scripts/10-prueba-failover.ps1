# Paso 10. Prueba de failover
# Ejecutar por bloques, en PowerShell como administrador. No correr completo.

# --- O2SECURITYV01 (Vault principal) ---
Stop-Service "PrivateArk Server" -Force
Get-Service "PrivateArk Server"
# Apagar el servidor y no encenderlo hasta el failback (paso 11)

# --- O2SECURITYDR01 (DR Vault) ---
# TcpTestSucceeded debe salir False. Si sale True, no continuar.
Test-NetConnection 192.168.100.31 -Port 1858

$padr = "C:\Program Files (x86)\PrivateArk\PADR\Conf\padr.ini"
Stop-Service "CyberArk Vault Disaster Recovery"
Copy-Item $padr "$padr.antes-failover"
(Get-Content $padr) -replace '^EnableFailover=No', "EnableFailover=No`r`nActivateManualFailover=Yes" | Set-Content $padr
Select-String $padr -Pattern "Failover"
Start-Service "CyberArk Vault Disaster Recovery"

# Esperar unos 3 minutos y buscar PADR0025I
$log = Get-ChildItem "C:\Program Files (x86)\PrivateArk\PADR" -Recurse -Filter padr.log | Select-Object -First 1 -ExpandProperty FullName
Get-Content $log -Tail 25
Get-Service *PrivateArk*, *Disaster* | Select-Object Name, Status

# --- O2SECURITYP01 (PVWA y CPM) ---
Test-NetConnection 192.168.100.34 -Port 1858

# --- O2SECURITYPS01 (PSM), si aparece desconectado en System Health ---
Start-Service "CyberArk Privileged Session Manager"
Get-Service "CyberArk Privileged Session Manager"
