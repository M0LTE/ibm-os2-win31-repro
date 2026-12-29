@echo off
set PATH=d:\win31\win386r\tools;%PATH%
set INCLUDE=d:\win31\win386r\include
set TMP=c:\tmp
if not exist c:\tmp\nul mkdir c:\tmp
d:
cd \win31\win386r
tools\xmsmake RETAIL=1 %1
