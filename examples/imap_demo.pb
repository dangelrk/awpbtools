;{	 imap_demo.pb
;	 Version 0.1 [2014/11/27]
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
  #Use_AWMessage = 1
  #Use_AWImap = 1
  #Enable_OpenSSL = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

Define *imap.AWImap::IMAPClient, *msg.AWMessage::Message, file.s, err.i

OpenConsole()

PrintN("AWPB-Tools IMAP-Demo")
PrintN("")
Print("OpenSSL: ")
If AWImap::OpenSSLAvailable()
  PrintN("available")
Else
  PrintN("not available")
EndIf
Print("Network: ")
If AWNetwork::initialized
  PrintN("initialized")
Else
  PrintN("not initialized")
EndIf

Print("Allocating Message ... ")
*msg = AWMessage::New()
If *msg <> #Null
  PrintN("success")
  Print("Allocating IMAP-Client ... ")
  *imap = AWImap::New()
  If *imap
    PrintN("success")
    *imap\SetHost("HOST", 143)                        ;- Set  Mailserver und Port eintragen
    *imap\SetLogin("USER", "PASS")        ;- Set  Login und Passwort eintragen        
    *imap\SetSSLMethod(AWNetwork::#SSL_METHOD_TLSV1)
    Print("Connecting ... ")
    err = *imap\Connect(AWImap::#SSL_TRY | AWImap::#CONN_AUTO)
    If err = AWImap::#ERR_NONE
      PrintN("done")
      
      Print("Getting Status ... ")
      err = *imap\STATUS("INBOX", AWImap::#REQ_MESSAGES | AWImap::#REQ_RECENT | AWImap::#REQ_UNSEEN)
      If err = AWImap::#ERR_NONE
        PrintN("success")
        PrintN("Result:")
        PrintN(*imap\GetReceivedString())
      EndIf
    Else
      PrintN("failed")
    EndIf
    *imap\Destroy()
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
; CursorPosition = 57
; FirstLine = 42
; Folding = -
; EnableUnicode
; EnableXP