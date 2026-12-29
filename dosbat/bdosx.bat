@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\core\dosx
xmsmake
xmsmake SRC=.. DEST=retail OPTIONS=
