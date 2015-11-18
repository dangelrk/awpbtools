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

XIncludeFile "awsupport.pbi"
XIncludeFile "awffprobe.pbi"

DeclareModule AWFFMpeg
	Declare   SetExe(ffmpeg.s, ffprobe.s)
	Declare.i GenerateThumbnails(filename.s, imgcount.i, imgwidth.i, imgheight.i, folder.s, basename.s)
  Declare.i GenerateThumbnailsTiled(filename.s, imgcount.i, imgwidth.i, imgheight.i, tilex.i, tiley.i, folder.s, basename.s)
  Declare.i GenerateThumbnailsTiledFill(filename.s, tilewidth.i, tileheight.i, tilex.i, tiley.i, tilecount.i, folder.s, basename.s)
EndDeclareModule

Module AWFFMpeg
  EnableExplicit
  
  Global FFMpegCmd.s
  
  Procedure SetExe(ffmpeg.s, ffprobe.s)
  	FFMpegCmd = ffmpeg
  	AWFFProbe::SetExe(ffprobe)
  EndProcedure
  
	Procedure.i ExecuteFFMpeg(parameters.s, *errorcode)
  	Protected app.i, err.i, el.s
  	
  	app  = RunProgram(FFMpegCmd, parameters, "", #PB_Program_Open | #PB_Program_Error)
  	If IsProgram(app)
  		While ProgramRunning(app)
  			If WaitProgram(app, 1000)
  				Break
  			EndIf
  		Wend
  		err = ProgramExitCode(app)
	    PokeI(*errorcode, err)
	    CloseProgram(app)
	    
	    If Not err
	    	ProcedureReturn #True
	    EndIf
  	EndIf
  	
  	ProcedureReturn #False
  EndProcedure
  
  Procedure.i GenerateThumbnailsTiled(filename.s, imgcount.i, imgwidth.i, imgheight.i, tilex.i, tiley.i, folder.s, basename.s)
  	Protected target.s, cmd.s, frames.i, err.i
  	Protected NewList streams.AWFFProbe::StreamData()

  	AWFFProbe::GetStreamMaps(filename, streams())
  	frames = AWFFProbe::GetVideoFrameCount(streams())
  	If frames
  		target = AWSupport::CombinePath(folder, basename + ".jpg")
  		cmd    = "-i " + Chr(34) + filename + Chr(34)
  		cmd    + " -vsync 0 -vf "
  		cmd    + Chr(34) + "select='not(mod(n,floor(" + Str(frames) + "/" + Str(imgcount - 1) + ")))',scale=" + Str(imgwidth) + ":" + Str(imgheight) + ",tile=" + Str(tilex) + "x" + Str(tiley) + Chr(34)
  		cmd    + " " + Chr(34) + target + Chr(34)
  		
  		If ExecuteFFMpeg(cmd, @err)
  			ProcedureReturn #True
  		EndIf
  	EndIf
  	
  	ProcedureReturn #False
  EndProcedure
  Procedure.i GenerateThumbnailsTiledFill(filename.s, tilewidth.i, tileheight.i, tilex.i, tiley.i, tilecount.i, folder.s, basename.s)
  	ProcedureReturn GenerateThumbnailsTiled(filename, tilex * tiley * tilecount, tilewidth, tileheight, tilex, tiley, folder, basename)
  EndProcedure
  Procedure.i GenerateThumbnails(filename.s, imgcount.i, imgwidth.i, imgheight.i, folder.s, basename.s)
  	ProcedureReturn GenerateThumbnailsTiled(filename, imgcount, imgwidth, imgheight, 1, 1, folder, basename)
  EndProcedure
  
EndModule

; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 48
; FirstLine = 15
; Folding = f9
; EnableUnicode
; EnableXP