;{   sqlitedb_demo7.pb
;    Version 0.1 [2014/11/06]
;    Copyright (C) 2014 Ronny Krueger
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
;}    along with AWPB-Tools.  If not, see <http://www.gnu.org/licenses/>.

EnableExplicit

DeclareModule AWPBTools_Settings
  #Use_AWSQLiteDB = 1
  #Enable_DynamicSQLite3Lib = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

Define *db.AWSQLiteDB::SQLiteDB, a.i, *stmt.AWSqlStatement::SQLStatement
Define blobdata1.s, blobdata2.s, blobdata3.s, blobdata4.s
Define *blobdata, id.i

blobdata1 = "Dies ist ein BLOB!"
blobdata2 = "Dies ist ein anderer BLOB!"
blobdata3 = "Dies ist noch ein BLOB. Strings are used beacause of simple result checking."
blobdata4 = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ‰ˆ¸ƒ÷‹ﬂ1234567890"

OpenConsole()
PrintN("AWPB_SQLiteDB Demo 7 - BLOB")
If AWSQliteDB::SQLiteAvailable()
  PrintN("SQLite3-Library is available")
  PrintN("SQLite-Version: " + AWSQLiteDB::SQLiteLibVersion())
  Print("Creating SQLiteDB Object ... ")
  *db = AWSQLiteDB::New()
  If *db
  	PrintN("success")
  	Print("Opening database file ... ")
  	If *db\OpenDB("test7.db", "", "")
  		PrintN("success")
  		Print("Removing table 'tabelle1' if existing ... ")
  		If *db\TableExists("tabelle1")
  			If *db\Update("DROP TABLE tabelle1")
  				PrintN("success")
  			Else
  				PrintN("failed")
  			EndIf			
  		Else
    		PrintN("skipped")
  		EndIf
  		Print("Creating table 'tabelle1' ... ")
  		If *db\Update("CREATE TABLE tabelle1 (id INT, val BLOB)")
  			PrintN("success")
  		Else
  			PrintN("failed")
  		EndIf			
  		
  		Print("Preparing SQLStatement ... ")
  		*stmt = *db\PrepareStatement("INSERT INTO tabelle1 VALUES (?,?)")
  		If *stmt
  			PrintN("ok")			
  			Print("Insert some data into table ... ")
  			If *db\BeginBatch()
  				*stmt\BindLong(1, 1)
  				*stmt\BindBLOB(2, @blobdata1, StringByteLength(blobdata1) + 2)
  				*db\Batch(*stmt\GetSQL())
  				
  				*stmt\BindLong(1, 2)
  				*stmt\BindBLOB(2, @blobdata2, StringByteLength(blobdata2) + 2)
  				*db\Batch(*stmt\GetSQL())
  				
  				*stmt\BindLong(1, 3)
  				*stmt\BindBLOB(2, @blobdata3, StringByteLength(blobdata3) + 2)
  				*db\Batch(*stmt\GetSQL())
  								
  			  *stmt\BindLong(1, 4)
  				*stmt\BindBLOB(2, @blobdata4, StringByteLength(blobdata4) + 2)
  				*db\Batch(*stmt\GetSQL())
  
  				If *db\EndBatch(#True)
  					PrintN("done")
  				Else
  					PrintN("failed")
  				EndIf				
  			Else
  				PrintN("failed")
  			EndIf
  			*stmt\Destroy()
  		Else
  			PrintN("failed")
  		EndIf
  		
  		Print("Show Table content ... ")
  		If *db\Query("SELECT * FROM tabelle1")
  			PrintN("ok")
  			For a = 1 To *db\Columns()
  				PrintN("Column " + Str(a) + " Name: " + *db\ColumnName(a-1))
  			Next a
  			PrintN("Content:")
  			a = 1
  			While *db\NextRow()
  			  id        = *db\GetLong(0)
  			  *blobdata = *db\GetBLOB(1)
  			  Print("(" + Str(a) + ") ID: " + id + " - BLOB: ")
  			  If *blobdata
  			    PrintN(PeekS(*blobdata))
  			    FreeMemory(*blobdata)
  			  Else
  			    PrintN("NULL")
  			  EndIf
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
Else
	PrintN("SQLite3-Library not available")
EndIf

PrintN("Press Enter to exit")
Input()
CloseConsole()
End


; IDE Options = PureBasic 5.40 LTS (Windows - x64)
; CursorPosition = 42
; FirstLine = 38
; Folding = -
; EnableUnicode
; EnableXP