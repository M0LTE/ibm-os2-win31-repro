@echo off
call d:\win31\setenv.bat
set TMP=c:\tmp
if not exist c:\tmp\nul mkdir c:\tmp
d:
cd \win31\core\gdi
if not exist RETAIL\nul mkdir RETAIL
cl -c -Alnw -PLM -W3 -G2s -Oacegilsz -Zipe -FoRETAIL\spool.obj -DPMODE -DBUILDDLL -NT _SPOOL spool.c
cl -c -Alnw -PLM -W3 -G2s -Oacegilsz -Zipe -FoRETAIL\spool2.obj -DPMODE -DBUILDDLL -NT _SPOOL2 spool2.c
cl -c -Alnw -PLM -W3 -G2s -Oacegilsz -Zipe -FoRETAIL\spool3.obj -DPMODE -DBUILDDLL -NT _SPOOL3 spool3.c
