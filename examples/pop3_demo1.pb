;{   pop3_demo1.pb
;    Version 0.1 [2014/11/14]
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

; Ruft die erste Mail des angegebenen Acounts ab und zeigt Infos darüber an.

DeclareModule AWPBTools_Settings
  #Use_AWPop3 = 1
  #Use_AWMessage = 1
  #Enable_OpenSSL = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

Define *pop.AWPop3::POP3Client, *msg.AWMessage::Message, file.s, err.i
NewList IDs.AWPop3::sID()

OpenConsole()

PrintN("AWPB-Tools POP3-Demo")
PrintN("")
Print("OpenSSL: ")
If AWPop3::OpenSSLAvailable()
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
  Print("Allocating POP3-Client ... ")
  *pop = AWPop3::New()
  If *pop
    PrintN("success")
    *pop\SetHost("HOST", 110)                        ;- Set  Mailserver und Port eintragen
    *pop\SetLogin("USER", "PASS")        ;- Set  Login und Passwort eintragen        
    *pop\SetSSLMethod(AWNetwork::#SSL_METHOD_TLSV1)
    Print("Connecting ... ")
    err = *pop\Connect(AWPop3::#SSL_FORCE | AWPop3::#CONN_AUTO)
    If err = AWPop3::#ERR_NONE
      PrintN("done")
      
      Print("Getting Message UIDL List ... ")
      err = *pop\GetUIDList(IDs())
      If err = AWPop3::#ERR_NONE
        PrintN("success")
        PrintN("Mailcount: " + Str(ListSize(IDs())))
        PrintN("UIDL values follow: ")
        ForEach IDs()
          PrintN("Mail Index: " + Str(IDs()\index) + " * MUID: " + IDs()\uid)
        Next
      Else
        PrintN("failed")
      EndIf
    Else
      PrintN("failed")
    EndIf
    *pop\Destroy()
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
; CursorPosition = 56
; FirstLine = 45
; Folding = -
; EnableUnicode
; EnableXP