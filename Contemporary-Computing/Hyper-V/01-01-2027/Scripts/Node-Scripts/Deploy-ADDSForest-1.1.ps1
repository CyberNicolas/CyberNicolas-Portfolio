
#Install the AD features
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

#Import module (load the locally installed library)
Import-Module ADDSDeployment

# Man page
# Get-Command -Module ADDSDeployment

do {

    # Domain configuration
    $DName = Read-Host "Input a Fully Qualified Domain Name (Example: HL-DC2.lab)"
    $NBIOSName = Read-Host "Input Net BIOS Name that is different from FQDM (Example: HLDC2)"

    # DSRM Password
    $DSRMPassword = Read-Host "Enter DSRM Password (Keep this secure!)" -AsSecureString

    Write-Host "`n========== Deployment Configuration =========="
    Write-Host "Domain Name: $DName"
    Write-Host "NetBIOS Name: $NBIOSName"
    Write-Host "DSRM Password: Set"

    # Confirm
    $Confirm = Read-Host "`nIs the Deployment Configuration Correct (Y/N)" 

} until ($Confirm -match '^[Yy]$')

#Installs a new forest
Install-ADDSForest `
-CreateDnsDelegation:$false `
-DatabasePath "C:\WINDOWS\NTDS" `
-DomainMode "Default" `
-DomainName "$DName" `
-DomainNetbiosName "$NBIOSName" `
-ForestMode "Default" `
-InstallDns:$true `
-LogPath "C:\WINDOWS\NTDS" `
-SafeModeAdministratorPassword $DSRMPassword `
-NoRebootOnCompletion:$false `
-SysvolPath "C:\WINDOWS\SYSVOL" `
-Force:$true

# Create a new domain in an existing forest
# Install-ADDSDomain

# Add another DC to existing -Domain
# Install-ADDSDomainController


