;{ awsupport.pbi
;  Version 0.6 [2015/10/26]
;  Copyright (C) 2014-15 Ronny Krueger
;
;  This file is part of AWPB-Tools.
;
;  AWPB-Tools is free software: you can redistribute it and/or modify
;  it under the terms of the GNU Lesser General Public License as published by
;  the Free Software Foundation, either version 3 of the License, or
;  (at your option) any later version.
;
;  AWPB-Tools is distributed in the hope that it will be useful,
;  but WITHOUT ANY WARRANTY; without even the implied warranty of
;  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;  GNU Lesser General Public License for more details.
;
;  You should have received a copy of the GNU Lesser General Public License
;  along with AWPB-Tools.  If not, see <http://www.gnu.org/licenses/>.
;}

UseMD5Fingerprint()

DeclareModule AWSupport
  #IP_NONE    = 0
  #IP_V4      = 1
  #IP_V6      = 2
  
  Declare.i TrimWSBin(*txt, len.i, *newlen)
  Declare.i TrimWSBinLeft(*txt, len.i, *newlen)
  Declare.i TrimWSBinRight(*txt, len.i, *newlen)
  Declare.s TrimWS(string.s)
  Declare.s TrimWSLeft(string.s)
  Declare.s TrimWSRight(string.s)
  Declare.s TrimWSQ(string.s)
  Declare.s TrimWSGL(string.s)
  Declare.i FindLastChar(text.s, char.c)
  Declare.s CombinePath(path1.s, path2.s, replace.b = #False)
  Declare.s CalcMD5(string.s, type.i = #PB_Ascii)
  Declare.s GetLine(txt.s, start.i, *newstart)
  Declare.i IsIP(ip.s)
  Declare.s HMAC_MD5(str.s, key.s)
  Declare.i StartsWith(str1.s, str2.s, ignorecase.i = #False)
  Declare.i EndsWith(str1.s, str2.s, ignorecase.i = #False)
EndDeclareModule

Module AWSupport
  EnableExplicit
  
  #TRIM_LEFT  = 1
  #TRIM_RIGHT = 2
  #TRIM_BOTH  = #TRIM_LEFT | #TRIM_RIGHT
  
  Procedure.i TrimWSBin_(*txt, len.i, *newlen, trimmode.i)
    Protected *l, *r, *res
  
    *res = #Null
    If *txt And (len > 0) And *newlen
      *l = *txt                                                   ; erstes Zeichen
      *r = *l + len - 1                                           ; letztes Zeichen
      
      If (trimmode & #TRIM_LEFT) = #TRIM_LEFT
        While (PeekA(*l) < 33) And (*l < *r) : *l + 1 : Wend      ; erstes druckbares Zeichen von links suchen
      EndIf
      If (trimmode & #TRIM_RIGHT) = #TRIM_RIGHT
        While (PeekA(*r) < 33) And (*r > *l) : *r - 1 : Wend      ; erstes druckbares Zeichen von rechts suchen
      EndIf
      
      If *r = *l
        If PeekA(*l) >= 33
          *res = *l
          len  = 1
        EndIf
      Else
        *res = *l
        len  = *r - *l + 1
      EndIf
      
      PokeI(*newlen, len)
    EndIf
    
    ProcedureReturn *res
  EndProcedure
  Procedure.i TrimWSBin(*txt, len.i, *newlen)
    ProcedureReturn TrimWSBin_(*txt, len, *newlen, #TRIM_BOTH)
  EndProcedure
  Procedure.i TrimWSBinLeft(*txt, len.i, *newlen)
    ProcedureReturn TrimWSBin_(*txt, len, *newlen, #TRIM_LEFT)
  EndProcedure
  Procedure.i TrimWSBinRight(*txt, len.i, *newlen)
    ProcedureReturn TrimWSBin_(*txt, len, *newlen, #TRIM_RIGHT)
  EndProcedure
  Procedure.s TrimWS_(txt.s, trimmode.i)
    Protected *l, *r, res.s
    
    res = ""
    If Len(txt) > 0
      *l = @txt                                                 ; erstes Zeichen
      *r = *l + StringByteLength(txt) - SizeOf(Character)            ; letztes Zeichen
      
      If (trimmode & #TRIM_LEFT) = #TRIM_LEFT
        While (PeekC(*l) < 33) And (*l < *r) : *l + SizeOf(Character) : Wend 
      EndIf
      If (trimmode & #TRIM_RIGHT) = #TRIM_RIGHT
        While (PeekC(*r) < 33) And (*r > *l) : *r - SizeOf(Character) : Wend
      EndIf
      
      If *r = *l
        If PeekC(*l) < 33
          res = ""
        Else
          res = Chr(PeekC(*l))      
        EndIf
      Else
        res = PeekS(*l, ((*r - *l) / SizeOf(Character)) + 1)
      EndIf
    EndIf
  
  ProcedureReturn res   
EndProcedure
  Procedure.s TrimWS(txt.s)
    ProcedureReturn TrimWS_(txt, #TRIM_BOTH)
  EndProcedure
  Procedure.s TrimWSLeft(txt.s)
    ProcedureReturn TrimWS_(txt, #TRIM_LEFT)
  EndProcedure
  Procedure.s TrimWSRight(txt.s)
    ProcedureReturn TrimWS_(txt, #TRIM_RIGHT)
  EndProcedure
  Procedure.s TrimWSQ(txt.s)
    ; alle nicht druckbaren Zeichen einschliesslich "" entfernen (ASCII < 33)
    Protected *l, *r, res.s
  
    res = ""
    If Len(txt) > 0
      *l = @txt                                           ; erstes Zeichen
      *r = *l + StringByteLength(txt) - SizeOf(Character)      ; letztes Zeichen
      
      While ((PeekC(*l) < 33) Or (PeekC(*l) = 34)) And (*l < *r) : *l + SizeOf(Character) : Wend
      While ((PeekC(*r) < 33) Or (PeekC(*r) = 34)) And (*r > *l) : *r - SizeOf(Character) : Wend
      
      If *r = *l
        If ((PeekC(*l) < 33) Or (PeekC(*l) = 34))
          res = ""
        Else  
          res = Chr(PeekC(*l))
        EndIf
      Else
        res = PeekS(*l, ((*r - *l) / SizeOf(Character)) + 1)
      EndIf
    EndIf
    
    ProcedureReturn res   
EndProcedure
  Procedure.s TrimWSGL(txt.s)
    ; alle nicht druckbaren Zeichen einschliesslich <> entfernen (ASCII < 33)
    Protected *l, *r, res.s
    
    res = ""
    If Len(txt) > 0
      *l = @txt                                           ; erstes Zeichen
      *r = *l + StringByteLength(txt) - SizeOf(Character)      ; letztes Zeichen
      
      While ((PeekC(*l) < 33) Or (PeekC(*l) = '<')) And (*l < *r) : *l + SizeOf(Character) : Wend
      While ((PeekC(*r) < 33) Or (PeekC(*r) = '>')) And (*r > *l) : *r - SizeOf(Character) : Wend
      
      If *r = *l
        If ((PeekC(*l) < 33) Or (PeekC(*l) = 34))
          res = ""
        Else  
          res = Chr(PeekC(*l))
        EndIf
      Else
        res = PeekS(*l, ((*r - *l) / SizeOf(Character)) + 1)
      EndIf
    EndIf
    
    ProcedureReturn res   
  EndProcedure
  Procedure.i FindLastChar(txt.s, char.c)
    ; ermittelt das letzte Vorkommen eines Zeichens in einem String
    Protected *txt, len.i, pos.i
    
    len  = Len(txt)
    *txt = @txt + StringByteLength(txt) - SizeOf(Character)
    For pos = len To 1 Step -1
      If PeekC(*txt) = char : Break : EndIf
      *txt - SizeOf(Character)
    Next pos
    
    ProcedureReturn pos
  EndProcedure
  Procedure.s CombinePath(path.s, file.s, replace.b = #False)
    ; kombiniert einen Pfad mit einem Dateinamen/Ordnernamen wobei der Delimiter Betriebssystemabhängig korrekt gesetzt wird
    If Len(path) > 0
      If Len(file) > 0
        CompilerSelect #PB_Compiler_OS 
          CompilerCase #PB_OS_Windows
            If replace
              ReplaceString(path, "/", "\", #PB_String_InPlace)  
              ReplaceString(file, "/", "\", #PB_String_InPlace)  
            EndIf
            If Right(path, 1) <> "\"
              path + "\"
            EndIf  
            If Left(file, 1) = "\"
              file = Mid(file, 2)
            EndIf  
          CompilerCase #PB_OS_Linux
            If replace
              ReplaceString(path, "\", "/", #PB_String_InPlace)  
              ReplaceString(file, "\", "/", #PB_String_InPlace)  
            EndIf
            If Right(path, 1) <> "/"
              path + "/"
            EndIf  
            If Left(file, 1) = "/"
              file = Mid(file, 2)
            EndIf  
        CompilerEndSelect
        path + file
      EndIf  
      ProcedureReturn path
    Else
      ProcedureReturn file
    EndIf
  EndProcedure
  Procedure.s CalcMD5(string.s, type.i = #PB_Ascii)
		Protected res.s
;  		, *bin, len.i, buflen.i
;     
;     res    = ""
;     len    = Len(string)
;     buflen = StringByteLength(string, type)
;     If (len > 0) And (buflen > 0)
;       *bin = AllocateMemory(buflen + 2)
;       If *bin <> #Null
;         PokeS(*bin, string, len, type)
;         res = Fingerprint(*bin, buflen, #PB_Cipher_MD5)
;         FreeMemory(*bin)
;       EndIf
;     EndIf
  	
  	res = StringFingerprint(string, #PB_Cipher_MD5, 0, type)
  	
  	ProcedureReturn res
  EndProcedure
  Procedure.s GetLine(txt.s, start.i, *newstart)
    Protected res.s, p.i, l.i
    
    res = ""
    l   = Len(txt)
    PokeI(*newstart, -1)
    If (l > 0) And (start <= l)
      p = FindString(txt, Chr(10), start)
      If p = 0
        p = FindString(txt, Chr(13), start)
      EndIf
      
      If p > start
        res = Mid(txt, start, p - start)
        PokeI(*newstart, p + 1)
      ElseIf p = start
        PokeI(*newstart, p + 1)
      Else
        res = Mid(txt, start)
      EndIf    
    EndIf
    
    ProcedureReturn res
  EndProcedure
  Procedure.i IsIP(ip.s)
    Protected p.i, res.i, i.i, b.s, v.i
    
    p = CountString(ip, ".")
    If p = 3
      res = #IP_V4
    ElseIf p = 5
      res = #IP_V6
    Else
      ProcedureReturn #IP_NONE
    EndIf
    For i = 0 To p
      b = StringField(ip, i + 1, ".")
      If b = "" : ProcedureReturn #IP_NONE : EndIf
      v = Val(b)
      If (Str(v) <> b) Or (v > 255) Or (v < 0)
        ProcedureReturn #IP_NONE
      EndIf
    Next i
    
    ProcedureReturn res
  EndProcedure
  Procedure.i StartsWith(str1.s, str2.s, ignorecase.i = #False)
    If ignorecase
      If LCase(Left(str1, Len(str2))) = LCase(str2)
        ProcedureReturn #True
      EndIf
    Else
      If Left(str1, Len(str2)) = str2
        ProcedureReturn #True
      EndIf
    EndIf
    
    ProcedureReturn #False
  EndProcedure
  Procedure.i EndsWith(str1.s, str2.s, ignorecase.i = #False)
    If ignorecase
      If LCase(Right(str1, Len(str2))) = LCase(str2)
        ProcedureReturn #True
      EndIf
    Else
      If Right(str1, Len(str2)) = str2
        ProcedureReturn #True
      EndIf
    EndIf
    
    ProcedureReturn #False
  EndProcedure
  
  
  ; HMAC Implementation
  ;- TODO check Allocations etc
  
  Structure HMAC_DATA
    Mode.i
    *OKeyPad
    Fingerprint.i
  EndStructure
  #HashByteSize  = 16
  #HashBlockSize = 64
  
  Procedure.i ConvertHexToBin(value.s)
    Protected index.i, len.i, *buf
    
    len  = Len(value)
    *buf = AllocateMemory(len / 2)
    
    For index = 1 To len Step 2
      PokeA(*buf + (Index - 1) / 2, Val("$" + Mid(value, Index, 2)))
    Next
    
    ProcedureReturn *buf
  EndProcedure
  Procedure.i ExamineHMAC(*Key, KeySize.i)
    Protected *NewKey, fingerprint.i, HashString.s, *Hash, *OKeyPad, *IKeyPad, Index.i, *HMAC.HMAC_DATA

    *HMAC   = AllocateMemory(SizeOf(HMAC_DATA))
    *NewKey = AllocateMemory(#HashBlockSize)
    If KeySize > #HashBlockSize
      Fingerprint = StartFingerprint(#PB_Any, #PB_Cipher_MD5)
      AddFingerprintBuffer(Fingerprint, *Key, KeySize)
      HashString  = FinishFingerprint(Fingerprint)
      *Hash       = ConvertHexToBin(HashString)
      CopyMemory(*Hash, *NewKey, #HashByteSize)
      FreeMemory(*Hash)
    Else
      CopyMemory(*Key, *NewKey, KeySize)
    EndIf
    *HMAC\OKeyPad = AllocateMemory(#HashBlockSize, #PB_Memory_NoClear)
    *IKeyPad      = AllocateMemory(#HashBlockSize, #PB_Memory_NoClear)
    For Index = 0 To #HashBlockSize - 1
      PokeB(*HMAC\OKeyPad + Index, PeekB(*NewKey + Index) ! $5c)
      PokeB(*IKeyPad + Index, PeekB(*NewKey + Index) ! $36)
    Next
    FreeMemory(*NewKey)
    *HMAC\Fingerprint = StartFingerprint(#PB_Any, #PB_Cipher_MD5)
    AddFingerprintBuffer(*HMAC\Fingerprint, *IKeyPad, #HashBlockSize)
    FreeMemory(*IKeyPad)
    
    ProcedureReturn *HMAC
  EndProcedure
  Procedure   NextHMAC(*HMAC.HMAC_DATA, *Message, MessageSize.i = -1)
    If MessageSize = -1 : MessageSize = MemorySize(*Message) : EndIf
    If MessageSize > 0 : AddFingerprintBuffer(*HMAC\Fingerprint, *Message, MessageSize) : EndIf
  EndProcedure
  Procedure.s FinishHMAC(*HMAC.HMAC_DATA)
    Protected HashString.s, *Hash, Fingerprint.i
    
    HashString  = FinishFingerprint(*HMAC\Fingerprint)
    *Hash       = ConvertHexToBin(HashString)
    Fingerprint = StartFingerprint(#PB_Any, #PB_Cipher_MD5)
    AddFingerprintBuffer(Fingerprint, *HMAC\OKeyPad, #HashBlockSize)
    AddFingerprintBuffer(Fingerprint, *Hash, #HashByteSize)
    HashString = FinishFingerprint(Fingerprint)
    FreeMemory(*Hash)
    FreeMemory(*HMAC\OKeyPad)
    FreeMemory(*HMAC)

    ProcedureReturn HashString
  EndProcedure
  Procedure.s HMAC(*Key, KeySize.i, *Message, MessageSize.i)
    Protected *HMAC.HMAC_DATA
    
    *HMAC = ExamineHMAC(*Key, KeySize)
    NextHMAC(*HMAC, *Message, MessageSize)
    
    ProcedureReturn FinishHMAC(*HMAC)
  EndProcedure
  Procedure.s HMAC_MD5(str.s, key.s)
    Protected KeySize.i, *Key, MessageSize.i, *Message, HMAC.s
    
    KeySize = StringByteLength(Key, #PB_UTF8)
    *Key    = AllocateMemory(KeySize + SizeOf(Character))
    PokeS(*Key, Key, -1, #PB_UTF8)
    MessageSize = StringByteLength(str, #PB_UTF8)
    *Message    = AllocateMemory(MessageSize + SizeOf(Character))
    PokeS(*Message, str, -1, #PB_UTF8)
    HMAC        = HMAC(*Key, KeySize, *Message, MessageSize)
    FreeMemory(*Key)
    FreeMemory(*Message)
    
    ProcedureReturn HMAC
  EndProcedure
EndModule



; DeclareModule HMAC
;   
;   EnableExplicit
;   
;   Enumeration Mode
;     #Hash_MD5
;     #Hash_SHA1
;   EndEnumeration
;   
;   Declare.i ExamineHMAC(*Key, KeySize.i, Mode.i)
;   Declare  NextHMAC(*HMAC, *Message, MessageSize.i = -1)
;   Declare.s FinishHMAC(*HMAC)
;   
;   Declare.s HMAC(*Key, KeySize.i, *Message, MessageSize.i, Mode.i)
;   
;   Declare.s StringHMAC(Key.s, Message.s, Mode.i)
;   
; EndDeclareModule
; 
; Module HMAC
;   
;   EnableExplicit
;   
;   Structure HMAC_DATA
;     Mode.i
;     *OKeyPad
;     Fingerprint.i
;   EndStructure
;   
;   Global Dim HashByteSize.i(1)
;   HashByteSize(#Hash_MD5) = 16
;   HashByteSize(#Hash_SHA1) = 20
;   
;   Global Dim HashBlockSize.i(1)
;   HashBlockSize(#Hash_MD5) = 64
;   HashBlockSize(#Hash_SHA1) = 64
;   
;   Procedure.i ConvertHexToBin(String.s)
;     Protected Index.i, Len.i = Len(String), *DestMemory = AllocateMemory(Len / 2)
;     For Index = 1 To Len Step 2
;       PokeA(*DestMemory + (Index - 1) / 2, Val("$" + Mid(String, Index, 2)))
;     Next
;     ProcedureReturn *DestMemory
;   EndProcedure
;   
;   Procedure.i ExamineFingerprint(Mode.i)
;     Protected Fingerprint.i
;     Select Mode
;       Case #Hash_MD5
;         Fingerprint = ExamineMD5Fingerprint(#PB_Any)
;       Case #Hash_SHA1
;         Fingerprint = ExamineSHA1Fingerprint(#PB_Any)
;     EndSelect
;     ProcedureReturn Fingerprint
;   EndProcedure
;   
;   Procedure.i ExamineHMAC(*Key, KeySize.i, Mode.i)
;     Protected *NewKey, Fingerprint.i, HashString.s, *Hash, *OKeyPad, *IKeyPad, Index.i, *HMAC.HMAC_DATA
;     *HMAC = AllocateMemory(SizeOf(HMAC_DATA))
;     *HMAC\Mode = Mode
;     *NewKey = AllocateMemory(HashBlockSize(Mode))
;     If KeySize > HashBlockSize(Mode)
;       Fingerprint = ExamineFingerprint(Mode)
;       NextFingerprint(Fingerprint, *Key, KeySize)
;       HashString = FinishFingerprint(Fingerprint)
;       *Hash = ConvertHexToBin(HashString)
;       CopyMemory(*Hash, *NewKey, HashByteSize(Mode))
;       FreeMemory(*Hash)
;     Else
;       CopyMemory(*Key, *NewKey, KeySize)
;     EndIf
;     *HMAC\OKeyPad = AllocateMemory(HashBlockSize(Mode), #PB_Memory_NoClear)
;     *IKeyPad = AllocateMemory(HashBlockSize(Mode), #PB_Memory_NoClear)
;     For Index = 0 To HashBlockSize(Mode) - 1
;       PokeB(*HMAC\OKeyPad + Index, PeekB(*NewKey + Index) ! $5c)
;       PokeB(*IKeyPad + Index, PeekB(*NewKey + Index) ! $36)
;     Next
;     FreeMemory(*NewKey)
;     *HMAC\Fingerprint = ExamineFingerprint(Mode)
;     NextFingerprint(*HMAC\Fingerprint, *IKeyPad, HashBlockSize(Mode))
;     FreeMemory(*IKeyPad)
;     ProcedureReturn *HMAC
;   EndProcedure
;   
;   Procedure NextHMAC(*HMAC.HMAC_DATA, *Message, MessageSize.i = -1)
;     If MessageSize = -1 : MessageSize = MemorySize(*Message) : EndIf
;     If MessageSize > 0 : NextFingerprint(*HMAC\Fingerprint, *Message, MessageSize) : EndIf
;   EndProcedure
;   
;   Procedure.s FinishHMAC(*HMAC.HMAC_DATA)
;     Protected HashString.s, *Hash, Fingerprint.i
;     HashString = FinishFingerprint(*HMAC\Fingerprint)
;     *Hash = ConvertHexToBin(HashString)
;     Fingerprint = ExamineFingerprint(*HMAC\Mode)
;     NextFingerprint(Fingerprint, *HMAC\OKeyPad, HashBlockSize(*HMAC\Mode))
;     NextFingerprint(Fingerprint, *Hash, HashByteSize(*HMAC\Mode))
;     HashString = FinishFingerprint(Fingerprint)
;     FreeMemory(*Hash)
;     FreeMemory(*HMAC\OKeyPad)
;     FreeMemory(*HMAC)
;     ProcedureReturn HashString
;   EndProcedure
;   
;   Procedure.s HMAC(*Key, KeySize.i, *Message, MessageSize.i, Mode.i)
;     Protected *HMAC = ExamineHMAC(*Key, KeySize, Mode)
;     NextHMAC(*HMAC, *Message, MessageSize)
;     ProcedureReturn FinishHMAC(*HMAC)
;   EndProcedure
;   
;   Procedure.s StringHMAC(Key.s, Message.s, Mode.i)
;     Protected KeySize.i, *Key, MessageSize.i, *Message, HMAC.s
;     KeySize = StringByteLength(Key, #PB_UTF8)
;     *Key = AllocateMemory(KeySize + SizeOf(Character))
;     PokeS(*Key, Key, -1, #PB_UTF8)
;     MessageSize = StringByteLength(Message, #PB_UTF8)
;     *Message = AllocateMemory(MessageSize + SizeOf(Character))
;     PokeS(*Message, Message, -1, #PB_UTF8)
;     HMAC = HMAC(*Key, KeySize, *Message, MessageSize, Mode)
;     FreeMemory(*Key)
;     FreeMemory(*Message)
;     ProcedureReturn HMAC
;   EndProcedure
;   
; EndModule
; 
; ;- Beispiel
; CompilerIf #PB_Compiler_IsMainFile
;   
;   EnableExplicit
;   
;   UseModule HMAC
;   
;   Define Key.s = ""
;   Define Message.s = ""
;   
;   Debug "Key = ''  Message = ''"
;   Debug "HMAC_MD5: " + StringHMAC(Key, Message, #Hash_MD5)
;   Debug "HMAC_SHA1: " + StringHMAC(Key, Message, #Hash_SHA1)
;   
;   Debug ""
;   
;   Define Key.s = "key"
;   Define Message.s = "The quick brown fox jumps over the lazy dog"
;   
;   Debug "Key = 'key'  Message = 'The quick brown fox jumps over the lazy dog'"
;   Debug "HMAC_MD5: " + StringHMAC(Key, Message, #Hash_MD5)
;   Debug "HMAC_SHA1: " + StringHMAC(Key, Message, #Hash_SHA1)
;   
; CompilerEndIf
  
	
	
; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 545
; FirstLine = 501
; Folding = -----
; EnableUnicode
; EnableXP