;{   pop3_demo.pb
;	 Version 0.3 [2014/11/14]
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

; Ruft die erste Mail des angegebenen Acounts ab und zeigt Infos darüber an.

DeclareModule AWPBTools_Settings
  #Enable_OpenSSL = 1
  #Use_AWMessage = 1
  #Use_AWPop3 = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

Define *pop.AWPop3::POP3Client, *msg.AWMessage::Message, file.s, err.i, cnt.i, src.s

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
      
      Print("Getting Message-Count ... ")
      cnt = *pop\GetMailCount()
      If cnt >= 0
        PrintN("success")
        PrintN("There are " + Str(cnt) + " mails on the server.")
        If cnt > 0
          Print("Retrieving mail 1 ... ")
          src = *pop\GetFullMail(1)
          If src <> ""
            PrintN("success")
            *msg\SetMailSource(src)
            Print("Decoding message ... ")
            If *msg\Decode()
              PrintN("success")
              PrintN("Subject:         " + *msg\GetHeaderField(AWMessage::#HDR_SUBJECT))
              PrintN("From:            " + *msg\GetHeaderField(AWMessage::#HDR_FROM))
              PrintN("Date:            " + *msg\GetHeaderField(AWMessage::#HDR_DATE))
              PrintN("To:              " + *msg\GetHeaderField(AWMessage::#HDR_TO))
              PrintN("CC:              " + *msg\GetHeaderField(AWMessage::#HDR_CC))
              PrintN("Size HTML-Part:  " + Str(Len(*msg\GetHTML())))
              PrintN("Size Plain-Part: " + Str(Len(*msg\GetPlain())))
              PrintN("Mailsize:        " + Str(*msg\GetSize()))
            Else
              PrintN("failed")
            EndIf
          Else
            PrintN("failed")
          EndIf        
        Else
          PrintN("No mails to test retrieving.")  
        EndIf  
;       Else
;         Select err
;           Case #AWPB_POP3_ERR_FAIL:   PrintN("failed - general failure")
;           Default:                    PrintN("failed - unknown error")
;         EndSelect
;         PrintN("Server replied: " + *pop\GetServerResult())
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
; CursorPosition = 55
; FirstLine = 52
; Folding = -
; EnableUnicode
; EnableXP