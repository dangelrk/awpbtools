;{	 date_demo.pb
;	   Version 0.3 [2014/11/25]
;    Copyright (C) 2011 Ronny Krueger
;
;    This file is part of AWPB-Tools.
;
;    AWPB-Tools is free software: you can redistribute it and/or modify
;    it under the terms of the GNU Lesser General Public License as published by
;    the Free Software Foundation, either version 3 of the License, or
;    (at your option) any later version.
;
;    AWPB-Tools is distributed in the hope that it will be useful,
;    but WITHOUT ANY WARRANTY; without even the implied warranty of
;    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;    GNU Lesser General Public License for more details.
;
;    You should have received a copy of the GNU Lesser General Public License
;    along with AWPB-Tools.  If not, see <http://www.gnu.org/licenses/>.
;}

EnableExplicit

DeclareModule AWPBTools_Settings
  #Use_AWDate = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

OpenConsole()

PrintN("AWPB-Tools Date-Demo")
PrintN("")

Global datum.i, datumrfc.s, jetzt.i

UseModule AWDate
  jetzt    = Date()
  datumrfc = DateToRFC2822(jetzt)
  datum    = RFC2822ToDate(datumrfc)

  PrintN("aktuelle Zeit:     " + FormatDate("%dd.%mm.%yyyy - %hh:%ii:%ss", jetzt))
  PrintN("als RFC2822:       " + datumrfc)
  PrintN("RFC2822 dekodiert: " + FormatDate("%dd.%mm.%yyyy - %hh:%ii:%ss", datum))
UnuseModule AWDate
  
PrintN("Press return to exit")
Input()



; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 1
; Folding = -
; EnableUnicode
; EnableXP