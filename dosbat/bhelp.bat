@echo off
set PATH=d:\winhelp\thctools\bin;d:\winhelp\thctools\binr
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
set INIT=d:\winhelp
set THCTOOLS=d:\winhelp\thctools
set HELPDIR=d:\winhelp\help3.1
d:
cd \winhelp\help3.1
d:\win31\dev\tools\nmake.exe winhelp
