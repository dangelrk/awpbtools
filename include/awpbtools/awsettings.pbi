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
		OpenSettingsFile.i (filename.s)
		Close							 ()
		Flush						   ()
    
  EndInterface
  
  Declare.i New()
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
	  	ByteValue.b
	  	WordValue.w
	  	LongValue.l
	  	QuadValue.q
	  	FloatValue.f
	  	DoubleValue.d
	  EndStructureUnion
	EndStructure
	Structure sSection
		Map items.sItem()
	EndStructure
	Structure sSettings
    *vt.Settings
    
    flushed.i
    section.s
    mFile.i
    Map sections.sSection()
  EndStructure
  
  Procedure.i New()
    Protected *this.sSettings
  
    *this = AllocateStructure(sSettings)
    If *this
      *this\vt      = ?Settings_VT
      *this\section = "default"
     	*this\flushed = #True
     	*this\mFile   = #Null
     	
	    ProcedureReturn *this
    EndIf
  
    ProcedureReturn #Null
  EndProcedure
  
  Procedure   Settings_Destroy(*this.sSettings)
    FreeStructure(*this)
  EndProcedure
  Procedure   Settings_SetDefaultSection(*this.sSettings)
  	*this\section = "default"
  EndProcedure
  Procedure   Settings_SetSection(*this.sSettings, section.s)
  	*this\section = section
  EndProcedure
  Procedure   Settings_SetByte(*this.sSettings, key.s, value.b)
  	With *this\sections(*this\section)\items(key)
  		\ByteValue = value
  		\type      = #IT_Byte
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetWord(*this.sSettings, key.s, value.w)
  	With *this\sections(*this\section)\items(key)
  		\WordValue = value
  		\type      = #IT_Word
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetLong(*this.sSettings, key.s, value.l)
  	With *this\sections(*this\section)\items(key)
  		\LongValue = value
  		\type      = #IT_Long
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetQuad(*this.sSettings, key.s, value.q)
  	With *this\sections(*this\section)\items(key)
  		\QuadValue = value
  		\type      = #IT_Quad
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetFloat(*this.sSettings, key.s, value.f)
  	With *this\sections(*this\section)\items(key)
  		\FloatValue = value
  		\type       = #IT_Float
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetDouble(*this.sSettings, key.s, value.d)
  	With *this\sections(*this\section)\items(key)
  		\DoubleValue = value
  		\type        = #IT_Double
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetString(*this.sSettings, key.s, value.s)
  	With *this\sections(*this\section)\items(key)
  		\StringValue = value
  		\type        = #IT_String
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetBool(*this.sSettings, key.s, value.i)
  	With *this\sections(*this\section)\items(key)
  		\BoolValue = value
  		\type      = #IT_Bool
  	EndWith  	
  	*this\flushed = #False
  EndProcedure
  Procedure   Settings_SetBinary(*this.sSettings, key.s, *value, length.i)
  	With *this\sections(*this\section)\items(key)
  		\StringValue = AWCode::EncodeBase64BinToStr(*value, length, #PB_Any)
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
  Procedure.i Settings_OpenSettingsFile(*this.sSettings, filename.s)
  	*this\mFile = OpenFile(#PB_Any, filename, #PB_UTF8) 
  	If IsFile(*this\mFile)
  		ProcedureReturn #True
  	EndIf
  	ProcedureReturn #False  	
  EndProcedure
  Procedure   Settings_Flush(*this.sSettings)
  	If Not *this\flushed
  		If IsFile(*this\mFile)
		  	ResetMap(*this\sections())
		  	While NextMapElement(*this\sections())
		  		ResetMap(*this\sections()\items())
		  		While NextMapElement(*this\sections()\items())
		  			
		  			
		  		Wend	  		
				Wend
  		EndIf
  		*this\flushed = #True
  	EndIf
  EndProcedure
  Procedure   Settings_Close(*this.sSettings)
  	Settings_Flush(*this)
  	
  	If IsFile(*this\mFile)
  		CloseFile(*this\mFile)
  	EndIf
  	
  	ResetMap(*this\sections())
		While NextMapElement(*this\sections())
			ClearMap(*this\sections()\items())
		Wend
		ClearMap(*this\sections())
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
			Data.i @Settings_OpenSettingsFile()
			Data.i @Settings_Close()
			Data.i @Settings_Flush()
      
      
    EndDataSection
EndModule

; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 314
; FirstLine = 72
; Folding = HAAAA0
; EnableUnicode
; EnableXP