# Paso 4. Instalación del Digital Vault en el DR

El servicio de Disaster Recovery trabaja sobre un Vault ya instalado, así que primero va el Digital Vault completo. Usé el mismo paquete que en el principal, el build `15.2.5.158`.

Antes de empezar saqué un snapshot de la VM llamado "Antes del Vault".

## Instalación

Abrí `C:\IDIRA\Server-Rls-v15.2.5.158` y ejecuté `setup.exe` con clic derecho > Run as administrator. Las opciones son las mismas que en el [Vault principal](https://github.com/joseomarojeda/o2security-cyberark-pam/blob/main/docs/04-instalacion-vault.md), donde están las capturas de cada pantalla:

| Pantalla | Valor |
|---|---|
| Modo de instalación | Standalone Vault Installation |
| Ruta de instalación | `C:\Program Files (x86)\PrivateArk` |
| Ruta de los safes | `C:\PrivateArk\Safes` |
| Licencia | `C:\IDIRA\License` |
| Operator CD Path | `C:\IDIRA\Keys\operator` |
| Remote Control Agent | Omitido |
| Hardening | "Do not harden the machine" marcado |

En producción el hardening es obligatorio. Aquí no lo apliqué para poder entrar al servidor por escritorio remoto, igual que en el principal.

El asistente terminó sin errores y reinicié el servidor.

## Verificación

```powershell
Get-Service "PrivateArk Server", "PrivateArk Database", "CyberArk Logic Container" | Select-Object Name, Status, StartType
Get-Content "C:\Program Files (x86)\PrivateArk\Server\Logs\italog.log" -Tail 20
```

Los tres servicios están en Running y con arranque automático:

![Servicios del DR Vault](../img/04-servicios.png)

El log termina con `ITADB313I Server 15.2.5 (15.2.5.158) is up`:

![Log del DR Vault](../img/04-italog.png)

Salen dos advertencias que ya conocía del principal: `ITATP044W`, porque el certificado es autofirmado, e `ITATS319W`, porque el firewall de Windows tiene reglas que no son de CyberArk.

Desde el DC probé que el puerto del Vault responde:

```powershell
Test-NetConnection 192.168.100.34 -Port 1858
```

![Prueba del puerto 1858 desde el DC](../img/04-puerto-1858.png)

En este punto el DR es un Vault vacío e independiente. Todavía no replica nada.
