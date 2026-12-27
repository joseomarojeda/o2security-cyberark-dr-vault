# Paso 3. Llaves de Operator en el DR Vault
# Ejecutar en PowerShell como administrador, en el DR Vault.

New-Item -ItemType Directory -Path "C:\IDIRA\Keys\operator" -Force
icacls "C:\IDIRA\Keys" /inheritance:r /grant:r "SYSTEM:(OI)(CI)F" "Administrators:(OI)(CI)F"

# Copiar Server.key, RecPub.key y RndBase.dat desde C:\IDIRA\Keys\operator del Vault principal

# Comparar en los dos servidores (los tres valores deben coincidir)
Get-FileHash "C:\IDIRA\Keys\operator\Server.key", "C:\IDIRA\Keys\operator\RecPub.key", "C:\IDIRA\Keys\operator\RndBase.dat" | Format-List Hash, Path

# Verificación
Get-ChildItem "C:\IDIRA\Keys" -Recurse | Select-Object FullName, Length
icacls "C:\IDIRA\Keys\operator"
