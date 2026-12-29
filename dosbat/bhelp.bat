@echo off
set PATH=d:\winhelp\help3.1\oldnm;d:\winhelp\thctools\bin;d:\winhelp\thctools\binr;d:\win31\dev\tools
set TMP=c:\tmp
if not exist c:\tmp\nul mkdir c:\tmp
set INIT=d:\winhelp
set THCTOOLS=d:\winhelp\thctools
set HELPDIR=d:\winhelp\help3.1
d:
cd \winhelp\help3.1
xmsmake winhelp
