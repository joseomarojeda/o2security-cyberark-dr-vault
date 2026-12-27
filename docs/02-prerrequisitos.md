# Paso 2. Registro DNS, archivo hosts y prerrequisitos

En este paso dejé el DR listo para recibir el instalador: que los demás servidores lo encuentren por nombre, que él encuentre al DC y al Vault principal, y que tenga las librerías que pide el setup.

## Registro en el DNS

El DR no está en el dominio, así que no se registra solo. En la zona aparecían los demás servidores, pero no él:

![Zona DNS antes del registro](../img/02-dns-antes.png)

Lo agregué en el DC, junto con su registro inverso (PTR). Por interfaz gráfica es en DNS Manager > Forward Lookup Zones > `o2security.com` > New Host (A or AAAA), marcando "Create associated pointer (PTR) record". Con PowerShell, también en el DC (hallazgo #2):

```powershell
Add-DnsServerResourceRecordA -ZoneName "o2security.com" -Name "O2SECURITYDR01" -IPv4Address 192.168.100.34 -CreatePtr
```

Para comprobarlo:

```powershell
Resolve-DnsName O2SECURITYDR01.o2security.com
Resolve-DnsName 192.168.100.34
```

![Resolución del DR](../img/02-resolucion-dr.png)

## Archivo hosts

En el DR agregué al DC y al Vault principal, para que los encuentre aunque falle el DNS:

```powershell
Add-Content -Path C:\Windows\System32\drivers\etc\hosts -Value "`r`n192.168.100.30    O2SECURITYDC01.o2security.com    O2SECURITYDC01"
Add-Content -Path C:\Windows\System32\drivers\etc\hosts -Value "192.168.100.31    O2SECURITYV01.o2security.com    O2SECURITYV01"
Get-Content C:\Windows\System32\drivers\etc\hosts -Tail 3
```

![Archivo hosts](../img/02-hosts.png)

## Instaladores

Copié a `C:\IDIRA` los paquetes descomprimidos. El Server y el Disaster Recovery son del build `15.2.5.158`, el mismo del Vault principal. La licencia va en `C:\IDIRA\License`.

```powershell
New-Item -ItemType Directory -Path "C:\IDIRA\License" -Force
Get-ChildItem "C:\IDIRA" -Recurse | Unblock-File
```

![Instaladores y licencia](../img/02-instaladores.png)

`Unblock-File` quita la marca de "descargado de internet", que en la instalación del PSM llegó a detener un script.

## Visual C++ y .NET Framework

```powershell
cd C:\IDIRA
Start-Process .\VC_redist.x86.exe -ArgumentList "/install /quiet /norestart" -Wait -PassThru | Select-Object ExitCode
Start-Process .\VC_redist.x64.exe -ArgumentList "/install /quiet /norestart" -Wait -PassThru | Select-Object ExitCode
```

Después revisé las versiones. En .NET Framework, el valor de `Release` debe ser 528040 o mayor:

```powershell
Get-ItemProperty HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\* | Where-Object DisplayName -like "*Visual C++*" | Select-Object DisplayName, DisplayVersion
(Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full").Release
```

![Visual C++ y .NET](../img/02-visual-cpp-dotnet.png)

Los Visual C++ x86 y x64 quedaron en la versión 14.50.35719. El valor 533509 corresponde a .NET Framework 4.8.1, que ya viene en Windows Server 2025.
