# Paso 4. Instalación del Digital Vault en el DR
# La instalación es con el asistente: C:\IDIRA\Server-Rls-v15.2.5.158\setup.exe (Run as administrator)
#   Modo: Standalone Vault Installation
#   Licencia: C:\IDIRA\License
#   Operator CD Path: C:\IDIRA\Keys\operator
#   Remote Control Agent: Skip
#   Hardening: "Do not harden the machine" marcado (solo laboratorio)

# Verificación en el DR (después del reinicio)
Get-Service "PrivateArk Server", "PrivateArk Database", "CyberArk Logic Container" | Select-Object Name, Status, StartType
Get-Content "C:\Program Files (x86)\PrivateArk\Server\Logs\italog.log" -Tail 20

# Verificación desde el DC
# Test-NetConnection 192.168.100.34 -Port 1858
