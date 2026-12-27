# Paso 2. Registro DNS, archivo hosts y prerrequisitos del DR Vault
# Ejecutar en PowerShell como administrador.

# --- En el DC ---
# Add-DnsServerResourceRecordA -ZoneName "o2security.com" -Name "O2SECURITYDR01" -IPv4Address 192.168.100.34 -CreatePtr
# Resolve-DnsName O2SECURITYDR01.o2security.com
# Resolve-DnsName 192.168.100.34

# --- En el DR Vault ---
Add-Content -Path C:\Windows\System32\drivers\etc\hosts -Value "`r`n192.168.100.30    O2SECURITYDC01.o2security.com    O2SECURITYDC01"
Add-Content -Path C:\Windows\System32\drivers\etc\hosts -Value "192.168.100.31    O2SECURITYV01.o2security.com    O2SECURITYV01"
Get-Content C:\Windows\System32\drivers\etc\hosts -Tail 3

New-Item -ItemType Directory -Path "C:\IDIRA\License" -Force
# Copiar los paquetes a C:\IDIRA y License.xml a C:\IDIRA\License
Get-ChildItem "C:\IDIRA" -Recurse | Unblock-File

cd C:\IDIRA
Start-Process .\VC_redist.x86.exe -ArgumentList "/install /quiet /norestart" -Wait -PassThru | Select-Object ExitCode
Start-Process .\VC_redist.x64.exe -ArgumentList "/install /quiet /norestart" -Wait -PassThru | Select-Object ExitCode

# Verificación
Get-ItemProperty HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\* | Where-Object DisplayName -like "*Visual C++*" | Select-Object DisplayName, DisplayVersion
(Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full").Release
