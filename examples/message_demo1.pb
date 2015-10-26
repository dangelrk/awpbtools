;{   message_demo1.pb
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

; Create an email message, basic usage
*message\SetHeaderField(AWMessage::#HDR_FROM, "sender@hostname.com")
*message\SetHeaderField(AWMessage::#HDR_TO, "receipient@hostname.com")
*message\SetHeaderField(AWMessage::#HDR_SUBJECT, "Subject of the mail")
*message\SetDateNow() ; set creation date and time of the mail to now
*message\SetBodyText("This is the body of the message.", AWMessage::#TYPE_PLAIN)

; if all fields are set, encode the message

*message\Encode()	; Encode returns #False if it fails, be sure to check this in a real program

; thats it, the message is ready
; now you can save it to EML (this ist plain text; also importable by thunderbird etc)
; you can name this *.txt too, then you can open it using notepad etc

*message\SaveEML("plainmail.eml")		; SaveEML returns #False if it fails, be sure to check this in a real program

; finally destroy the message-Object to free used resources
*message\Destroy()

End

; done, check the created file


; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 31
; FirstLine = 8
; Folding = -
; EnableUnicode
; EnableXP