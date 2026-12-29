@echo off
call d:\dos\dev\setenv.bat
set PATH=d:\win31\dev\tools;d:\dos\tools\bin
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \dos\dev\himem
xmsmake
cd \dos\dev\ramdrive
xmsmake
cd \dos\dev\emm386
xmsmake
