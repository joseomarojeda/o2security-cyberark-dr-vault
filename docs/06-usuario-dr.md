# Paso 6. Usuario DR en el Vault principal

El servicio de Disaster Recovery entra al Vault principal con un usuario propio para traerse los datos. CyberArk ya lo trae creado: se llama `DR`, está en la ubicación `\System` y pertenece al grupo DR Users. Solo hay que habilitarlo y ponerle contraseña.

Este fue el primer cambio en el Vault principal. Todo se hace ahí, en `O2SECURITYV01`, desde el PrivateArk Client y con el usuario `Administrator`.

## Configuración

En Tools > Administrative Tools > Users and Groups seleccioné el usuario DR. Sus permisos son Backup All Safes y Restore All Safes:

![Usuario DR en Users and Groups](../img/06-usuario-dr.png)

Con Update abrí sus propiedades. En General dejé sin marcar Disable User:

![Usuario DR habilitado](../img/06-usuario-habilitado.png)

En Authentication definí la contraseña, dejé sin marcar User Must Change Password at Next Logon y marqué Password Never Expires. El servicio no puede atender una ventana de cambio de contraseña, así que con esas opciones se evita que se quede sin acceso. De esa pantalla no publico captura.

En Member Of confirmé que ya estaba en DR Users:

![Grupo DR Users](../img/06-grupo-dr-users.png)

No entré al Vault con este usuario para probarlo. Su credencial la maneja el servicio, que se instala en el siguiente paso.

En este paso no hubo comandos, todo se hizo desde la interfaz gráfica.
