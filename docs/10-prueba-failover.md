# Paso 10. Prueba de failover

En esta prueba detuve el Vault principal y le pasé el control al DR. Como en el paso 7 dejé el failover en manual, el cambio lo activé yo desde `padr.ini`.

## Detener el principal

En O2SECURITYV01:

```powershell
Stop-Service "PrivateArk Server" -Force
Get-Service "PrivateArk Server"
```

![Vault principal detenido](../img/10-principal-detenido.png)

Desde el DR revisé que el puerto del principal ya no respondiera. Este punto importa porque no debe haber dos Vaults activos al mismo tiempo:

```powershell
Test-NetConnection 192.168.100.31 -Port 1858
```

![El puerto 1858 del principal ya no responde](../img/10-puerto-principal.png)

En esa prueba el servidor todavía contestaba el ping porque solo había detenido el servicio. También lo apagué, para que el Vault no volviera a arrancar solo.

## Activar el failover

En O2SECURITYDR01 detuve el servicio de Disaster Recovery, respaldé `padr.ini` y agregué la línea `ActivateManualFailover=Yes`:

```powershell
$padr = "C:\Program Files (x86)\PrivateArk\PADR\Conf\padr.ini"
Stop-Service "CyberArk Vault Disaster Recovery"
Copy-Item $padr "$padr.antes-failover"
(Get-Content $padr) -replace '^EnableFailover=No', "EnableFailover=No`r`nActivateManualFailover=Yes" | Set-Content $padr
Select-String $padr -Pattern "Failover"
Start-Service "CyberArk Vault Disaster Recovery"
```

El Vault del DR no se arranca a mano. Lo hace el propio servicio cuando termina de sincronizar.

## Resultado en el DR

```powershell
$log = Get-ChildItem "C:\Program Files (x86)\PrivateArk\PADR" -Recurse -Filter padr.log | Select-Object -First 1 -ExpandProperty FullName
Get-Content $log -Tail 25
Get-Service *PrivateArk*, *Disaster* | Select-Object Name, Status
```

![Log del failover](../img/10-padr-log.png)

El failover inició a las 22:32:37 y un segundo después el log marcó `PADR0025I Failover process ended successfully`. A las 22:33:08 el servicio dio por terminado el cambio, ya con la orden de arranque del Vault enviada.

![Servicios del DR después del failover](../img/10-servicios-dr.png)

`PrivateArk Server` quedó en `Running`. El servicio de Disaster Recovery se detiene solo al terminar (`PADR0022I`), porque el servidor ya no es réplica.

## Los datos y los componentes

Desde el servidor del PVWA, el puerto 1858 del DR ya responde. En el paso 9 la misma prueba fallaba:

![El puerto 1858 del DR responde](../img/10-puerto-dr.png)

Entré al Vault del DR con el PrivateArk Client, lo que antes del failover no se podía (hallazgo #5). Ahí está `DR-Prueba`, el safe que creé en el principal en el paso 8:

![Safes en el Vault del DR](../img/10-safes-dr.png)

El archivo `prueba-dr.txt` también llegó:

![Archivo de prueba en el DR](../img/10-archivo-prueba-dr.png)

El PSM no se recuperó solo. En System Health salía desconectado y tuve que levantar su servicio en O2SECURITYPS01 (hallazgo #7):

```powershell
Start-Service "CyberArk Privileged Session Manager"
Get-Service "CyberArk Privileged Session Manager"
```

Con eso, el Vault activo es `192.168.100.34` y los tres componentes están conectados a él:

![System Health durante el failover](../img/10-system-health.png)

El DR ya no aparece en un recuadro aparte porque en este momento es el Vault principal y no tiene réplica.
