;{	 locale_demo.pb
;    Version 0.3 [2014/11/25]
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
  #Use_AWLocale = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

OpenConsole()

PrintN("AWPB-Tools Locale-Demo")
PrintN("")

Macro LNG(K,D)
  AWLocale::Text(K,D)
EndMacro

If AWLocale::LoadCatalog("locale_demo.lng", #PB_Ascii)
  PrintN("Katalog erfolgreich geladen")
Else
  PrintN("Katalog nicht geladen")
EndIf

PrintN("Eintrag für 'abcd': " + LNG("abcd", "nicht vorhanden"))
PrintN("Eintrag für 'defg': " + LNG("defg", "nicht vorhanden"))
PrintN("Eintrag für 'hijk': " + LNG("hijk", "nicht vorhanden"))
  
PrintN("Press return to exit")
Input()


