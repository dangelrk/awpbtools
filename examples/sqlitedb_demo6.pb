;{   sqlitedb_demo6.pb
;    Version 0.2 [2014/08/12]
;    Copyright (C) 2012-14 Ronny Krueger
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
  #Use_AWSQLiteDB = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

Define *db.AWSQLiteDB::SQLiteDB, a.i

OpenConsole()
PrintN("AWPB_SQLiteDB Demo 6")
PrintN("SQLite-Lib Version: " + AWSQLiteDB::SQLiteLibVersion())
PrintN("")
Print("Creating SQLiteDB Object ... ")
*db = AWSQLiteDB::New()
If *db
	PrintN("success")
	Print("Loading database from file ... ")
		
	If *db\LoadMemoryDB("test56.db") = 0
		PrintN("success")
		Print("Show Table content ... ")
		If *db\Query("SELECT * FROM tabelle1")
			PrintN("ok")
			For a = 1 To *db\Columns()
				PrintN("Column " + Str(a) + " Name: " + *db\ColumnName(a-1))
			Next a
			PrintN("Content:")
			a = 1
			While *db\NextRow()
				PrintN("(" + Str(a) + ") Name: " + *db\GetString(0) + " - Age: " + Str(*db\GetLong(1)))
				a + 1
			Wend
		Else
			PrintN("failed")
		EndIf
		
		*db\CloseDB()
	Else
		PrintN("Failed")
	EndIf
	*db\Destroy()
Else
	PrintN("Failed")
EndIf

PrintN("Press Enter to exit")
Input()
CloseConsole()
End


; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 34
; FirstLine = 21
; Folding = -
; EnableUnicode
; EnableXP