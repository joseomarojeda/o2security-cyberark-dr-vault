# Paso 5. PrivateArk Client y revisión del Vault vacío

Antes de configurar la replicación comprobé que el Vault del DR funciona por su cuenta. Para entrar usé el PrivateArk Client, instalado en el mismo servidor.

## Instalación del cliente

Copié la carpeta del cliente a `C:\IDIRA`, le quité la marca de descarga y ejecuté su `setup.exe` como administrador, con las opciones por defecto:

```powershell
Get-ChildItem "C:\IDIRA" -Recurse | Unblock-File
```

Al abrirlo salió un aviso de proxy (hallazgo #4). Después di de alta el servidor con estos datos:

| Campo | Valor |
|---|---|
| Server Name | `O2SECURITYDR01` |
| Server Address | `192.168.100.34` |
| Default User Name | `Administrator` |

`Administrator` es el usuario interno del Vault, no el de Windows.

## Safes iniciales

Entré sin problema y solo están los tres safes que crea el instalador: Notification Engine, System y VaultInternal.

![Safes iniciales del DR](../img/05-safes-iniciales.png)

No creé safes ni usuarios aquí. Todo eso llega del Vault principal con la replicación.

## Carpeta de llaves después de instalar

```powershell
Get-ChildItem "C:\IDIRA\Keys\operator" | Select-Object Name, Length
icacls "C:\IDIRA\Keys\operator"
```

![Carpeta de llaves del DR](../img/05-carpeta-llaves.png)

A las tres llaves que copié se sumaron archivos que escribió el instalador: el certificado del Vault y su llave (`Server.pem` y `Server.pvk`), `Backup.key` y tres archivos `.pass` de usuarios internos. El Vault los usa para operar, así que la carpeta se queda donde está. Los permisos siguen siendo solo para SYSTEM y Administrators.
