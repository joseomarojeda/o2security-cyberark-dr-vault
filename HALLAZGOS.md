# Hallazgos y dificultades

Aquí anoto lo que no salió a la primera durante el montaje del DR Vault, qué lo causó y cómo lo resolví.

| # | Paso | Qué pasó | Causa | Solución |
|---|---|---|---|---|
| 1 | Paso 1 | Con la zona horaria de México ya aplicada, el reloj del DR marcaba la 1:16 a. m. del 27 de diciembre cuando eran las 5:16 p. m. del 26. | El reloj del sistema arrancó con 8 horas de adelanto, igual que en el DC y en el Vault principal. La zona horaria estaba bien. | Apunté el DR al DC con `w32tm` y forcé la sincronización. `w32tm /query /status` quedó con `Source: 192.168.100.30` y stratum 2, y la hora se corrigió. |
| 2 | Paso 2 | Al registrar el DR en el DNS, PowerShell respondió que `Add-DnsServerResourceRecordA` no se reconoce como comando. | Lo ejecuté en el DR. Ese comando viene con las herramientas de DNS, que en el laboratorio solo están en el DC. | Lo ejecuté en el DC, sin instalar nada en el DR. El nombre y la IP ya resuelven en los dos sentidos. |
| 3 | Paso 3 | Al comparar las llaves de los dos servidores, `Server.key` y `RecPub.key` coincidían, pero `RndBase.dat` no. | La copia que había en el DR no era igual al archivo que el Vault principal tiene en operación. | Volví a copiar los archivos al DR y repetí `Get-FileHash`. Los tres coincidieron antes de instalar el Vault. |

## Capturas

Hallazgo #1. El reloj con 8 horas de adelanto:

![Hora desfasada en el DR](img/01-hora-desfasada.png)
