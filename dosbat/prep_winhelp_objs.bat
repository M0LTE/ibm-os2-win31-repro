@echo off
set PATH=d:\winhelp\thctools\bin;d:\winhelp\thctools\binr
set TMP=c:\tmp
if not exist c:\tmp mkdir c:\tmp
set INCLUDE=d:\winhelp\thctools\include
set LIB=d:\winhelp\thctools\lib
set CL=-c -Owceg -DC6 -DNOONE -Id:\winhelp\help3.1\inc -W3 -Zip -Gs -nologo
d:
cd \winhelp\help3.1\src\winapp
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\back.obj back.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\config.obj config.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\dlgopen.obj dlgopen.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\env.obj env.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\hctc.obj hctc.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\hdlgann.obj hdlgann.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\hdlgbkmk.obj hdlgbkmk.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\hdlgfile.obj hdlgfile.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\hdlgsrch.obj hdlgsrch.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\helper.obj helper.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\hpntlogo.obj hpntlogo.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\hinit.obj hinit.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\history.obj history.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\hmain.obj hmain.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\hmessage.obj hmessage.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\hwproc.obj hwproc.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\print.obj print.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\printset.obj printset.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\sbutton.obj sbutton.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\scroller.obj scroller.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\secndary.obj secndary.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\vlb.obj vlb.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\wash.obj wash.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\drawicon.obj drawicon.c
cl -AM -DWIN -Id:\winhelp\help3.1\inc\wininc -Gwc -Fod:\winhelp\help3.1\nwinlib\virwinn.obj virwinn.c
