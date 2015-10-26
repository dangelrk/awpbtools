;{ 	 gpg_demo.pb
;	 	 Version 0.3 [2014/11/25]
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

EnableExplicit

DeclareModule AWPBTools_Settings
  #Use_AWGnuPG = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

Define GnuPGCmd.s
  
GnuPGCmd = AWGnuPG::SelectGPGRequester()

If GnuPGCmd
  MessageRequester("GnuPG Version", AWGnuPG::GetVersion(GnuPGCmd))
  MessageRequester("Available selected Receipients", AWGnuPG::GetAvailableMailAdresses(GnuPGCmd))
EndIf



; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; Folding = -
; EnableUnicode
; EnableXP