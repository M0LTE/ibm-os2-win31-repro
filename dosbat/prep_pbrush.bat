@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
d:
cd \win31\apps\pbrush
cl -c -W3 -AM -G2sw -Zp -Oas -DPENWIN -DBLOCKONMSG -NT _MENU menucmd.c
