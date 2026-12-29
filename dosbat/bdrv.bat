@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\drivers\keyboard
xmsmake
cd \win31\drivers\mouse
xmsmake
