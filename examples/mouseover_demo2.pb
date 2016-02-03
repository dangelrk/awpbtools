;{	 mouseover_demo2.pb
;	   Version 0.1 [2016/02/03]
;    Copyright (C) 2016 Ronny Krueger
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
  #Use_AWMouseOver = 1
EndDeclareModule
XIncludeFile "../include/awpbtools/awpbtools.pbi"

Enumeration FormWindow
	#Window_0
	#Window_1
EndEnumeration

Enumeration FormGadget
  #Editor_0
  #Canvas_0
  #ExplorerList_0
  #ExplorerTree_0
  #ListView_0
  #ListIcon_0
  #Combo_0
  #Date_0
  #Option_0
  #Option_1
  #Checkbox_0
  #Hyperlink_0
  #IP_0
  #Button_0
  #Button_1
  #Button_2
  #Button_3
EndEnumeration


Procedure OpenWindow_0(x = 0, y = 0, width = 610, height = 400)
  OpenWindow(#Window_0, x, y, width, height, "MouseOver Events", #PB_Window_SystemMenu)
  EditorGadget(#Editor_0, 10, 10, 290, 60)
  CanvasGadget(#Canvas_0, 310, 10, 290, 60)
  ExplorerListGadget(#ExplorerList_0, 310, 80, 290, 100, "")
  ExplorerTreeGadget(#ExplorerTree_0, 10, 80, 290, 100, "")
  ListViewGadget(#ListView_0, 10, 190, 290, 60)
  ListIconGadget(#ListIcon_0, 310, 190, 290, 60, "Column 1", 100)
  ComboBoxGadget(#Combo_0, 10, 260, 290, 30)
EndProcedure
Procedure OpenWindow_1(x = 0, y = 0, width = 610, height = 400)
  OpenWindow(#Window_1, x, y, width, height, "MouseOver Events", #PB_Window_SystemMenu)
  DateGadget(#Date_0, 310, 260, 290, 30, "")
  OptionGadget(#Option_0, 10, 300, 80, 30, "Option 1")
  OptionGadget(#Option_1, 100, 300, 90, 30, "Option 2")
  CheckBoxGadget(#Checkbox_0, 200, 300, 100, 30, "Check")
  HyperLinkGadget(#Hyperlink_0, 310, 300, 140, 30, "www.purebasic.com", 0)
  IPAddressGadget(#IP_0, 460, 300, 140, 30)
  ButtonGadget(#Button_0, 10, 340, 140, 40, "Button 0")
  ButtonGadget(#Button_1, 160, 340, 140, 40, "Button 1")
  ButtonGadget(#Button_2, 310, 340, 140, 40, "Button 2")
  ButtonGadget(#Button_3, 460, 340, 140, 40, "Button 3")
EndProcedure

OpenWindow_0()
OpenWindow_1(620)

Define *mouseover_handler1.AWMouseOver::MouseOver, *mouseover_handler2.AWMouseOver::MouseOver, Event

*mouseover_handler1 = AWMouseOver::New(#Window_0, 999)
*mouseover_handler2 = AWMouseOver::New(#Window_1, 998)
If *mouseover_handler1 And *mouseover_handler2
	*mouseover_handler1\Enable()
	*mouseover_handler2\Enable()
	Repeat
	  Event = WaitWindowEvent()
	  If Event = #PB_Event_Gadget
      Select EventType()
	     	Case #PB_EventType_MouseEnter
     			Debug "MouseEnter Gadget " + EventGadget()
	      Case #PB_EventType_MouseLeave
          Debug "MouseLeave Gadget " + EventGadget()
	    EndSelect
	  EndIf
	Until Event = #PB_Event_CloseWindow
	
	*mouseover_handler1\Destroy()
	*mouseover_handler2\Destroy()
Else
	MessageRequester("Error", "Could not instanciate MoseOver Handler!")
EndIf
	

; IDE Options = PureBasic 5.42 Beta 1 LTS (Linux - x64)
; CursorPosition = 78
; FirstLine = 61
; Folding = -
; EnableUnicode
; EnableXP