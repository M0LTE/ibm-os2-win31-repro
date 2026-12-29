@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp\nul mkdir c:\tmp
d:
cd \win31\regstub
cl -c -AS -G2sw -Oas -W3 -Zp -Zpe stub.c
link /ALIGN:16 /NOD /NOE /MAP stub.obj,regedit.exe,regedit.map,libw slibcew,regedit.def
