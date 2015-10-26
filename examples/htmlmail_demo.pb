;{   htmlmail_demo.pb
;    Version 0.4 [2014/11/25]
;    Copyright (C) 2011-14 Ronny Krueger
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
  #Use_AWMessage = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

OpenConsole()

PrintN("AWPB-Tools MailEncoder-Demo")
PrintN("")

Define *msg.AWMessage::Message, mailtext.s

Print("Allocating Message ... ")
*msg = AWMessage::New()
If *msg
  PrintN("success")
  Print("Building Message ... ")
  *msg\SetHeaderField(AWMessage::#HDR_FROM, "ABSENDERADRESSE")
  *msg\SetHeaderField(AWMessage::#HDR_TO, "EMPFÄNGERADRESSE")
  *msg\SetHeaderField(AWMessage::#HDR_SUBJECT, "Der Betreff der Mail")
  *msg\SetDateNow()
  
  mailtext = "<!DOCTYPE html PUBLIC "+Chr(34)+"-//W3C//DTD html 4.01 Transitional//EN"+Chr(34)+">"+Chr(10)
  mailtext + "<html><head><meta content="+Chr(34)+"text/html; charset="+AWCharset::GetSysCharsetName()+Chr(34)+" http-equiv="+Chr(34)+"content-type"+Chr(34)+">"
  mailtext + "<title></title></head><body><pre><code>"  ;               =========================== aktuelles Systemcharset benutzen
  mailtext + "Dies ist der HTML-Teil der Testmail."
  mailtext + "</code></pre></body></html>"
  
  *msg\SetBodyText(mailtext, AWMessage::#TYPE_HTML)
  
  If *msg\Encode()
    PrintN("done")
    PrintN("Saving mail ... ")
    If *msg\SaveEML("htmlmail.eml")
      PrintN("done")
    Else
      PrintN("failed")
    EndIf
    PrintN("Saving compressed binary mail ... ")
    If *msg\Save("htmlmail_comp.bin", AWZip::#COMP_MAX)
      PrintN("done")
    Else
      PrintN("failed")
    EndIf
    PrintN("Saving uncompressed binary mail ... ")
    If *msg\Save("htmlmail.bin", AWZip::#COMP_STORE)
      PrintN("done")
    Else
      PrintN("failed")
    EndIf
  Else
    PrintN("failed")
  EndIf  
  *msg\Destroy()
Else
  PrintN("failed")
EndIf

PrintN("Press return to exit")
Input()


; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 35
; FirstLine = 32
; Folding = -
; EnableUnicode
; EnableXP