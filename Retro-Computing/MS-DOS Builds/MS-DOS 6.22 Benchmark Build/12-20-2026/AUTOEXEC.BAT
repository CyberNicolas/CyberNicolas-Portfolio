@ECHO OFF

REM =========================================================================
REM MS-DOS 6.22 - Hardware Benchmarking and System Diagnostics
REM 
REM Configured for virtual and physical hardware deployment.
REM Optional drivers are disabled by default for consistant benchmarking.
REM =========================================================================


REM Suppresses the display of commands during execution 
@ECHO OFF

REM Loads disk caching with write caching disabled
REM Disable SMARTDrive for consistent storage benchmarking  
REM C:\DOS\SMARTDRV.EXE /X

REM Displays the current drive and directory in the prompt
PROMPT $p$g

REM Defines the executable search path
PATH C:\DOS

REM Defines the temporary file directory
SET TEMP=C:\DOS

REM --------------------------------------------------------------------------

REM Mouse
REM Loads the CuteMouse mouse driver
REM C:\DRIVERS\CTMOUSE.EXE

REM --------------------------------------------------------------------------

REM Networking

REM Loads the NE2000 packet driver
REM 0x60  = Software interrupt used by mTCP
REM 5     = NIC hardware IRQ
REM 0x300 = NIC I/O base address
REM C:\DRIVERS\NICS\NE2000.COM 0x60 5 0x300

REM Appends the mTCP directory to the executable search path
REM SET PATH=%PATH%;C:\MTCP

REM Defines the Location of the mTCP configuration file
REM SET MTCPCFG=C:\MTCP\MTCP.CFG

REM --------------------------------------------------------------------------

REM Enables CD-ROM filesystem access and assigns a drive letter
REM MSCDEX /D:MSCD001

REM --------------------------------------------------------------------------
