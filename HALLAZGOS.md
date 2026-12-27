# Hallazgos y dificultades

Aquí anoto lo que no salió a la primera durante el montaje del DR Vault, qué lo causó y cómo lo resolví.

| # | Paso | Qué pasó | Causa | Solución |
|---|---|---|---|---|
| 1 | Paso 1 | Con la zona horaria de México ya aplicada, el reloj del DR marcaba la 1:16 a. m. del 27 de diciembre cuando eran las 5:16 p. m. del 26. | El reloj del sistema arrancó con 8 horas de adelanto, igual que en el DC y en el Vault principal. La zona horaria estaba bien. | Apunté el DR al DC con `w32tm` y forcé la sincronización. `w32tm /query /status` quedó con `Source: 192.168.100.30` y stratum 2, y la hora se corrigió. |
| 2 | Paso 2 | Al registrar el DR en el DNS, PowerShell respondió que `Add-DnsServerResourceRecordA` no se reconoce como comando. | Lo ejecuté en el DR. Ese comando viene con las herramientas de DNS, que en el laboratorio solo están en el DC. | Lo ejecuté en el DC, sin instalar nada en el DR. El nombre y la IP ya resuelven en los dos sentidos. |

## Capturas

Hallazgo #1. El reloj con 8 horas de adelanto:

![Hora desfasada en el DR](img/01-hora-desfasada.png)
