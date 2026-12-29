@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\core\lz
echo === LZ === > d:\lz.log
nmake > c:\out.txt
if errorlevel 1 echo LZ_FAIL >> d:\lz.log
if not errorlevel 1 echo LZ_OK >> d:\lz.log
type c:\out.txt >> d:\lz.log
copy \win31\core\lz\lzexpand\*.lib \win31\core\libw >> d:\lz.log
echo === END === >> d:\lz.log
