;{   ffprobe_demo2.pb
;    Version 0.1 [2015/11/16]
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
	#Use_AWFFProbe = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

Define ffprobeexe.s, file.s, i.i
NewList streams.AWFFProbe::StreamData()

ffprobeexe = "C:\Users\ils\Desktop\Dev\empis\Collector\bin\ffmpeg\x64\ffprobe.exe"
file       = "C:\Users\ils\Desktop\Dev\empis\Collector\data\check\tutorial-videofile-36752.mp4"

OpenConsole()

PrintN("AWPBTools::FFProbe Demo 2")

AWFFProbe::SetExe(ffprobeexe)

Print("Getting stream data ... ")
AWFFProbe::GetStreamMaps(file, streams())
If ListSize(streams())
	PrintN("success")
	i = 1
	ForEach streams()
		PrintN("Stream " + Str(i))
		ForEach streams()\value()
			PrintN(MapKey(streams()\value()) + " - " + streams()\value())
		Next
		i + 1
	Next
	
	
Else
	PrintN("failure")
EndIf

PrintN("Press return to exit")
Input()

CloseConsole()

; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 35
; Folding = -
; EnableUnicode
; EnableXP