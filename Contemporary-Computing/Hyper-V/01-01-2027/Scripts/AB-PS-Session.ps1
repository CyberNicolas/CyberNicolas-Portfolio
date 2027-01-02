Write-Host "Start a new PowerShell session"

$HostName = Read-Host "Enter server hostname:"
$Cred = Get-Credential -Message "Enter Server Password"

Enter-PSSession -VMName $HostName -Credential $Cred