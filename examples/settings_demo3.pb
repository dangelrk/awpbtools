;{	 settings_demo3.pb
;	   Version 0.1 [2015/11/11]
;    Copyright (C) 2015 Ronny Krueger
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
  #Use_AWSettings = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

OpenConsole()

PrintN("AWPB-Tools Settings-Demo 3")
PrintN("")

Structure Test
	a.l
	b.f
	c.q
EndStructure

Define *sf.AWSettings::Settings, t1.Test, t2.Test

Print("Allocating Settings ... ")
*sf = AWSettings::New()
If *sf
  PrintN("success")
  Print("Opening file ... ")
  If *sf\Open("settingsdata.ini")
  	PrintN("success")
  	
  	t1\a = $ABCD
  	t1\b = 123.456
  	t1\c = $1234567890abcdef
  	
  	PrintN("Test 1: " + Str(t1\a) + " " + StrF(t1\b) + " " + Str(t1\c))
  	PrintN("Test 2: " + Str(t2\a) + " " + StrF(t2\b) + " " + Str(t2\c))
  	
  	PrintN("Storing structure in file")
  	
  	*sf\SetStructData("structure", @t1, SizeOf(Test))
  	
	  Print("Getting structure from file ")
	  
	  If *sf\GetStructData("structure", @t2, SizeOf(Test))
	  	PrintN("success")
	  	
 	  	PrintN("Test 1: " + Str(t1\a) + " " + StrF(t1\b) + " " + Str(t1\c))
	  	PrintN("Test 2: " + Str(t2\a) + " " + StrF(t2\b) + " " + Str(t2\c))
	  	
	  	t1\a = 1234
  		t1\b = 998877
  		t1\c = 654987
	  	
 	  	PrintN("Test 1: " + Str(t1\a) + " " + StrF(t1\b) + " " + Str(t1\c))
	  	PrintN("Test 2: " + Str(t2\a) + " " + StrF(t2\b) + " " + Str(t2\c))

	  Else
  	  PrintN("failed")
	  EndIf
	  	
  Else
    PrintN("failed")
  EndIf
  *sf\Destroy()
Else
  PrintN("failed")
EndIf

PrintN("Press return to exit")
Input()

; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 67
; FirstLine = 31
; Folding = -
; EnableUnicode
; EnableXP