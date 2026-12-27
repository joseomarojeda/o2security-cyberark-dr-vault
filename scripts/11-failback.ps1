# Paso 11. Regreso al Vault principal (failback)
# Ejecutar por bloques, en PowerShell como administrador. No correr completo.
# Antes de cada bloque, confirmar el servidor con: hostname

# --- 1. O2SECURITYV01: encender SIN red ---
Stop-Service "PrivateArk Server" -Force
Set-Service "PrivateArk Server" -StartupType Manual
Get-Service *PrivateArk* | select Name,Status,StartType
# Conectar la red solo si PrivateArk Server está en Stopped y Manual

# --- 2. O2SECURITYV01: instalar Disaster Recovery apuntando a 192.168.100.34 ---
# setup.exe como administrador, sin reiniciar al terminar
$padr = "C:\Program Files (x86)\PrivateArk\PADR\Conf\padr.ini"
Stop-Service "CyberArk Vault Disaster Recovery"
Copy-Item $padr "$padr.bak"
(Get-Content $padr) -replace '^EnableFailover=Yes', 'EnableFailover=No' | Set-Content $padr
Select-String $padr -Pattern "EnableFailover|FailoverMode"
# Reiniciar el servidor y revisar padr.log

# --- Si el log marca ITATS004E ---
# Cambiar la contraseña del usuario DR en el Vault activo y revisar Trusted Net Areas
Stop-Service "CyberArk Vault Disaster Recovery"
cd "C:\Program Files (x86)\PrivateArk\PADR"
.\CreateCredFile.exe user.ini
mkdir Conf\respaldo
copy Conf\user.ini* Conf\respaldo
move user.ini* Conf -Force
Start-Service "CyberArk Vault Disaster Recovery"
Start-Sleep 180
Get-Content logs\padr.log -Tail 25

# --- 3. Detener los componentes ---
# O2SECURITYP01
iisreset /stop
Stop-Service CyberArk*
# O2SECURITYPS01
Stop-Service "CyberArk Privileged Session Manager"

# --- 4. O2SECURITYV01: última copia ---
Restart-Service "CyberArk Vault Disaster Recovery"
Start-Sleep 180
Get-Content logs\padr.log -Tail 10

# --- 5. O2SECURITYDR01: detener el Vault del DR ---
Stop-Service "PrivateArk Server" -Force
Get-Service *PrivateArk*, *Disaster* | select Name,Status,StartType

# --- 6. O2SECURITYV01: recuperar el control ---
# TcpTestSucceeded debe salir False
tnc 192.168.100.34 -Port 1858
Stop-Service "CyberArk Vault Disaster Recovery"
(Get-Content $padr) -replace '^EnableFailover=No', "EnableFailover=No`r`nActivateManualFailover=Yes" | Set-Content $padr
Select-String $padr -Pattern "Failover"
Start-Service "CyberArk Vault Disaster Recovery"
Start-Sleep 180
Get-Content logs\padr.log -Tail 15
Set-Service "PrivateArk Server" -StartupType Automatic
Set-Service "CyberArk Vault Disaster Recovery" -StartupType Disabled

# --- 7. Levantar los componentes ---
# O2SECURITYP01
Start-Service CyberArk*
iisreset /start
# O2SECURITYPS01
Start-Service "CyberArk Privileged Session Manager"

# --- 8. O2SECURITYDR01: volver a réplica ---
# Hacerlo enseguida. Si el servidor se reinicia antes, su Vault puede arrancar.
# Cambiar la contraseña del usuario DR en el Vault principal y rehacer user.ini
cd "C:\Program Files (x86)\PrivateArk\PADR"
.\CreateCredFile.exe user.ini
copy Conf\user.ini* Conf\respaldo
move user.ini* Conf -Force
$padr = "C:\Program Files (x86)\PrivateArk\PADR\Conf\padr.ini"
Copy-Item $padr "$padr.antes-replica"
(Get-Content $padr) -replace '^FailoverMode=Yes','FailoverMode=No' -notmatch '^(ActivateManualFailover|NextBinaryLogNumberToStartAt|LastDataReplicationTimestamp)' | Set-Content $padr
Get-Content $padr
Start-Service "CyberArk Vault Disaster Recovery"
Start-Sleep 180
Get-Content logs\padr.log -Tail 20
Get-Service *PrivateArk*, *Disaster* | select Name,Status,StartType
