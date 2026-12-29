@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
d:
cd \win31\apps\write
cl -c /AM /G2sw /Os /Zpe /PLM /DWIN31 obj3.c
