@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\sdk\ole
echo === OLE === > d:\ole.log
nmake > c:\out.txt
if errorlevel 1 echo OLE_FAIL >> d:\ole.log
if not errorlevel 1 echo OLE_OK >> d:\ole.log
type c:\out.txt >> d:\ole.log
copy \win31\sdk\ole\client\ole.h \win31\dev\inc >> d:\ole.log
copy \win31\sdk\ole\client\retail\olecli.lib \win31\core\libw >> d:\ole.log
copy \win31\sdk\ole\server\retail\olesvr.lib \win31\core\libw >> d:\ole.log
echo === END === >> d:\ole.log
