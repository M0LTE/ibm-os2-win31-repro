@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\sdk\ver
echo === VER === > d:\ver.log
nmake ALL > c:\ver.out
if errorlevel 1 echo VER_FAIL >> d:\ver.log
if not errorlevel 1 echo VER_OK >> d:\ver.log
type c:\ver.out >> d:\ver.log
copy ver*.lib \win31\core\libw >> d:\ver.log
echo === END === >> d:\ver.log
