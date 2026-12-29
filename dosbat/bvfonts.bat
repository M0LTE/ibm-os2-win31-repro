@echo off
set INCLUDE=d:\win31\win386r\include
set TMP=c:\tmp
if not exist c:\tmp\nul mkdir c:\tmp
d:
cd \win31\win386r\vmdosapp\fonts
..\..\tools\xmsmake
cd select
..\..\..\tools\xmsmake
