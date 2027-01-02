#incomplete



#Special thanks to Ruud Mens of LazyAdmin for providing "How to Sign RDP Files and Fix the Security Warning"
#Ruud's guide was used in the creation of this script. 
#Source: https://lazyadmin.nl/it/how-to-sign-rdp-files/
#Option 2: Active Directory / Enterprise CA

#I had to run this on my Windows 11 machine to use GPO Commands:
#Add-WindowsCapability -Online -Name Rsat.GroupPolicy.Management.Tools~~~~0.0.1.0
#Import-Module GroupPolicy
#Get-Command -Module GroupPolicy



$CAName = Read-Host "Please Input CA Name (YourDomain-CA):"
$CertName = Read-Host "Cert Name (Without .cer)"

#Checks and Installs ADCS-Cert-Authority
Get-WindowsFeature -Name ADCS-Cert-Authority
Install-WindowsFeature -Name ADCS-Cert-Authority -IncludeManagementTools


#Setting up AD CS makes permanent changes to your Active Directory.
Install-AdcsCertificationAuthority `
    -CAType EnterpriseRootCA `
    -CACommonName "$CAName" `
    -KeyLength 2048 `
    -HashAlgorithmName SHA256 `
    -ValidityPeriod Years `
    -ValidityPeriodUnits 10 `
    -Force

#Creates the code signing template within CA
Add-CATemplate -TemplateName "CodeSigning"

#Requests a new certificate, which the CA signs using its CA private key
#-CertStoreLocation "Cert:\CurrentUser\My" specifies where Windows stores the newly issued certificate.
Get-Certificate -Template "CodeSigning" -CertStoreLocation "Cert:\CurrentUser\My"

#Verifies cert was issued correctly
Get-ChildItem Cert:\CurrentUser\My | Where-Object { $_.EnhancedKeyUsageList -match "Code Signing" }

# Get the certificate
$cert = Get-ChildItem Cert:\CurrentUser\My | Where-Object { $_.EnhancedKeyUsageList -match "Code Signing" }

# Export the cert - copy it from temp to a place where the DC can access it
Export-Certificate -Cert $cert -FilePath "C:\CertsTemp\$CertName.cer"

#Creates the GPO that will propogate throughout the Domain
New-GPO -Name TrustedPublisher




#Some Useful Commands:
#Get-Command *Certificate







