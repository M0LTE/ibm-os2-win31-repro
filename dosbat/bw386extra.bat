@echo off
call d:\win31\setenv.bat
set INCLUDE=..\include;%INCLUDE%
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\win386r\pifedit
..\tools\xmsmake
cd \win31\win386r\w386cpl
..\tools\xmsmake
cd \win31\win386r\winmem32
..\tools\xmsmake RETAIL=1 winmem32
