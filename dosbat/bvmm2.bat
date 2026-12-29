@echo off
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
d:
cd \win31\win386r\vmm
..\tools\xmsmake RETAIL=1
