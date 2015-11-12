;{   awdcraw.pbi
;    Version 0.1 [2015/11/12]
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

UseTIFFImageDecoder()
UseJPEGImageDecoder()

DeclareModule AWDcRaw
	Structure FlagInfo
		UseCameraWhiteBalance.b				; -w
		AverageWhiteBalance.b					; -a
		UseAverageRect.b							; -A <x y w h>
		AverageRectTop.w						
		AverageRectLeft.w						
		AverageRectWidth.w						
		AverageRectHeight.w						
		CustomWhiteBalance.b					; -r <r g b g>
		CustomWhiteBalanceR.b
		CustomWhiteBalanceG.b
		CustomWhiteBalanceB.b
		UseEmbeddedColorMatrix.b			; +M
		DisableEmbeddedColorMatrix.b	; -M
		CorrectChromaticAberration.b	; -C <r b>
		CorrectChromaticAberrationR.w
		CorrectChromaticAberrationB.w
		FixDeadPixelsByFile.s					; -P <file>
		SubtractDarkFrameFile.s				; -K <file>
		DarknessLevel.w								; -k <num>
		SaturationLevel.w							; -S <num>
		WaveletDenoiseThreshold.w			; -n <num>
		HighlightMode.b							  ; -H [0-9]  Highlight mode (0=clip, 1=unclip, 2=blend, 3+=rebuild)
		FlipImage.b										; -t [0-7]  Flip image (0=none, 3=180, 5=90CCW, 6=90CW)
		OutputColorspace.b						; -o [0-5]  Output colorspace (raw,sRGB,Adobe,Wide,ProPhoto,XYZ)
		DocumentMode.b								; -d / -D Document mode (no color, no interpolation) / Document mode without scaling (totally raw)
		NoStretchRotate.b							; -j
		NoAutoBrighten.b							; -W
		AdjustBrightness.f						; -b <num>
		CustomGammaCurve.b						; -g <p ts>
		CustomGammaCurveP.f
		CustomGammaCurveTS.f
		InterpolationQuality.b				; -q [0-3]
		HalfSizeColorImage.b					; -h
		InterpolateRGGBAs4Colors.b		; -f
		Median3x3Filter.b							; -m <num>
		Write16Bit.b									; -6
		Linear16Bit.b									; -4
		
		; -s [0..N-1] Select one raw image Or "all" from each file
	EndStructure
	
	Declare   SetExe(filename.s)
	Declare.i GetThumbnail(filename.s)
	Declare.i GetPreview(filename.s)
	Declare.i GetThumbnailData(filename.s, *bufsize)
	Declare.i GetPreviewData(filename.s, *bufsize)
	Declare.i GetImageEx(filename.s, *flags.FlagInfo)
	Declare.i GetImageDataEx(filename.s, *bufsize, *flags.FlagInfo)
EndDeclareModule

Module AWDcRaw
  EnableExplicit
  
  Global DCRawCmd.s
  
  Enumeration
  	#BlockSize = 128 * 1024	; 128 KiB block increase on allocating memory
  EndEnumeration
  
  Procedure SetExe(filename.s)
  	DCRawCmd = filename
  EndProcedure
  
  Procedure.i ExecuteDCRaw(parameters.s, *datasize)
  	Protected app.i, dsize.i, msize.i, *buf, *nbuf, bavail.i, bsize.i, err.i, bytes.i
  	
		*buf = #Null
  	app  = RunProgram(DCRawCmd, parameters, "", #PB_Program_Open | #PB_Program_Read)
  	If IsProgram(app)
			dsize = 0
			msize = 0
			err   = #False
	
		  While ProgramRunning(app)
		  	bavail = AvailableProgramOutput(app)
		  	If bavail > 0
		  		If dsize + bavail > msize
			  		bsize = #BlockSize
			  		While bsize < bavail
			  			bsize + #BlockSize
			  		Wend
			  		
			  		If *buf
		  				msize = dsize + bsize
			  			*nbuf = ReAllocateMemory(*buf, msize, #PB_Memory_NoClear)
			  			If *nbuf
			  				*buf = *nbuf
			  			Else
			  				err = #True
			  				Break
			  			EndIf
			  		Else
			  			msize = bsize
			  			*buf  = AllocateMemory(msize, #PB_Memory_NoClear)
			  			If Not *buf
			  				err = #True
			  				Break
			  			EndIf
			  		EndIf
		  		EndIf
		  		bytes = ReadProgramData(app, *buf + dsize, bavail)
		  		dsize + bytes
		  	EndIf
		  Wend
		  If ProgramExitCode(app) <> 0
		  	err = #True
		  EndIf
		  
		  CloseProgram(app)
		  
		  If err
		  	If *buf
		  		FreeMemory(*buf)
			  	*buf = #Null
		  	EndIf
		  Else
		  	PokeI(*datasize, dsize)
		  EndIf
		EndIf
		  
	  ProcedureReturn *buf
	EndProcedure
	Procedure.i GetImage(*buf, size.i)
		Protected img.i
		
		If *buf And (size > 0)
			img = CatchImage(#PB_Any, *buf, size)
		EndIf
		
		ProcedureReturn img
	EndProcedure
	Procedure.i GetThumbnailData(filename.s, *bufsize)
		ProcedureReturn ExecuteDCRaw("-e -c " + filename, *bufsize)
	EndProcedure
	Procedure.i GetThumbnail(filename.s)
		Protected *buf, bufsize.i, img.i
		
		*buf = GetThumbnailData(filename, @bufsize)
		If *buf
			img = GetImage(*buf, bufsize)
			FreeMemory(*buf)
		EndIf
		If Not IsImage(img)
			ProcedureReturn #False
		EndIf
		
		ProcedureReturn img
	EndProcedure
	Procedure.i GetPreviewData(filename.s, *bufsize)
		ProcedureReturn ExecuteDCRaw("-T -h -j -o 1 -c " + filename, *bufsize)
	EndProcedure
  Procedure.i GetPreview(filename.s)
		Protected *buf, bufsize.i, img.i
		
		*buf = GetPreviewData(filename, @bufsize)
		If *buf
			img = GetImage(*buf, bufsize)
			FreeMemory(*buf)
		EndIf
		If Not IsImage(img)
			ProcedureReturn #False
		EndIf
		
		ProcedureReturn img
	EndProcedure
	Procedure.i GetImageDataEx(filename.s, *bufsize, *flags.FlagInfo)
		Protected cmd.s
		
		cmd = ""
		With *flags
			If \UseCameraWhiteBalance : cmd + "-w " : EndIf
			EndIf
	EndStructure			
		EndWith
		cmd + " -T " + filename
		
		ProcedureReturn ExecuteDCRaw(cmd, *bufsize)
	EndProcedure
	Procedure.i GetImageEx(filename.s, *flags.FlagInfo)
		Protected *buf, bufsize.i, img.i
		
		*buf = GetImageDataEx(filename, @bufsize, flags)
		If *buf
			img = GetImage(*buf, bufsize)
			FreeMemory(*buf)
		EndIf
		If Not IsImage(img)
			ProcedureReturn #False
		EndIf
		
		ProcedureReturn img
	EndProcedure
  
EndModule

; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 196
; FirstLine = 58
; Folding = PA0
; EnableUnicode
; EnableXP