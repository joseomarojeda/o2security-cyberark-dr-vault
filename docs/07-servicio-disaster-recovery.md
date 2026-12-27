# Paso 7. Instalación del servicio de Disaster Recovery

Este servicio, que CyberArk llama PADR, es el que convierte al segundo Vault en un DR. Entra al principal con el usuario DR, copia los safes y la base de datos, y arranca el Vault local cuando toca tomar el control.

## Antes de instalar

El Vault del DR tiene que estar detenido, pero su base de datos no. También revisé que el servidor llegara al principal:

```powershell
Stop-Service "PrivateArk Server" -Force
Get-Service "PrivateArk Server", "PrivateArk Database" | Select-Object Name, Status, StartType
Test-NetConnection 192.168.100.31 -Port 1858
```

## Instalación

Ejecuté como administrador el `setup.exe` de `C:\IDIRA\Disaster Recovery-Rls-v15.2.5.158` con estos datos:

| Campo | Valor |
|---|---|
| Carpeta de destino | `C:\Program Files (x86)\PrivateArk\PADR` |
| Usuario | `DR` |
| Dirección del Vault de producción | `192.168.100.31` |
| Puerto | `1858` |

La contraseña es la que definí en el paso 6. El instalador la guarda cifrada en `user.ini`, un archivo que no se publica.

## Configuración

La configuración está en `padr.ini`:

```powershell
Get-Content "C:\Program Files (x86)\PrivateArk\PADR\Conf\padr.ini"
```

![Contenido inicial de padr.ini](../img/07-padr-ini.png)

| Parámetro | Valor | Qué hace |
|---|---|---|
| `EnableReplicate` | Yes | Replica los datos del principal |
| `ReplicateInterval` | 3600 | Copia los archivos de los safes cada hora |
| `CheckInterval` | 60 | Revisa cada 60 segundos si el principal responde |
| `EnableFailover` | Yes | Toma el control solo si el principal deja de responder |
| `FailoverMode` | No | Indica que el DR está como réplica |

### Failover manual

Cambié `EnableFailover` a `No`. En el laboratorio apago las máquinas seguido, y con el valor original el DR tomaría el control cada vez que apagara el principal. En producción la decisión depende de cada empresa.

Detuve el servicio antes de editar, porque él también escribe en ese archivo:

```powershell
$padr = "C:\Program Files (x86)\PrivateArk\PADR\Conf\padr.ini"
Stop-Service "CyberArk Vault Disaster Recovery"
Copy-Item $padr "$padr.bak"
(Get-Content $padr) -replace '^EnableFailover=Yes', 'EnableFailover=No' | Set-Content $padr
Select-String $padr -Pattern "EnableFailover|EnableReplicate|FailoverMode"
Start-Service "CyberArk Vault Disaster Recovery"
```

![Cambio a failover manual](../img/07-failover-manual.png)

## Verificación

Después de reiniciar el DR:

```powershell
Get-Service *PrivateArk*, *Disaster* | Select-Object Name, Status, StartType
Get-Content "C:\Program Files (x86)\PrivateArk\PADR\Conf\padr.ini" | Select-String "EnableFailover|FailoverMode"
```

![Servicios y configuración después del reinicio](../img/07-servicios-reinicio.png)

`PrivateArk Server` debe estar detenido y en Manual. No es una falla: el Vault del DR solo arranca cuando toma el control.

En `padr.log`, el ciclo de replicación terminó sin errores. Los safes que no cambiaron desde el ciclo anterior se omiten:

```powershell
Get-ChildItem "C:\Program Files (x86)\PrivateArk\PADR" -Recurse -Filter padr.log | Get-Content -Tail 15
```

![Log de replicación](../img/07-padr-log.png)
