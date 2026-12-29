@echo off
set PATH=d:\winhelp\thctools\bin;d:\winhelp\thctools\binr
set TMP=c:\tmp
set INCLUDE=d:\winhelp\thctools\include
set LIB=d:\winhelp\thctools\lib
d:
cd \winhelp\help3.1\src\winapp
echo /* Non-debug version */ > fdebug.h
rc -r -d RESDIR=winres -Id:\winhelp\help3.1\inc -Id:\winhelp\help3.1\inc\wininc winhelp
if exist ..\..\nwinlib\winhelp.res del ..\..\nwinlib\winhelp.res
move winhelp.res ..\..\nwinlib\winhelp.res
