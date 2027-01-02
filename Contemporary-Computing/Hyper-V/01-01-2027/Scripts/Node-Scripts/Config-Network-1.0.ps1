# Display current networking configuration
Get-NetIPConfiguration

#Remove-NetIPAddress -InterfaceAlias Ethernet -AddressFamily IPv4 -Confirm:$false
#Set-DnsClientServerAddress -InterfaceAlias Ethernet -ResetServerAddresses


# User defines networking configuration
$Interface = "Ethernet"
$IP = Read-Host "Input Static IPv4 Address"
$Prefix = Read-Host "Input Prefix Number"
$DGateway = Read-Host "Input Defualt Gateway"
$DNS = Read-Host "Input DNS Server"

# Configure static IP
New-NetIPAddress `
    -InterfaceAlias $Interface `
    -IPAddress $IP `
    -PrefixLength $Prefix `
    -DefaultGateway $DGateway `


# Configure DNS
Set-DnsClientServerAddress `
    -InterfaceAlias $Interface `
    -ServerAddresses $DNS `

Get-NetIPConfiguration


