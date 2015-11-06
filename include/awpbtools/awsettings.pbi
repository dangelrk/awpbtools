;{   awsettings.pbi
;    Version 0.1 [2015/10/30]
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

XIncludeFile "awcode.pbi"

DeclareModule AWSettings
  Interface Settings
  	Destroy  		 			 ()
  	SetSection	 			 (section.s)
		SetDefaultSection	 ()
    SetByte		 	 			 (key.s, value.b)
    SetWord		 	 			 (key.s, value.w)
    SetLong		 	 			 (key.s, value.l)
    SetQuad		 				 (key.s, value.q)
    SetFloat	 	 			 (key.s, value.f)
    SetDouble	 	 			 (key.s, value.d)
    SetString	 	 			 (key.s, value.s)
    SetBool		 	 			 (key.s, value.i)
    SetBinary		 			 (key.s, *value, length.i)
    GetByte.b		 			 (key.s, def.b)
    GetWord.w		 			 (key.s, def.w)
    GetLong.l		 			 (key.s, def.l)
    GetQuad.q		 			 (key.s, def.q)
    GetFloat.f	 			 (key.s, def.f)
    GetDouble.d	 			 (key.s, def.d)
    GetString.s	 			 (key.s, def.s)
    GetBool.i		 			 (key.s, def.i)
    GetBinary.i	 			 (key.s)
		Open.i						 ()
		Close							 ()
		Write.i					   ()
    
  EndInterface
  
  Declare.i New(filename.s)
EndDeclareModule

Module AWSettings
  EnableExplicit
  
  Enumeration
  	#IT_Byte
  	#IT_Word
  	#IT_Long
  	#IT_Quad
  	#IT_Float
  	#IT_Double
  	#IT_Bin
  	#IT_String
  	#IT_Bool
  	#IT_Null
  EndEnumeration
  	
  Structure sItem
  	type.i
  	StringValue.s
  	StructureUnion
  		BoolValue.i
	  	WordValue.w
	  	LongValue.l
	  	QuadValue.q
	  	FloatValue.f
	  	DoubleValue.d
	  	ByteValue.b
	  EndStructureUnion
	EndStructure
	Structure sSection
		Map items.sItem()
	EndStructure
	Structure sSettings
    *vt.Settings
    
    Map sections.sSection()
    
    flushed.i
    section.s
    mFile.i
    mFilename.s
    mErrorLine.i
  EndStructure
 
  Declare Settings_SetSection(*this.sSettings, section.s)
  Declare Settings_SetByte(*this.sSettings, key.s, value.b)
  Declare Settings_SetWord(*this.sSettings, key.s, value.w)
  Declare Settings_SetLong(*this.sSettings, key.s, value.l)
  Declare Settings_SetQuad(*this.sSettings, key.s, value.q)
  Declare Settings_SetFloat(*this.sSettings, key.s, value.f)
  Declare Settings_SetDouble(*this.sSettings, key.s, value.d)
  Declare Settings_SetString(*this.sSettings, key.s, value.s)
  Declare Settings_SetBool(*this.sSettings, key.s, value.i)
  
  Procedure.i New(filename.s)
    Protected *this.sSettings
    
    If filename = "" : ProcedureReturn #Null : EndIf
    
    *this = AllocateStructure(sSettings)
    If *this
      *this\vt        = ?Settings_VT
     	*this\flushed 	= #True
     	*this\mFile   	= #Null
     	*this\mFilename = filename
     	Settings_SetSection(*this, "default")
     	
	    ProcedureReturn *this
    EndIf
  
    ProcedureReturn #Null
  EndProcedure
  
  Procedure   Clear(*this.sSettings)
  	ResetMap(*this\sections())
		While NextMapElement(*this\sections())
			ClearMap(*this\sections()\items())
		Wend
		ClearMap(*this\sections())  	
  EndProcedure
  Procedure.i ParseFile(*this.sSettings)
  	Protected row.s, p.i, section.s, key.s, value.s, type.s, rownum.i
  	
  	Clear(*this)
  	*this\mErrorLine = 0
  	rownum           = 0
  	While Not Eof(*this\mFile)
  		row    = Trim(ReadString(*this\mFile, #PB_UTF8))
  		rownum + 1
  		If row = ""
  			; nothing, empty line
  		ElseIf Left(row, 1) = "["
  			p = FindString(row, "]", 2)
  			If Not p
  				*this\mErrorLine = rownum
  				ProcedureReturn #False
  			EndIf
 				section = Mid(row, 2, p - 2)
 				Settings_SetSection(*this, section)
  		ElseIf Left(row, 4) = ";-%%"
  			p = FindString(row, "%%", 5)
  			If Not p
  				*this\mErrorLine = rownum
  				ProcedureReturn #False
  			EndIf
 				type = Mid(row, 5, p - 5)
  		ElseIf Left(row, 1) = ";"
  			; nothing, comment
  		Else
  			p = 2
  			Repeat
  				p = FindString(row, "=", p)
  				If Not p 
	  				*this\mErrorLine = rownum
	  				ProcedureReturn #False
	  				EndIf
  			Until Mid(row, p - 1, 1) <> "\"		;- TODO : does fail on \\=
  			key   = Trim(Left(row, p - 1))
  			value = Trim(Mid(row, p+1))				;- ToDo check for CRLF/CR/LF at lines end, or use support's TrimWS
  			
  			If type = "BOOL"
  				Settings_SetBool(*this, key, Bool(Val(value) <> 0))
  			ElseIf type ="BYTE"
  				Settings_SetByte(*this, key, Val(value))
  			ElseIf type ="WORD"
  				Settings_SetWord(*this, key, Val(value))
  			ElseIf type ="LONG"
  				Settings_SetLong(*this, key, Val(value))
  			ElseIf type ="QUAD"
  				Settings_SetQuad(*this, key, Val(value))
  			ElseIf type ="FLOAT"
  				Settings_SetFloat(*this, key, ValF(value))
  			ElseIf type ="DOUBLE"
  				Settings_SetDouble(*this, key, ValD(value))
  			ElseIf type ="STRING"
  				Settings_SetString(*this, key, value)
  			ElseIf type ="BIN"
			  	AddMapElement(*this\sections()\items(), key)
			  	With *this\sections()\items()
			  		\StringValue = value
			  		\type        = #IT_Bin
			  	EndWith
			  	*this\flushed = #False
			  Else
  				Settings_SetString(*this, key, value)
				EndIf
  		EndIf
  	wend
  	
  	ProcedureReturn #True
  EndProcedure

  Procedure   Settings_SetDefaultSection(*this.sSettings)
  	Settings_SetSection(*this, "default")
  EndProcedure
  Procedure   Settings_SetSection(*this.sSettings, section.s)
  	*this\section = section
  	AddMapElement(*this\sections(), *this\section)
  EndProcedure  
  Procedure   Settings_SetByte(*this.sSettings, key.s, value.b)
  	AddMapElement(*this\sections()\items(), key)
  	With *this\sections()\items()
  		\ByteValue = value
  		\type      = #IT_Byte
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetWord(*this.sSettings, key.s, value.w)
  	AddMapElement(*this\sections()\items(), key)
  	With *this\sections()\items()
  		\WordValue = value
  		\type      = #IT_Word
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetLong(*this.sSettings, key.s, value.l)
  	AddMapElement(*this\sections()\items(), key)
  	With *this\sections()\items()
  		\LongValue = value
  		\type      = #IT_Long
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetQuad(*this.sSettings, key.s, value.q)
  	AddMapElement(*this\sections()\items(), key)
  	With *this\sections()\items()
  		\QuadValue = value
  		\type      = #IT_Quad
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetFloat(*this.sSettings, key.s, value.f)
  	AddMapElement(*this\sections()\items(), key)
  	With *this\sections()\items()
  		\FloatValue = value
  		\type       = #IT_Float
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetDouble(*this.sSettings, key.s, value.d)
  	AddMapElement(*this\sections()\items(), key)
  	With *this\sections()\items()
  		\DoubleValue = value
  		\type        = #IT_Double
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetString(*this.sSettings, key.s, value.s)
  	AddMapElement(*this\sections()\items(), key)
  	With *this\sections()\items()
  		\StringValue = value
  		\type        = #IT_String
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetBool(*this.sSettings, key.s, value.i)
  	AddMapElement(*this\sections()\items(), key)
  	With *this\sections()\items()
  		\BoolValue = value
  		\type      = #IT_Bool
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetBinary(*this.sSettings, key.s, *value, length.i)
  	AddMapElement(*this\sections()\items(), key)
  	With *this\sections()\items()
  		\StringValue = AWCode::EncodeBase64BinToStr(*value, length, #PB_Any)
  		\StringValue = Left(\StringValue, Len(\StringValue) - 2)
  		\type        = #IT_Bin
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure.b Settings_GetByte(*this.sSettings, key.s, def.b)
  	If FindMapElement(*this\sections(), *this\section)
  		If FindMapElement(*this\sections(*this\section)\items(), key)
		  	With *this\sections(*this\section)\items(key)
		  		If \type = #IT_Byte
		  			ProcedureReturn \ByteValue
		  		EndIf
		  	EndWith
		  EndIf	
		EndIf	
		
		ProcedureReturn def
  EndProcedure
  Procedure.w Settings_GetWord(*this.sSettings, key.s, def.w)
  	If FindMapElement(*this\sections(), *this\section)
  		If FindMapElement(*this\sections(*this\section)\items(), key)
		  	With *this\sections(*this\section)\items(key)
		  		If \type = #IT_Word
		  			ProcedureReturn \WordValue
		  		EndIf
		  	EndWith
		  EndIf	
		EndIf	
		
		ProcedureReturn def
  EndProcedure
  Procedure.l Settings_GetLong(*this.sSettings, key.s, def.l)
  	If FindMapElement(*this\sections(), *this\section)
  		If FindMapElement(*this\sections(*this\section)\items(), key)
		  	With *this\sections(*this\section)\items(key)
		  		If \type = #IT_Long
		  			ProcedureReturn \LongValue
		  		EndIf
		  	EndWith
		  EndIf	
		EndIf	

		ProcedureReturn def
  EndProcedure
  Procedure.q Settings_GetQuad(*this.sSettings, key.s, def.q)
  	If FindMapElement(*this\sections(), *this\section)
  		If FindMapElement(*this\sections(*this\section)\items(), key)
		  	With *this\sections(*this\section)\items(key)
		  		If \type = #IT_Quad
		  			ProcedureReturn \QuadValue
		  		EndIf
		  	EndWith
		  EndIf	
		EndIf	
		
		ProcedureReturn def
  EndProcedure
  Procedure.f Settings_GetFloat(*this.sSettings, key.s, def.f)
  	If FindMapElement(*this\sections(), *this\section)
  		If FindMapElement(*this\sections(*this\section)\items(), key)
		  	With *this\sections(*this\section)\items(key)
		  		If \type = #IT_Float
		  			ProcedureReturn \FloatValue
		  		EndIf
		  	EndWith
		  EndIf	
		EndIf	
		
		ProcedureReturn def
  EndProcedure
  Procedure.d Settings_GetDouble(*this.sSettings, key.s, def.d)
  	If FindMapElement(*this\sections(), *this\section)
  		If FindMapElement(*this\sections(*this\section)\items(), key)
		  	With *this\sections(*this\section)\items(key)
		  		If \type = #IT_Double
		  			ProcedureReturn \DoubleValue
		  		EndIf
		  	EndWith
		  EndIf	
		EndIf	
		
		ProcedureReturn def
  EndProcedure
  Procedure.s Settings_GetString(*this.sSettings, key.s, def.s)
  	If FindMapElement(*this\sections(), *this\section)
  		If FindMapElement(*this\sections(*this\section)\items(), key)
		  	With *this\sections(*this\section)\items(key)
		  		If \type = #IT_String
		  			ProcedureReturn \StringValue
		  		EndIf
		  	EndWith
		  EndIf	
		EndIf	
		
		ProcedureReturn def
  EndProcedure
  Procedure.i Settings_GetBool(*this.sSettings, key.s, def.i)
  	If FindMapElement(*this\sections(), *this\section)
  		If FindMapElement(*this\sections(*this\section)\items(), key)
		  	With *this\sections(*this\section)\items(key)
		  		If \type = #IT_Bool
		  			ProcedureReturn \BoolValue
		  		EndIf
		  	EndWith
		  EndIf	
		EndIf	
		
		ProcedureReturn def
  EndProcedure
  Procedure.i Settings_GetBinary(*this.sSettings, key.s, *binlen)
  	If FindMapElement(*this\sections(), *this\section)
  		If FindMapElement(*this\sections(*this\section)\items(), key)
		  	With *this\sections(*this\section)\items(key)
		  		If \type = #IT_Bin
		  			ProcedureReturn AWCode::DecodeBase64StrToBin(\StringValue, *binlen)
		  		EndIf
		  	EndWith
		  EndIf	
		EndIf	
		
		ProcedureReturn #Null
  EndProcedure
  Procedure.i Settings_Open(*this.sSettings)
  	*this\mFile = OpenFile(#PB_Any, *this\mFilename, #PB_UTF8) 
  	If IsFile(*this\mFile)
  		ProcedureReturn ParseFile(*this)
  	EndIf
  	ProcedureReturn #False  	
  EndProcedure
  Procedure.i Settings_Write(*this.sSettings)
  	Protected type.s, value.s, key.s, entry.s
  	
  	If Not *this\flushed
  		If IsFile(*this\mFile)
  			FileSeek(*this\mFile, 0, #PB_Absolute)
  			TruncateFile(*this\mFile)
				PushMapPosition(*this\sections())
				ForEach  *this\sections()
		  		WriteStringN(*this\mFile, "[" + MapKey(*this\sections()) + "]", #PB_UTF8)
	  		
		  		ForEach *this\sections()\items()
		  			key = MapKey(*this\sections()\items())
		  			With *this\sections()\items()
			  			Select \type
			  				Case #IT_Byte
			  					type  = "BYTE"
			  					value = Str(\ByteValue)
			  				Case #IT_Word		
			  					type  = "WORD"
			  					value = Str(\WordValue)
			  				Case #IT_Long		
			  					type  = "LONG"
			  					value = Str(\LongValue) 
						  	Case #IT_Quad		
						  		type  = "QUAD"
						  		value = Str(\QuadValue)
						  	Case #IT_Float		
						  		type  = "FLOAT"
						  		value = StrF(\FloatValue)
						  	Case #IT_Double	
						  		type  = "DOUBLE"
						  		value = StrD(\DoubleValue)
						  	Case #IT_Bin	
						  		type  = "BIN"
						  		value = \StringValue
						  	Case #IT_String
						  		type = "STRING"
						  		value = \StringValue
						  	Case #IT_Bool	
						  		type = "BOOL"
						  		value = Str(\BoolValue)
						  	Default
						  		type  = "NULL"
						  		value = ""
						  EndSelect
						EndWith
						key   = ReplaceString(key, "\", "\\")
						key   = ReplaceString(key, Chr(10), "\n")
						key   = ReplaceString(key, Chr(13), "\r")					
						key   = ReplaceString(key, ";", "\;")
						key   = ReplaceString(key, "=", "\=")
						value = ReplaceString(value, "\", "\\")					
						value = ReplaceString(value, Chr(10), "\n")
						value = ReplaceString(value, Chr(13), "\r")			
						entry = ";-%%" + type + "%%" + Chr(10) + key + " = " + value + Chr(10)
						WriteString(*this\mFile, entry, #PB_UTF8)
		  		Next
				Next
				PopMapPosition(*this\sections())
			EndIf
			*this\flushed = Bool(FlushFileBuffers(*this\mFile) <> 0)  		 
		EndIf
		ProcedureReturn *this\flushed
  EndProcedure
  Procedure   Settings_Close(*this.sSettings)
  	Settings_Write(*this)
  	
  	If IsFile(*this\mFile)
  		CloseFile(*this\mFile)
  	EndIf
  	
  	Clear(*this)
  EndProcedure
  Procedure   Settings_Destroy(*this.sSettings)
  	Settings_Close(*this)
  	FreeStructure(*this)
  EndProcedure

  DataSection
    Settings_VT:
      Data.i @Settings_Destroy()
      Data.i @Settings_SetSection()
			Data.i @Settings_SetDefaultSection()
      Data.i @Settings_SetByte()
      Data.i @Settings_SetWord()
      Data.i @Settings_SetLong()
      Data.i @Settings_SetQuad()
      Data.i @Settings_SetFloat()
      Data.i @Settings_SetDouble()
      Data.i @Settings_SetString()
      Data.i @Settings_SetBool()
      Data.i @Settings_SetBinary()
      Data.i @Settings_GetByte()
      Data.i @Settings_GetWord()
      Data.i @Settings_GetLong()
      Data.i @Settings_GetQuad()
      Data.i @Settings_GetFloat()
      Data.i @Settings_GetDouble()
      Data.i @Settings_GetString()
      Data.i @Settings_GetBool()
      Data.i @Settings_GetBinary()
			Data.i @Settings_Open()
			Data.i @Settings_Close()
			Data.i @Settings_Write()
            
    EndDataSection
EndModule

; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 201
; FirstLine = 131
; Folding = 4JAAAy
; EnableUnicode
; EnableXP
; DisableDebugger