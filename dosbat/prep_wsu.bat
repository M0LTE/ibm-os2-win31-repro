@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
d:
cd \win31\apps\setup\win
if not exist retail\nul mkdir retail
cl -c -W3 -AM -Gsw -G2 -Zdp -Os -DWINSETUP -DWIN32S -I..\common -NT _APPS -Foretail\wsuapps.obj wsuapps.c
