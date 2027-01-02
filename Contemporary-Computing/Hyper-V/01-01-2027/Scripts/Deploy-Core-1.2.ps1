#The main purpose of this script is to provide automatic deployment of Windows servers within a Hyper-V environment.
#This script enables complete headless rollout of VMs 

#Dependencies:
#VHDX golden image that has been generalized
#XML template that is generated with Windows System Image Manager by selecting the install.wim of the ISO used to install the golden image

#Directory configuration
$VMDir       = "C:\Hyper-V\VMs"
$GoldImage   = "C:\Hyper-V\Golden-Images\WS2025-CORE-GOLDEN.vhdx"
$NodeScripts = "C:\Hyper-V\Scripts\Node-Scripts"

#File configuration
$UnattendTemplate = "C:\Hyper-V\Templates\WS2025-STD-CORE-unattend-template.xml"

#User defines hostname, password, vCPU's, and memory.
$ComputerName = Read-Host "Enter Server Hostname (Max 15 Characters)"
$AdminPass = Read-Host "Enter Server Password" -AsSecureString
[int]$CPU = Read-Host "Enter Number of Virtual Processors"
[int]$RAM = Read-Host "Enter Memory in GB"

#User defines vSwitch
Write-Host "Available Virtual Switches:" -ForegroundColor Cyan
Get-VMSwitch | Select-Object Name, SwitchType | Format-Table
$VSwitch = Read-Host "Enter Virtual Switch Name"

#Import XML template
[xml]$XMLTemp = Get-Content -Path $UnattendTemplate -Raw

#Modify computer name in XML template
$XMLTemp.unattend.settings[0].component.ComputerName = [string]$ComputerName

#Modify password in XML template
$XMLTemp.unattend.settings[1].component.UserAccounts.AdministratorPassword.Value = [System.Net.NetworkCredential]::new("", $AdminPass).Password
$XMLTemp.unattend.settings[1].component.UserAccounts.AdministratorPassword.PlainText = "true"

#New virtual machine variable
$NewVMDir = "$VMDir\$ComputerName"

#Create VM folder and save template
New-Item -Path $NewVMDir -ItemType Directory
$XMLTemp.Save("$VMDir\$ComputerName\unattend.xml")

#Copy Golden Image to VM directory, renaming it. 
Copy-Item -Path $GoldImage -Destination "$NewVMDir\$ComputerName.vhdx"

#Mount Virtual Harddisk
Mount-VHD -Path "$NewVMDir\$ComputerName.vhdx"

#Isolated The Drive Letter of the Mounted .vhdx
$DriveLetter = (Get-VHD -Path "$NewVMDir\$ComputerName.vhdx" |
    Get-Disk |
    Get-Partition |
    Where-Object DriveLetter).DriveLetter

#Copy the unattend.xml to drive 
Copy-Item -Path "$NewVMDir\unattend.xml" -Destination "${DriveLetter}:\Windows\Panther\unattend.xml"

#Create the script folder on the drive
New-Item -Path "${DriveLetter}:\Scripts" -ItemType Directory -Force
#Copy scripts to drive
Copy-Item -Path "$NodeScripts\*" -Destination "${DriveLetter}:\Scripts" -Recurse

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

# Start the VM
Start-VM -Name $ComputerName