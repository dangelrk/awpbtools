;{   message_demo2.pb
;    Version 0.2 [2014/11/25]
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

; First you intanciate an AWPB-Message Object

Define *message.AWMessage::Message

*message = AWMessage::New()
If *message = #Null : End : EndIf

; Load a plain email from disk (you can use the generated from message_demo1 or some other eml-file (maybe an exported thunderbird mail)

*message\LoadEML("plainmail.eml") ; LoadEML returns #False if it fails, be sure to check this in a real program

; now call Decode

*message\Decode()	; Decode returns #False if it fails, be sure to check this in a real program

; thats it, the message is decoded and ready to view
; how to access the data:

Debug("From:                 >" + *message\GetHeaderField(AWMessage::#HDR_FROM) + "<")
Debug("To:                   >" + *message\GetHeaderField(AWMessage::#HDR_TO) + "<")
Debug("To (adr only):        >" + *message\GetHeaderField(AWMessage::#HDR_TO_MAILS) + "<")
Debug("CC:                   >" + *message\GetHeaderField(AWMessage::#HDR_CC) + "<")
Debug("CC (adr only):        >" + *message\GetHeaderField(AWMessage::#HDR_CC_MAILS) + "<")
Debug("Date:                 >" + FormatDate("%dd.%mm.%yyyy %hh:%ii:%ss", *message\GetDate()) + "<")    
Debug("Date RFC:             >" + *message\GetHeaderField(AWMessage::#HDR_DATE) + "<")   
Debug("Subject:              >" + *message\GetHeaderField(AWMessage::#HDR_SUBJECT) + "<")
Debug("size plain text body: >" + Str(Len(*message\GetPlain())) + "<")
Debug("size full message:    >" + Str(*message\GetSize()) + "<")
Debug("Body Text (max 256B): >" + Left(*message\Getplain(), 256) + "<")

; finally destroy the message-Object to free used resources
*message\Destroy()

End


; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 31
; FirstLine = 12
; Folding = -
; EnableUnicode
; EnableXP