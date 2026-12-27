# Paso 8. Verificación de la replicación

# --- En el Vault principal ---
# New-Item -ItemType Directory -Path "C:\Temp" -Force
# Set-Content "C:\Temp\prueba-dr.txt" "Prueba de replicacion al DR"
# En el PrivateArk Client: crear el safe DR-Prueba y guardar el archivo con Store

# --- En el DR Vault ---
Restart-Service "CyberArk Vault Disaster Recovery"
Start-Sleep -Seconds 120
$log = Get-ChildItem "C:\Program Files (x86)\PrivateArk\PADR" -Recurse -Filter padr.log | Select-Object -First 1 -ExpandProperty FullName
Get-Content $log -Tail 80 | Select-String "DR-Prueba|safes found|Metadata Replication|cycle ended"
