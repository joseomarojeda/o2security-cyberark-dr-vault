# Paso 5. PrivateArk Client y revisión del Vault vacío
# Ejecutar en PowerShell como administrador, en el DR Vault.

Get-ChildItem "C:\IDIRA" -Recurse | Unblock-File

# Instalar con el setup.exe del PrivateArk Client (opciones por defecto) y dar de alta el servidor:
#   Server Name: O2SECURITYDR01
#   Server Address: 192.168.100.34
#   Default User Name: Administrator

# Revisión de la carpeta de llaves
Get-ChildItem "C:\IDIRA\Keys\operator" | Select-Object Name, Length
icacls "C:\IDIRA\Keys\operator"
