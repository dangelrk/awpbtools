;{   awffmpeg.pbi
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

UsePNGImageDecoder()

XIncludeFile "awsupport.pbi"

DeclareModule AWFFProbe
  Structure StreamData
  	Map value.s()
  EndStructure
  
  Declare   SetExe(filename.s)
	Declare.s GetStreamData(filename.s)
	Declare		GetStreamMaps(filename.s, List streams.StreamData())
	Declare   ClearStreamMaps(List streams.StreamData())
	Declare.i GetVideoFrameCount(List streams.StreamData())
	Declare.d GetVideoFrameRate(List streams.StreamData())
EndDeclareModule

Module AWFFProbe
  EnableExplicit
    
  Global FFProbeCmd.s
  
  Procedure SetExe(filename.s)
  	FFProbeCmd = filename
  EndProcedure
  
  Procedure.s ExecuteFFProbe(parameters.s)
  	Protected app.i, res.s, err.i
  	
  	err = 0
  	app = RunProgram(FFProbeCmd, parameters, "", #PB_Program_Open | #PB_Program_Read | #PB_Program_Error)
  	If IsProgram(app)
  		While ProgramRunning(app)
  			If AvailableProgramOutput(app)
  				res + ReadProgramString(app) + Chr(10)
  			EndIf
	    Wend
	    res + Chr(10)
	    err = ProgramExitCode(app)
	    CloseProgram(app)
  	EndIf
  	
  	If Not err
  		ProcedureReturn res
  	EndIf
  	
  	ProcedureReturn ""
  EndProcedure
  Procedure   ClearStreamMaps(List streams.StreamData())
  	ForEach streams()
			ClearMap(streams()\value())
		Next
		ClearList(streams())
	EndProcedure	
  Procedure.s GetStreamData(filename.s)
  	ProcedureReturn ExecuteFFProbe("-show_streams -i " + Chr(34) + filename + Chr(34))
  EndProcedure
  Procedure   GetStreams(filename.s, List streams.s())  	
  	Protected p.i, info.s, sstart.i, send.i, lines.s
  	
  	ClearList(streams())
  	
  	info   = GetStreamData(filename)
  	sstart = 0
  	send   = 1
  	Repeat
  		sstart = FindString(info, "[STREAM]", send)
  		If sstart
  			send = FindString(info, "[/STREAM]", sstart)
  			If send
  				lines = Mid(info, sstart + 9, send - sstart - 10)
  				If lines <> ""
  					AddElement(streams())
  					streams() = lines
  				EndIf
  			EndIf
  		EndIf
  	Until Not sstart Or Not send
  	
  		
	EndProcedure  
	Procedure		MapifyStream(stream.s, Map info.s())
		Protected np.i, l.s, p.i
		ClearMap(info())
		
		np = 1
		While np <> -1
			l = LCase(AWSupport::GetLine(stream, np, @np))
			p = FindString(l, "=")
			If p
				info(Left(l, p - 1)) = Mid(l, p + 1)
			EndIf
		Wend
	EndProcedure
	Procedure   GetStreamMaps(filename.s, List streams.StreamData())
		Protected info.s
		Protected NewList slist.s()
		
		ClearStreamMaps(streams())
		
		GetStreams(filename, slist())
		ForEach slist()
			AddElement(streams())
			MapifyStream(slist(), streams()\value())
		Next
	EndProcedure	
	Procedure.i GetVideoFrameCount(List streams.StreamData())
  	Protected frames.i
  	
  	frames = 0
  	ForEach streams()
  		If streams()\value("codec_type") = "video"
  			frames = Val(streams()\value("nb_frames"))
  			Break
  		EndIf
  	Next
  	
  	ProcedureReturn frames
  EndProcedure
	Procedure.d GetVideoFrameRate(List streams.StreamData())
  	Protected framerate.d, l.s, r.s, fc.s, p.i
  	
  	framerate = 0
  	ForEach streams()
  		If streams()\value("codec_type") = "video"
  			fc = streams()\value("avg_frame_rate")
  			If fc <> "n/a"
  				p = FindString(fc, "/")
  				If p
  					l = Left(fc, p - 1)
  					r = Mid(fc, p + 1)
  					framerate = ValD(l) / ValD(r)
  					Break
  				Else
  					framerate = ValD(fc)
  					Break
  				EndIf
  			EndIf
  		EndIf
  	Next
  	
  	ProcedureReturn framerate
  EndProcedure
	
EndModule

; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 161
; FirstLine = 46
; Folding = rA-
; EnableUnicode
; EnableXP