# Paso 3. Llaves de Operator

El DR usa las mismas llaves que el Vault principal, porque con otras no podría abrir los datos replicados. Por eso aquí no corrí `PAKeyGen`: copié el juego de Operator que ya existía.

| Archivo | Para qué |
|---|---|
| `Server.key` | Llave simétrica del servidor |
| `RecPub.key` | Llave pública de recuperación |
| `RndBase.dat` | Base de números aleatorios |

En la carpeta `operator` del principal hay más archivos (el certificado, la llave de respaldo y las credenciales de usuarios internos). Son propios de ese servidor y no se copian. La llave privada de recuperación, `RecPrv.key`, tampoco se lleva al DR: sigue guardada fuera de los servidores.

## Comandos utilizados

En el DR, primero creé la carpeta y la dejé solo para SYSTEM y Administrators, antes de que hubiera algo dentro:

```powershell
New-Item -ItemType Directory -Path "C:\IDIRA\Keys\operator" -Force
icacls "C:\IDIRA\Keys" /inheritance:r /grant:r "SYSTEM:(OI)(CI)F" "Administrators:(OI)(CI)F"
```

Después copié los tres archivos y comparé sus hash en los dos servidores:

```powershell
Get-FileHash "C:\IDIRA\Keys\operator\Server.key", "C:\IDIRA\Keys\operator\RecPub.key", "C:\IDIRA\Keys\operator\RndBase.dat" | Format-List Hash, Path
```

En la primera comparación `RndBase.dat` no coincidió (hallazgo #3). Volví a copiar los archivos y los tres quedaron idénticos. Los valores no los publico.

## Verificación

```powershell
Get-ChildItem "C:\IDIRA\Keys" -Recurse | Select-Object FullName, Length
icacls "C:\IDIRA\Keys\operator"
```

![Llaves y permisos en el DR](../img/03-llaves-y-permisos.png)

Solo están las tres llaves, y la carpeta es accesible para SYSTEM y Administrators.
