;{	 customcrypt_demo1.pb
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
  #Use_AWCustomCrypt = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

Global *lib.AWCustomCrypt::CustomCrypt, teststring.s, *buf, bufsize.i, decstring.s

teststring = "Dies ist der zu verschluesselnde String!"

OpenConsole()

PrintN("AWPB-Tools CustomCrypt-Demo")
PrintN("")

Print("Allocating Object & Opening Library ... ")
*lib = AWCustomCrypt::New("CusCrypt1.dll")
If *lib
  PrintN("success")
  PrintN("Library Name:      " + *lib\LibName())
  PrintN("Library Version:   " + Str(*lib\LibVersion()) + "." + Str(*lib\LibRevision()))
  PrintN("Library Author:    " + *lib\LibAuthor())
  PrintN("Library Copyright: " + *lib\LibCopyright())
  PrintN("Library Licence:   " + *lib\LibLicence())
  PrintN("Library About:     " + *lib\LibAbout())
  
  PrintN("Original:   " + teststring)
  *buf = *lib\EncodeStr(teststring, @bufsize, #PB_Ascii)
  If *buf
    PrintN("Encrypted:  " + PeekS(*buf+5, -1, #PB_Ascii))
    decstring = *lib\DecodeStr(*buf, bufsize)
    PrintN("Decrypted:  " + decstring)
    *lib\FreeBuffer(*buf)
  Else
    PrintN("Encryption failed")
  EndIf
  
  *lib\Destroy()
Else
  PrintN("failed");
EndIf

PrintN("Press return to exit")
Input()



; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 37
; FirstLine = 17
; Folding = -
; EnableUnicode
; EnableXP