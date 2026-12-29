@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\sdk\commdlg
echo === COMMDLG === > d:\comm.log
nmake > c:\comm.out
if errorlevel 1 echo COMMDLG_FAIL >> d:\comm.log
if not errorlevel 1 echo COMMDLG_OK >> d:\comm.log
type c:\comm.out >> d:\comm.log
copy commdlg.lib \win31\core\libw >> d:\comm.log
copy commdlg.h \win31\core\inc >> d:\comm.log
copy dlgs.h \win31\core\inc >> d:\comm.log
copy cderr.h \win31\core\inc >> d:\comm.log
dir commdlg.* >> d:\comm.log
