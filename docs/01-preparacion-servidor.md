# Paso 1. Preparación del servidor del DR Vault

El DR Vault va en un servidor dedicado y fuera del dominio, igual que el principal. En este paso dejé listo el sistema operativo: red, nombre, zona horaria y hora sincronizada con el DC.

## Configuración aplicada

| Parámetro | Valor |
|---|---|
| Sistema operativo | Windows Server 2025 con Desktop Experience |
| Nombre del equipo | `O2SECURITYDR01` |
| IP | `192.168.100.34/24` |
| Puerta de enlace | `192.168.100.1` |
| DNS | `192.168.100.30` (el DC) |
| Zona horaria | Central Standard Time (Mexico) |
| Fuente de hora | `192.168.100.30` |
| Dominio | Ninguno. Se queda en grupo de trabajo |

## Comandos utilizados

Todo va en PowerShell como administrador, en el DR Vault.

IP fija y DNS apuntando al DC. Por interfaz gráfica es en Server Manager > Local Server > Ethernet0 > Properties > IPv4.

```powershell
New-NetIPAddress -InterfaceAlias "Ethernet0" -IPAddress 192.168.100.34 -PrefixLength 24 -DefaultGateway 192.168.100.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet0" -ServerAddresses 192.168.100.30
```

Zona horaria y ping de entrada:

```powershell
Set-TimeZone -Id "Central Standard Time (Mexico)"
Enable-NetFirewallRule -Name FPS-ICMP4-ERQ-In
```

Nombre del equipo, que también se cambia desde Server Manager > Local Server > Computer name:

```powershell
Rename-Computer -NewName "O2SECURITYDR01" -Restart
```

El reloj arrancó con 8 horas de adelanto (hallazgo #1). Lo corregí apuntando el servidor al DC. El primer comando deja el servicio de hora en arranque automático, porque en un equipo fuera del dominio no siempre se inicia solo:

```powershell
Set-Service w32time -StartupType Automatic
w32tm /config /manualpeerlist:"192.168.100.30" /syncfromflags:manual /update
Restart-Service w32time
w32tm /resync /force
```

## Verificación

```powershell
hostname
Get-NetIPConfiguration
```

![Nombre y red](../img/01-red.png)

```powershell
Get-Date
Get-TimeZone
w32tm /query /status
```

La hora viene del DC (`Source: 192.168.100.30`, stratum 2):

![Sincronización de hora](../img/01-sincronizacion-hora.png)

```powershell
Resolve-DnsName o2security.com -Type A
Test-NetConnection 192.168.100.31 -Port 1858
```

El DR resuelve el dominio y llega al puerto 1858 del Vault principal, que es por donde va a replicar:

![Resolución y puerto 1858](../img/01-dns-y-puerto.png)

Desde el DC, el servidor responde al ping:

```powershell
ping 192.168.100.34
```

![Ping desde el DC](../img/01-ping-desde-dc.png)

Para revisar que no haya un reinicio pendiente, el primer comando debe regresar `False` y el segundo no debe mostrar nada:

```powershell
Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending"
(Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager").PendingFileRenameOperations
```

![Archivos pendientes de renombrar: ninguno](../img/01-archivos-pendientes.png)
