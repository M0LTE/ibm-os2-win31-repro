@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\sdk\ddeml
echo === DDEML === > d:\ddeml.log
nmake > c:\out.txt
if errorlevel 1 echo DDEML_FAIL >> d:\ddeml.log
if not errorlevel 1 echo DDEML_OK >> d:\ddeml.log
type c:\out.txt >> d:\ddeml.log
copy \win31\sdk\ddeml\ddeml.lib \win31\core\libw >> d:\ddeml.log
if exist \win31\sdk\ddeml\ddeml.h copy \win31\sdk\ddeml\ddeml.h \win31\dev\inc >> d:\ddeml.log
echo === END === >> d:\ddeml.log
