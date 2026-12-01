# Deploy-ServerCoreVM-V1.0
# 11-18-2026



# Directory Configuration

$VMDir       = "C:\Hyper-V\VMs"
$GoldImage   = "C:\Hyper-V\Golden-Images\WS2025-CORE-GOLDEN.vhdx"

#File Configuration

$UnattendTemplate = "C:\Hyper-V\Templates\WS2025-STD-CORE-unattend-template.xml"

#User Input

$ComputerName = Read-Host "Enter Server Hostname"
$AdminPass = Read-Host "Enter Server Password" -AsSecureString

$NewVMDir    = "$VMDir\$ComputerName"

[int]$CPU = Read-Host "Enter Number of Virtual Processors"
[int]$RAM = Read-Host "Enter Memory in GB"

#User Input - Switches
Write-Host "Available Virtual Switches:" -ForegroundColor Cyan
Get-VMSwitch | Select-Object Name, SwitchType | Format-Table
$VSwitch = Read-Host "Enter Virtual Switch Name"

#Import XML Template

[xml]$XMLTemp = Get-Content -Path $UnattendTemplate -Raw

#Modify Computer Name in XML Template

$XMLTemp.unattend.settings[0].component.ComputerName = [string]$ComputerName

#Modify Password in XML Template

$XMLTemp.unattend.settings[1].component.UserAccounts.AdministratorPassword.Value = [System.Net.NetworkCredential]::new("", $AdminPass).Password
$XMLTemp.unattend.settings[1].component.UserAccounts.AdministratorPassword.PlainText = "true"

#Create VM Folder and Save Template

New-Item -Path $NewVMDir -ItemType Directory
$XMLTemp.Save("$VMDir\$ComputerName\unattend.xml")

#Copy Golden Image to VM directory, renaming it. 

Copy-Item -Path $GoldImage -Destination "$NewVMDir\$ComputerName.vhdx"

#Mount Virtual Harddisk

Mount-VHD -Path "$NewVMDir\$ComputerName.vhdx"


#Isolated The Drive Latter of the Mounted .vhdx

$DriveLetter = (Get-VHD -Path "$NewVMDir\$ComputerName.vhdx" |
    Get-Disk |
    Get-Partition |
    Where-Object DriveLetter).DriveLetter

#Copy The unattend.xml script to drive 

Copy-Item -Path "$NewVMDir\unattend.xml" -Destination "${DriveLetter}:\Windows\Panther\unattend.xml"

#Dismount the drive

Dismount-VHD -Path "$NewVMDir\$ComputerName.vhdx"

# Create Virtual Machine

New-VM -Name $ComputerName `
    -Generation 2 `
    -MemoryStartupBytes ($RAM * 1GB) `
    -VHDPath "$NewVMDir\$ComputerName.vhdx" `
    -Path $VMDir `
    -SwitchName $VSwitch

# Configure Virtual Processors

Set-VMProcessor -VMName $ComputerName -Count $CPU

# Configure Virtual Network Adapter

Connect-VMNetworkAdapter -VMName $ComputerName -SwitchName $VSwitch