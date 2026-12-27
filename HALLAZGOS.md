# Hallazgos y dificultades

Aquí anoto lo que no salió a la primera durante el montaje del DR Vault, qué lo causó y cómo lo resolví.

| # | Paso | Qué pasó | Causa | Solución |
|---|---|---|---|---|
| 1 | Paso 1 | Con la zona horaria de México ya aplicada, el reloj del DR marcaba la 1:16 a. m. del 27 de diciembre cuando eran las 5:16 p. m. del 26. | El reloj del sistema arrancó con 8 horas de adelanto, igual que en el DC y en el Vault principal. La zona horaria estaba bien. | Apunté el DR al DC con `w32tm` y forcé la sincronización. `w32tm /query /status` quedó con `Source: 192.168.100.30` y stratum 2, y la hora se corrigió. |
| 2 | Paso 2 | Al registrar el DR en el DNS, PowerShell respondió que `Add-DnsServerResourceRecordA` no se reconoce como comando. | Lo ejecuté en el DR. Ese comando viene con las herramientas de DNS, que en el laboratorio solo están en el DC. | Lo ejecuté en el DC, sin instalar nada en el DR. El nombre y la IP ya resuelven en los dos sentidos. |
| 3 | Paso 3 | Al comparar las llaves de los dos servidores, `Server.key` y `RecPub.key` coincidían, pero `RndBase.dat` no. | La copia que había en el DR no era igual al archivo que el Vault principal tiene en operación. | Volví a copiar los archivos al DR y repetí `Get-FileHash`. Los tres coincidieron antes de instalar el Vault. |
| 4 | Paso 5 | Al abrir el PrivateArk Client salió un aviso de que el navegador podría estar usando un proxy configurado de forma dinámica. | Windows trae activada la detección automática de proxy y el cliente la interpreta como un proxy. En el laboratorio no hay ninguno. Ya me había pasado en el Vault principal. | Di OK y apagué "Automatically detect settings" en Settings > Network & internet > Proxy. El cliente se conecta directo al Vault. |
| 5 | Paso 8 | Con la replicación funcionando, el PrivateArk Client no pudo entrar al Vault del DR y respondió `ITACM012S Timeout has expired`. | Mientras el DR es réplica, el servicio `PrivateArk Server` está detenido y nadie atiende el puerto 1858. No tiene que ver con la contraseña. | No hay nada que corregir. Al DR solo se entra cuando toma el control. Para saber si está sano se revisan los servicios y `padr.log`. |
| 6 | Paso 9 | Al guardar el `Vault.ini` del PVWA, el Bloc de notas abría la ventana Save As en lugar de guardar. | Lo había abierto sin permisos de administrador y esa carpeta no permite escribir a un usuario normal. | Abrí PowerShell con Run as administrator y desde ahí lancé `notepad Vault.ini`. Guardó sobre el mismo archivo. |
| 7 | Paso 10 | Después del failover, el PSM aparecía desconectado en System Health. | El Vault principal se detuvo y el servicio del PSM no volvió a conectarse por su cuenta. No revisé su log para saber el motivo exacto. | Levanté el servicio `CyberArk Privileged Session Manager` en O2SECURITYPS01 y se conectó al DR. En un failover real hay que revisar el PSM. |
| 8 | Paso 11 | PVWA, CPM y PSM cambiaron sus credenciales mientras trabajaban con el DR. | Los componentes renuevan solos la contraseña con la que entran al Vault. Esos cambios quedaron en el DR y el principal tenía las anteriores. | No descarté los datos del DR. Los copié al principal antes de regresarle el control, y los componentes se conectaron sin rehacer credenciales. |
| 9 | Paso 11 | La copia del DR al principal falló con `ITATS004E Authentication failure for User DR`. | El servicio de Disaster Recovery cambia solo la contraseña del usuario DR. En el DR, `user.ini` cambió a las 21:26, después de instalarlo, así que la contraseña que yo había puesto ya no servía. Los reintentos además suspendieron al usuario. | Le puse una contraseña nueva en el Vault activo, lo reactivé en Trusted Net Areas y rehíce `user.ini` con `CreateCredFile`. Al regresar el DR a réplica hubo que repetirlo. |
| 10 | Paso 11 | Al retomar el DR, su Vault estaba encendido al mismo tiempo que el principal. | El visor de eventos muestra que `PrivateArk Server` inició a las 16:39:46 sin que el servidor se reiniciara. Coincide con el momento en que estaba levantando los componentes. Lo más probable es que se haya iniciado ahí el servicio de Disaster Recovery, que con `padr.ini` todavía en modo failover arranca el Vault. | Detuve `PrivateArk Server` en el DR antes de seguir y comprobé en System Health que los componentes usaban el principal. Conviene regresar el DR a réplica enseguida del failback, sin dejarlo para después. |

## Capturas

Hallazgo #1. El reloj con 8 horas de adelanto:

![Hora desfasada en el DR](img/01-hora-desfasada.png)

Hallazgo #4. El aviso de proxy del PrivateArk Client:

![Aviso de proxy](img/05-aviso-proxy.png)

Hallazgo #5. El cliente no puede entrar al DR mientras es réplica:

![Tiempo de espera agotado en el PrivateArk Client](img/08-cliente-dr-timeout.png)

Hallazgo #9. El Vault rechaza al usuario DR:

![Error de autenticación del usuario DR](img/11-error-usuario-dr.png)

Hallazgo #10. El Vault del DR encendido:

![PrivateArk Server en Running en el DR](img/11-dos-vaults.png)

![Eventos del servicio en el DR](img/11-eventos-dr.png)
