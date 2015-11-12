;{	 settings_demo2.pb
;	   Version 0.1 [2015/11/09]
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

PrintN("AWPB-Tools Settings-Demo 2")
PrintN("")

Define *sf.AWSettings::Settings
NewList sections.s()
NewList keys.s()

Print("Allocating Settings ... ")
*sf = AWSettings::New()
If *sf
  PrintN("success")
  Print("Opening file ... ")
  If *sf\Open("settingsdata.ini")
    PrintN("success")
    PrintN("Sections / Keys:")
    *sf\GetSections(sections())
    
    ForEach sections()
    	*sf\SetSection(sections())
    	*sf\GetKeys(keys())
    	PrintN("[" + sections() + "]")
    	ForEach keys()
	    	PrintN(keys() + " = " + *sf\GetString(keys(), "NOT SET"))
	    Next
    Next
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
; CursorPosition = 37
; FirstLine = 14
; Folding = -
; EnableUnicode
; EnableThread
; EnableXP
; CPU = 1
; EnablePurifier