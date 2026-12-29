@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\core\libw
masm profc.asm,profc.obj;
masm -Mx libentry.asm,libentry.obj;
masm -Mx wlostart.asm,wlostart.obj;
copy ..\kernel\kernel.def kernel.def > nul
copy ..\gdi\gdi.def gdi.def > nul
copy ..\user\user.def user.def > nul
copy ..\..\drivers\sound\sound.def sound.def > nul
copy ..\..\drivers\keyboard\kbd.def kbd.def > nul
implib /noi libw.lib kernel.def gdi.def user.def sound.def kbd.def kbdupper.def useruppe.def
lib libw.lib+profc;
cd \win31\core\shell\library
implib shell.lib shell.def
lib shell.lib;
copy shell.lib \win31\core\libw > nul
copy \win31\core\libw\libentry.obj \win31\sdk\ole\client > nul
copy \win31\core\libw\libentry.obj \win31\sdk\ole\server > nul
