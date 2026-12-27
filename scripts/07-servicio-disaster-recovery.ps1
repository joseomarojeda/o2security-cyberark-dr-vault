# Paso 7. Servicio de Disaster Recovery (PADR)
# Ejecutar en PowerShell como administrador, en el DR Vault. El Vault principal debe estar encendido.

Stop-Service "PrivateArk Server" -Force
Get-Service "PrivateArk Server", "PrivateArk Database" | Select-Object Name, Status, StartType
Test-NetConnection 192.168.100.31 -Port 1858

# Instalar con C:\IDIRA\Disaster Recovery-Rls-v15.2.5.158\setup.exe (Run as administrator)
#   Usuario: DR
#   Vault de producción: 192.168.100.31, puerto 1858

# Failover manual
$padr = "C:\Program Files (x86)\PrivateArk\PADR\Conf\padr.ini"
Stop-Service "CyberArk Vault Disaster Recovery"
Copy-Item $padr "$padr.bak"
(Get-Content $padr) -replace '^EnableFailover=Yes', 'EnableFailover=No' | Set-Content $padr
Select-String $padr -Pattern "EnableFailover|EnableReplicate|FailoverMode"
Start-Service "CyberArk Vault Disaster Recovery"

# Verificación (después de reiniciar)
# Get-Service *PrivateArk*, *Disaster* | Select-Object Name, Status, StartType
# Get-ChildItem "C:\Program Files (x86)\PrivateArk\PADR" -Recurse -Filter padr.log | Get-Content -Tail 15
