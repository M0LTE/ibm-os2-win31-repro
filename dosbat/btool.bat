@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\core\debug\toolhelp
echo === TOOLHELP === > d:\toolhelp.log
nmake > c:\out.txt
if errorlevel 1 echo TOOLHELP_FAIL >> d:\toolhelp.log
if not errorlevel 1 echo TOOLHELP_OK >> d:\toolhelp.log
type c:\out.txt >> d:\toolhelp.log
copy \win31\core\debug\toolhelp\toolhelp.lib \win31\core\libw >> d:\toolhelp.log
copy \win31\core\debug\toolhelp\toolhelp.h \win31\core\inc >> d:\toolhelp.log
copy \win31\core\debug\toolhelp\toolhelp.inc \win31\core\inc >> d:\toolhelp.log
echo === END === >> d:\toolhelp.log
