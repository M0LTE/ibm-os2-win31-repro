@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\apps\setup\common
xmsmake DEBUG=1
cd \win31\apps\setup\dos
xmsmake DEBUG=1
cd \win31\apps\setup\win
xmsmake DEBUG=1
if not exist \win31\apps\setup\debug mkdir \win31\apps\setup\debug
copy \win31\apps\setup\win\debug\winsetup.exe \win31\apps\setup\debug\setup.exe
