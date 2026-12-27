<h1><img src="img/titulo.svg" width="100%" alt="DR Vault de CyberArk PAM 15.2, laboratorio O2SECURITY.COM"></h1>

En este repositorio documento cómo agregué un DR Vault a mi laboratorio de CyberArk PAM Self-Hosted 15.2. El DR Vault es un segundo Digital Vault que mantiene una copia de los datos del principal. Si el principal se cae, el DR toma su lugar y las contraseñas guardadas siguen disponibles.

Parto de la instalación que ya tenía hecha en [o2security-cyberark-pam](https://github.com/joseomarojeda/o2security-cyberark-pam), que a su vez usa el dominio de [o2security-ad-dns](https://github.com/joseomarojeda/o2security-ad-dns). Cada paso lleva la explicación, los comandos que usé y capturas del resultado. Los problemas que salieron están en [HALLAZGOS.md](HALLAZGOS.md), con su causa y su solución.

El DR ya replica y lo probé completo: detuve el Vault principal, el DR tomó el control con PVWA, CPM y PSM conectados, y después regresé la operación al principal.

## Arquitectura

![Arquitectura PAM: operación normal, replicación y ruta de contingencia hacia el DR Vault](img/arquitectura.svg)

La flecha de replicación indica hacia dónde van los datos. La conexión la abre el DR: su servicio de Disaster Recovery entra al Vault principal con un usuario dedicado y se trae los cambios.

## Servidores

| Servidor | IP | Función | Dominio |
|---|---|---|---|
| `O2SECURITYDC01` | 192.168.100.30 | Controlador de dominio, DNS y hora | `o2security.com` |
| `O2SECURITYV01` | 192.168.100.31 | Vault principal | Fuera del dominio |
| `O2SECURITYP01` | 192.168.100.32 | PVWA y CPM | `o2security.com` |
| `O2SECURITYPS01` | 192.168.100.33 | PSM | `o2security.com` |
| `O2SECURITYDR01` | 192.168.100.34 | DR Vault (nuevo) | Fuera del dominio |

El sistema operativo es Windows Server 2025, en máquinas virtuales de VMware.

## Requisitos del DR Vault

- El mismo build que el Vault principal, `15.2.5.158`.
- Las mismas llaves de Operator que el principal. Con un juego nuevo no podría abrir los datos replicados.
- Una licencia válida para el DR. En el laboratorio usé la misma del Vault principal y funcionó en la replicación y en el failover.
- La hora sincronizada con la del resto de los servidores.
- Comunicación con el Vault principal por el puerto 1858.

## Pasos

| # | Paso | Estado |
|---|---|---|
| 1 | [Preparación del servidor: nombre, red y hora](docs/01-preparacion-servidor.md) | Terminado |
| 2 | [Registro DNS, archivo hosts y prerrequisitos](docs/02-prerrequisitos.md) | Terminado |
| 3 | [Llaves de Operator](docs/03-llaves-operator.md) | Terminado |
| 4 | [Instalación del Digital Vault en el DR](docs/04-instalacion-vault.md) | Terminado |
| 5 | [PrivateArk Client y revisión del Vault vacío](docs/05-privateark-client.md) | Terminado |
| 6 | [Usuario DR en el Vault principal](docs/06-usuario-dr.md) | Terminado |
| 7 | [Instalación del servicio de Disaster Recovery](docs/07-servicio-disaster-recovery.md) | Terminado |
| 8 | [Verificación de la replicación](docs/08-verificacion-replicacion.md) | Terminado |
| 9 | [PVWA, CPM y PSM con las dos direcciones del Vault](docs/09-componentes-dos-direcciones.md) | Terminado |
| 10 | [Prueba de failover](docs/10-prueba-failover.md) | Terminado |
| 11 | [Regreso al Vault principal (failback)](docs/11-failback.md) | Terminado |

## Estructura del repositorio

```
.
├── README.md
├── HALLAZGOS.md
├── docs/      un archivo por paso
├── scripts/   los comandos de cada paso
└── img/       capturas, nombradas por número de paso
```

## Lo que no está en el repositorio

No hay contraseñas, llaves del Vault, archivos de credenciales, licencia ni instaladores de CyberArk. El `.gitignore` los excluye por si alguno llega a caer en la carpeta. Las IPs son de mi red de laboratorio.
