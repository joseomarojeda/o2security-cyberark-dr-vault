# Paso 9. PVWA, CPM y PSM con las dos direcciones del Vault
# Ejecutar por bloques, en PowerShell como administrador.
# En cada Vault.ini se cambia solo la línea de la dirección:
#   ADDRESS=192.168.100.31,192.168.100.34

# --- O2SECURITYP01: red hacia el DR ---
tnc 192.168.100.34 -Port 1858

# --- O2SECURITYP01: PVWA ---
cd "C:\CyberArk\Password Vault Web Access\VaultInfo"
copy Vault.ini Vault.ini.bak
notepad Vault.ini
gc Vault.ini | select -First 3
iisreset

# --- O2SECURITYP01: CPM ---
cd "C:\Program Files (x86)\CyberArk\Password Manager\Vault"
copy Vault.ini Vault.ini.bak
notepad Vault.ini
gc Vault.ini | select -First 5
Restart-Service CyberArk*
Get-Service CyberArk*

# --- O2SECURITYPS01: PSM ---
tnc 192.168.100.34 -Port 1858
cd "C:\Program Files (x86)\CyberArk\PSM\Vault"
copy Vault.ini Vault.ini.bak
notepad Vault.ini
gc Vault.ini | select -First 3
Restart-Service "CyberArk Privileged Session Manager"
Get-Service "CyberArk Privileged Session Manager"
