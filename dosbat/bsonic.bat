@echo off
call d:\sonic\build\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
call d:\sonic\build\doitall.bat retail
