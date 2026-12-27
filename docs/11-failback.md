# Paso 11. Regreso al Vault principal (failback)

Con la prueba terminada, el Vault principal tenía que volver a operar y el DR regresar a ser réplica. Este paso fue el más largo del proyecto y donde salieron más hallazgos.

## Por qué no descarté lo del DR

Mi primera idea era encender el principal y olvidarme de lo que hubiera cambiado en el DR. Antes revisé las fechas de los archivos de credenciales de PVWA, CPM y PSM:

![Credenciales del PVWA](../img/11-fechas-pvwa.png)

![Credenciales del CPM](../img/11-fechas-cpm.png)

![Credenciales del PSM](../img/11-fechas-psm.png)

El failover fue a las 22:32. El PVWA cambió sus credenciales a las 22:33, y el CPM y el PSM a las 22:42. El principal tenía las anteriores, así que al descartar los cambios los componentes podían quedarse sin acceso (hallazgo #8). Por eso primero copié los datos del DR al principal y después regresé el control.

## Encender el principal sin red

El Vault principal arranca solo con Windows. Para no tener dos Vaults activos, encendí la máquina con la tarjeta de red desconectada, detuve el servicio y lo pasé a Manual:

```powershell
Stop-Service "PrivateArk Server" -Force
Set-Service "PrivateArk Server" -StartupType Manual
Get-Service *PrivateArk* | select Name,Status,StartType
```

![El Vault principal arrancó solo](../img/11-principal-arranque.png)

![El Vault principal detenido y en Manual](../img/11-principal-manual.png)

Ya con la red conectada, el servidor respondía al ping y su puerto 1858 seguía cerrado:

![Red del principal con el Vault detenido](../img/11-principal-con-red.png)

## Copiar los datos del DR al principal

En O2SECURITYV01 instalé el mismo paquete de Disaster Recovery del paso 7. La diferencia es la dirección, que ahora es la del DR: `192.168.100.34`.

Antes de reiniciar desactivé el failover automático, para que el principal no tomara el control si fallaba la copia:

```powershell
$padr = "C:\Program Files (x86)\PrivateArk\PADR\Conf\padr.ini"
Stop-Service "CyberArk Vault Disaster Recovery"
Copy-Item $padr "$padr.bak"
(Get-Content $padr) -replace '^EnableFailover=Yes', 'EnableFailover=No' | Set-Content $padr
Select-String $padr -Pattern "EnableFailover|FailoverMode"
```

![padr.ini del principal](../img/11-padr-ini-principal.png)

La primera copia falló con `ITATS004E Authentication failure for User DR` (hallazgo #9). La contraseña que yo conocía ya no era la vigente. Le puse una nueva al usuario DR en el Vault activo, lo reactivé porque los reintentos lo habían suspendido y rehíce el archivo de credenciales:

```powershell
cd "C:\Program Files (x86)\PrivateArk\PADR"
.\CreateCredFile.exe user.ini
mkdir Conf\respaldo
copy Conf\user.ini* Conf\respaldo
move user.ini* Conf -Force
Start-Service "CyberArk Vault Disaster Recovery"
```

En `CreateCredFile` respondí el usuario, la contraseña y `yes` en Restrict to Entropy File. Lo demás quedó con su valor por defecto.

![Réplica del DR hacia el principal](../img/11-replica-inversa.png)

Con eso el principal quedó con los mismos 29 safes que el DR.

## Regresar el control

Detuve PVWA, CPM y PSM para que no cambiaran más contraseñas:

```powershell
# O2SECURITYP01
iisreset /stop
Stop-Service CyberArk*

# O2SECURITYPS01
Stop-Service "CyberArk Privileged Session Manager"
```

![Servicios del CPM detenidos](../img/11-componentes-detenidos.png)

Reinicié el servicio de Disaster Recovery en el principal para hacer una última copia y esperé a que la base de datos estuviera al día:

![Última copia terminada](../img/11-metadata-al-dia.png)

Después detuve el Vault del DR y comprobé desde el principal que su puerto ya no respondiera:

```powershell
# O2SECURITYDR01
Stop-Service "PrivateArk Server" -Force

# O2SECURITYV01
tnc 192.168.100.34 -Port 1858
```

![El puerto del DR ya no responde](../img/11-puerto-dr-cerrado.png)

El principal tomó el control igual que el DR en el paso 10, con `ActivateManualFailover=Yes`:

```powershell
Stop-Service "CyberArk Vault Disaster Recovery"
(Get-Content $padr) -replace '^EnableFailover=No', "EnableFailover=No`r`nActivateManualFailover=Yes" | Set-Content $padr
Start-Service "CyberArk Vault Disaster Recovery"
```

![El principal recupera el control](../img/11-regreso-principal-log.png)

El log marcó `PADR0025I Failover process ended successfully` a las 00:54:03 del 27 de diciembre.

Regresé el arranque del Vault a Automatic, su valor original, y deshabilité Disaster Recovery en este servidor:

```powershell
Set-Service "PrivateArk Server" -StartupType Automatic
Set-Service "CyberArk Vault Disaster Recovery" -StartupType Disabled
Get-Service *PrivateArk*, *Disaster* | select Name,Status,StartType
```

![Servicios finales del principal](../img/11-principal-servicios-finales.png)

Al final levanté los componentes. El servicio CyberArk Central Policy Manager Scanner no quedó arriba en el primer intento y lo inicié aparte:

```powershell
# O2SECURITYP01
Start-Service CyberArk*
iisreset /start
Start-Service "CyberArk Central Policy Manager Scanner"

# O2SECURITYPS01
Start-Service "CyberArk Privileged Session Manager"
```

![Servicios del CPM arriba](../img/11-scanner-arriba.png)

![System Health con el principal activo](../img/11-system-health-principal.png)

## El DR vuelve a ser réplica

Al retomar el DR encontré su Vault encendido al mismo tiempo que el principal. Lo detuve antes de continuar (hallazgo #10).

Como la contraseña del usuario DR había vuelto a cambiar, le puse otra en el Vault principal y rehíce `user.ini` en O2SECURITYDR01 con `CreateCredFile`, igual que antes.

Luego quité de `padr.ini` lo que dejó el failover:

```powershell
$padr = "C:\Program Files (x86)\PrivateArk\PADR\Conf\padr.ini"
Copy-Item $padr "$padr.antes-replica"
(Get-Content $padr) -replace '^FailoverMode=Yes','FailoverMode=No' -notmatch '^(ActivateManualFailover|NextBinaryLogNumberToStartAt|LastDataReplicationTimestamp)' | Set-Content $padr
Get-Content $padr
```

![padr.ini del DR en modo réplica](../img/11-padr-ini-replica.png)

Al borrar `NextBinaryLogNumberToStartAt` y `LastDataReplicationTimestamp`, el servicio hace una réplica completa desde el principal.

```powershell
Start-Service "CyberArk Vault Disaster Recovery"
Get-Content "C:\Program Files (x86)\PrivateArk\PADR\logs\padr.log" -Tail 20
Get-Service *PrivateArk*, *Disaster* | select Name,Status,StartType
```

![El DR replica otra vez desde el principal](../img/11-dr-replica-final.png)

El DR quedó replicando y con su Vault detenido, igual que al final del paso 8.

En System Health, el principal volvió a ser `192.168.100.31`, los tres componentes están conectados y el DR tiene al día la base de datos y los archivos:

![System Health al terminar el failback](../img/11-system-health-final.png)
