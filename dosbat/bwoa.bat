@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\core\winoldap\woa286rm
xmsmake -f winnewap
cd \win31\core\winoldap\swapper
xmsmake -f winoldap
xmsmake
cd \win31\core\winoldap\setup
xmsmake
