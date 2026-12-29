@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp\nul mkdir c:\tmp
d:
cd \win31\core\kernel
xmsmake r286
