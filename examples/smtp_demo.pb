;{	 smtp_demo.pb
;	 Version 0.2 [2014/08/13]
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

; Lädt eine Mail und versendet sie
; die Mail kann mit htmlmail_demo, mailalt_demo, mailatt_demo, plainmail_demo
; erzeugt werden

DeclareModule AWPBTools_Settings
  #Use_AWMessage = 1
  #Use_AWSmtp = 1
  #Enable_OpenSSL = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

Define *smtp.AWSmtp::SMTPClient, *msg.AWMessage::Message, file.s, err.i

OpenConsole()

PrintN("AWPB-Tools SMTP-Demo")
PrintN("")
Print("OpenSSL: ")
If AWSmtp::OpenSSLAvailable()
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
If *msg
  PrintN("success")
  file = OpenFileRequester("Please choose file to load", "", "EML-Files (*.eml)|*.eml", 0)
  If file
    Print("Loading mail ... ")
    If *msg\LoadEML(file)  
      PrintN("done")
      Print("Allocating SMTP-Client ... ")
      *smtp = AWSmtp::New()
      If *smtp
        PrintN("success")
        *smtp\SetHost("HOST", 25)    ;- Set  Mailserver und Port eintragen
        *smtp\SetLogin("USER", "PASS")        ;- Set  Login und Passwort eintragen        
        *smtp\SetSSLMethod(AWNetwork::#SSL_METHOD_TLSV1)
        Print("Connecting ... ")
        err = *smtp\Connect(AWSmtp::#SSL_FULL | AWSmtp::#CONN_AUTO)
        If err = AWSmtp::#ERR_NONE
          PrintN("done")
          Print("Sending message ... ")
          err = *smtp\SendMail(*msg)
          If err = AWSmtp::#ERR_NONE
            PrintN("success")
          Else
            Select err
              Case AWSmtp::#ERR_FAIL:   PrintN("failed - general failure")
              Default:                  PrintN("failed - unknown error")
            EndSelect
            PrintN("Server replied: " + *smtp\GetLastError())
          EndIf
          Print("Disconnecting ... ")
          If *smtp\DisConnect() = AWSmtp::#ERR_NONE
            PrintN("done")
          Else
            PrintN("failed")
          EndIf          
        Else
          Select err
            Case AWSmtp::#ERR_FAIL:   PrintN("failed - general failure")
            Case AWSmtp::#ERR_LOGIN:  PrintN("failed - login failed")
            Case AWSmtp::#ERR_USER:   PrintN("failed - username incorrect")
            Case AWSmtp::#ERR_PASS:   PrintN("failed - password incorrect")
            Default:                  PrintN("failed - unknown error")
          EndSelect
          PrintN("Server replied: " + *smtp\GetLastError())
        EndIf
        *smtp\Destroy()
      Else
        PrintN("failed")
      EndIf
    Else
      PrintN("failed")
    EndIf
  EndIf
  *msg\Destroy()
Else
  PrintN("failed")
EndIf

PrintN("Press return to exit")
Input()



; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 62
; FirstLine = 59
; Folding = -
; EnableUnicode
; EnableXP