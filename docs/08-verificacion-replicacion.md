# Paso 8. Verificación de la replicación

Que el servicio esté corriendo no garantiza que los datos lleguen. Para comprobarlo hice un cambio en el Vault principal y lo busqué en el log del DR.

## Cambio en el principal

Creé un archivo de prueba, sin datos reales:

```powershell
New-Item -ItemType Directory -Path "C:\Temp" -Force
Set-Content "C:\Temp\prueba-dr.txt" "Prueba de replicacion al DR"
```

Desde el PrivateArk Client creé un safe llamado `DR-Prueba` y guardé ahí el archivo con el botón Store:

![Safe DR-Prueba en el Vault principal](../img/08-safe-prueba.png)

## Llegada al DR

Los archivos de los safes se copian cada hora. Para no esperar, reinicié el servicio en el DR, porque al arrancar inicia un ciclo nuevo:

```powershell
Restart-Service "CyberArk Vault Disaster Recovery"
Start-Sleep -Seconds 120
$log = Get-ChildItem "C:\Program Files (x86)\PrivateArk\PADR" -Recurse -Filter padr.log | Select-Object -First 1 -ExpandProperty FullName
Get-Content $log -Tail 80 | Select-String "DR-Prueba|safes found|Metadata Replication|cycle ended"
```

![Replicación del safe de prueba](../img/08-replicacion.png)

El DR tenía 28 safes y encontró 29 en el origen. El que faltaba era `DR-Prueba`: copió sus 3 objetos y cerró el ciclo sin errores. La base de datos se replica por separado y de forma continua, y el log también la reporta funcionando (`PADR0099I`).

No arranqué el Vault del DR para ver el safe, porque mientras es réplica debe seguir detenido. El contenido lo reviso en la prueba de failover. Por la misma razón, el PrivateArk Client no puede entrar al DR en este estado (hallazgo #5).
