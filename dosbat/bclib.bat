@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\core\libw\clib
echo === CLIB === > d:\clib.log
nmake library > c:\clib.out
if errorlevel 1 echo CLIB_FAIL >> d:\clib.log
if not errorlevel 1 echo CLIB_OK >> d:\clib.log
type c:\clib.out >> d:\clib.log
echo === COPY === >> d:\clib.log
copy *.lib \win31\core\libw >> d:\clib.log
echo === END === >> d:\clib.log
