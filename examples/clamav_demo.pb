;{	 clamav_demo.pb
;	   Version 0.1 [2014/11/28]
;    Copyright (C) 2014 Ronny Krueger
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

; Lädt eine Mail und versendet sie
; die Mail kann mit htmlmail_demo, mailalt_demo, mailatt_demo, plainmail_demo
; erzeugt werden

DeclareModule AWPBTools_Settings
  #Use_AWClamAV = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

Global *buf, bufsize.i

OpenConsole()

PrintN("AWPB-Tools ClamAV-Demo")
PrintN("")

Print("Opening libclamav.dll ... ")
If AWClamAV::InitLibrary("C:\Users\ils\Downloads\clamav-0.98.5-x64\ClamAV-x64")
  PrintN("success")
  Print("Initializing Engine ... ")
  If AWClamAV::InitEngine(AWClamAV::#CL_DB_STDOPT, "C:\Users\ils\Downloads\clamav-amd64-0.98.4-2-gec232b6\clamav-amd64-0.98.4\db")
    PrintN("success")
    PrintN("Signatures in DB: " + AWClamAV::GetSignatureCount())
    
    
    AWClamAV::FreeEngine()
  Else
    Print("failed")
    PrintN(AWClamAV::GetLastError())
  EndIf
  AWClamAV::FreeLibrary()
Else
  PrintN("failed")
EndIf

PrintN("Press return to exit")
Input()


; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 1
; Folding = -
; EnableUnicode
; EnableXP