@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\apps\setup\winver
xmsmake
cd \win31\apps\setup\spart
xmsmake
