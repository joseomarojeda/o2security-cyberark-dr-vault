# Paso 9. PVWA, CPM y PSM con las dos direcciones del Vault

Hasta aquí los componentes solo conocían la IP del Vault principal. Si el DR toma el control, PVWA, CPM y PSM necesitan saber dónde encontrarlo. Eso se define en el archivo `Vault.ini` de cada uno.

## Red hacia el DR

Desde O2SECURITYP01 (PVWA y CPM) y O2SECURITYPS01 (PSM) probé la conexión con el DR:

```powershell
tnc 192.168.100.34 -Port 1858
```

![Prueba de red desde el servidor del PVWA](../img/09-red-pvwa.png)

El ping responde y el puerto 1858 no. Es lo esperado: mientras el DR es réplica, su Vault está detenido y nadie escucha en ese puerto.

## El cambio

En los tres archivos edité solo la línea de la dirección:

```ini
ADDRESS=192.168.100.31,192.168.100.34
```

El principal va primero. El DR queda como segunda opción.

| Componente | Servidor | Carpeta de `Vault.ini` |
|---|---|---|
| PVWA | O2SECURITYP01 | `C:\CyberArk\Password Vault Web Access\VaultInfo` |
| CPM | O2SECURITYP01 | `C:\Program Files (x86)\CyberArk\Password Manager\Vault` |
| PSM | O2SECURITYPS01 | `C:\Program Files (x86)\CyberArk\PSM\Vault` |

Antes de tocar cada archivo saqué un respaldo. PowerShell tiene que estar abierto como administrador (hallazgo #6). Dentro de la carpeta del componente:

```powershell
copy Vault.ini Vault.ini.bak
notepad Vault.ini
gc Vault.ini | select -First 5
```

### PVWA

Antes:

![Vault.ini del PVWA antes del cambio](../img/09-vault-ini-pvwa-antes.png)

Después:

![Vault.ini del PVWA con las dos direcciones](../img/09-vault-ini-pvwa.png)

El PVWA corre sobre IIS, así que tomó el cambio con:

```powershell
iisreset
```

![Reinicio de IIS](../img/09-iisreset.png)

### CPM

En el CPM la dirección está en la línea 3:

![Vault.ini del CPM con las dos direcciones](../img/09-vault-ini-cpm.png)

```powershell
Restart-Service CyberArk*
Get-Service CyberArk*
```

![Servicios del CPM](../img/09-servicios-cpm.png)

### PSM

Antes:

![Vault.ini del PSM antes del cambio](../img/09-vault-ini-psm-antes.png)

Después:

![Vault.ini del PSM con las dos direcciones](../img/09-vault-ini-psm.png)

Más abajo, el mismo archivo tiene una línea `Addresses` con la URL del PVWA. Esa se queda como está.

```powershell
Restart-Service "CyberArk Privileged Session Manager"
Get-Service "CyberArk Privileged Session Manager"
```

![Servicio del PSM](../img/09-servicio-psm.png)

## Revisión en el portal

Abrí System Health en el PVWA para revisar que todo siguiera en línea con el Vault principal:

![System Health con el DR y los componentes conectados](../img/09-system-health.png)

PVWA, CPM y PSM aparecen conectados. El portal también muestra el DR en `192.168.100.34`, con el usuario DR conectado al principal y la réplica de la base de datos y de los archivos al día. PTA sale como no instalado porque no es parte de este laboratorio.

Esto confirma que el cambio no afectó la operación normal. Que los componentes de verdad se pasen al DR se ve en el paso 10, con el principal apagado.
