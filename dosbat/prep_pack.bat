@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
d:
cd \win31\apps\packager
cl -c -AM -Gsw -Od -Zpe -DTOOLHELPER packager.c
