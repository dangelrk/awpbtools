;{   libcuscrypt1.pb
;    Version 0.1 [2014/11/05]
;    Copyright (C) 2014 Ronny Krüger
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

Global StrBuf.s

CompilerIf #PB_Compiler_OS = #PB_OS_Windows
  ProcedureDLL AttachProcess(Instance)
  EndProcedure
  ProcedureDLL DetachProcess(Instance)
  EndProcedure
  ProcedureDLL AttachThread(Instance)
  EndProcedure
  ProcedureDLL DetachThread(Instance)
  EndProcedure
CompilerEndIf

ProcedureCDLL.i InitLib(*userdata)
EndProcedure
ProcedureCDLL.i FreeLib(*userdata)
EndProcedure

ProcedureCDLL.i Encrypt(*from, fromsize.i, *encsize, *userdata)
  Protected *buf, i, c.a
  
  *buf = AllocateMemory(fromsize)
  If *buf
    PokeI(*encsize, fromsize)
    For i = 0 To fromsize-1
      c = PeekA(*from + i)
      If c >= 65 And c < 90
        c + 1
      ElseIf c = 90
        c = 65
      ElseIf c >= 97 And c < 122
        c + 1
      ElseIf c = 122
        c = 97
      EndIf
      PokeA(*buf + i, c)
    Next
    
    ProcedureReturn *buf
  EndIf
  
  ProcedureReturn #Null
EndProcedure
ProcedureCDLL.i Decrypt(*from, fromsize.i, *encsize, *userdata)
  Protected *buf, i, c.a
  
  *buf = AllocateMemory(fromsize)
  If *buf
    PokeI(*encsize, fromsize)
    For i = 0 To fromsize-1
      c = PeekA(*from + i)
      If c > 65 And c <= 90
        c - 1
      ElseIf c = 65
        c = 90
      ElseIf c > 97 And c <= 122
        c - 1
      ElseIf c = 97
        c = 122
      EndIf
      PokeA(*buf + i, c)
    Next
    
    ProcedureReturn *buf
  EndIf
  
  ProcedureReturn #Null
EndProcedure
ProcedureCDLL.i FreeBuffer(*buffer, *userdata)
  FreeMemory(*buffer)  
EndProcedure

ProcedureCDLL.i LibVersion()
  ProcedureReturn 1  
EndProcedure
ProcedureCDLL.i LibRevision()
  ProcedureReturn 0
EndProcedure

ProcedureCDLL.i LibName()
  StrBuf = Space(200)
  PokeS(@StrBuf, "CusCrypt1", -1, #PB_Ascii)
  ProcedureReturn @StrBuf
EndProcedure
ProcedureCDLL.i LibAuthor()
  StrBuf = Space(200)
  PokeS(@StrBuf, "Author-String", -1, #PB_Ascii)
  ProcedureReturn @StrBuf
EndProcedure
ProcedureCDLL.i LibCopyright()
  StrBuf = Space(200)
  PokeS(@StrBuf, "Copyright-Holder", -1, #PB_Ascii)
  ProcedureReturn @StrBuf
EndProcedure
ProcedureCDLL.i LibAbout()
  StrBuf = Space(200)
  PokeS(@StrBuf, "Testlibrary for the new CustomCrypt-Module", -1, #PB_Ascii)
  ProcedureReturn @StrBuf
EndProcedure
ProcedureCDLL.i LibLicence()
  StrBuf = Space(200)
  PokeS(@StrBuf, "LGPL V3", -1, #PB_Ascii)
  ProcedureReturn @StrBuf
EndProcedure


