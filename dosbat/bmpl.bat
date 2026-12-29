@echo off
call d:\sonic\build\setenv.bat
set TMP=c:\tmp
d:
cd \sonic\mplayer
xmake DEBUG=NO
