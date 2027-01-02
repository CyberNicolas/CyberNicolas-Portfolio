#Right-Click > "Run with PowerShell"
#Starts PS as admin
#Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -NoExit" -Wait

Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -NoExit -Command `"cd C:\Hyper-V\Scripts; ls`""