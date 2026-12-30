--!nonstrict
-- PHO • LocalScript for StarterPlayerScripts. Insert fades the window.
-- On touch screens, tap the logo to hide it and the small logo to return.
-- This menu stores local UI state only. No external assets or HTTP calls.
-- Use independent switches by default. With HAT installed, Right Shift opens PHO.
local LINKED = false
-- Background blur strength while the menu is open (0 to 56). 0 turns it off.
local BLUR_SIZE = 18
local black=Color3.fromRGB(0,0,0)

local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local playerGui=Players.LocalPlayer:WaitForChild("PlayerGui")
local at,vec,rgb=UDim2.fromOffset,Vector2.new,Color3.fromRGB
local clamp,round=math.clamp,math.round
local grey,white,accent=rgb(157,153,154),rgb(255,255,255),rgb(174,139,148)
local bg,card,edge,hoverColor=rgb(26,26,26),rgb(32,32,32),rgb(50,50,50),rgb(75,75,75)
local inactive,tabColor=rgb(137,134,135),rgb(41,41,41)
local function make(class,parent,props)
	local obj=Instance.new(class)
	for k,v in pairs(props) do obj[k]=v end
	obj.Parent=parent
	return obj
end
local function surface(p,name,x,y,w,h,c,r,z,class)
	local f=make(class or "Frame",p,{Name=name,Position=at(x,y),Size=at(w,h),BorderSizePixel=0,
		BackgroundColor3=c or white,BackgroundTransparency=c and 0 or 1,ZIndex=z or 1})
	if r then make("UICorner",f,{CornerRadius=UDim.new(0,r)}) end
	return f
end
local function outline(p,c,t)
	return make("UIStroke",p,{Color=c,Transparency=t or 0,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function button(p,name,x,y,w,h,callback,z)
	local b=surface(p,name,x,y,w,h,nil,nil,z or 10,"TextButton")
	b.Text=""
	b.Active=true
	b.AutoButtonColor=false
	if callback then b.Activated:Connect(callback) end
	return b
end
local function build(packed,regions,masks)
	local prev=playerGui:FindFirstChild("PHOUI")
	if prev then prev:Destroy() end
	local gui=make("ScreenGui",playerGui,{Name="PHOUI",DisplayOrder=30,IgnoreGuiInset=true,
		ScreenInsets=Enum.ScreenInsets.None,ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
	local oldBlur=game:GetService("Lighting"):FindFirstChild("PHOBlur")
	if oldBlur then oldBlur:Destroy() end
	local blur=make("BlurEffect",game:GetService("Lighting"),{Name="PHOBlur",Size=0,Enabled=false})
	local state=make("Folder",gui,{Name="State"})
	local connections={}
	local atlas,content
	local function listen(signal,fn)
		table.insert(connections,signal:Connect(fn))
	end
	gui.Destroying:Connect(function()
		for _,c in ipairs(connections) do c:Disconnect() end
		if atlas then atlas:Destroy() end
		blur:Destroy()
	end)
	if script then listen(script.Destroying,function() gui:Destroy() end) end
	-- One texture contains both logo layers, the avatar, icons and text set in Poppins.
	local ok=pcall(function()
		local enc=game:GetService("EncodingService")
		local pixels=enc:DecompressBuffer(enc:Base64Decode(buffer.fromstring(packed)),Enum.CompressionAlgorithm.Zstd)
		local size=vec(1024,768)
		assert(buffer.len(pixels)==size.X*size.Y*4)
		atlas=game:GetService("AssetService"):CreateEditableImage({Size=size})
		assert(atlas)
		atlas:WritePixelsBuffer(vec(0,0),size,pixels)
		content=Content.fromObject(atlas)
	end)
	packed=nil
	if not ok then
		content=nil
		warn("PHO: displaying native text and icon masks because the artwork texture is unavailable.")
	end
	local controls,roots,building,lastPage={},{},1,1
	local function register(id,read,write)
		controls[id]={read=read,write=write,default=read()}
	end
	local function width(key)
		local d=regions[key]
		return d[3]/2-2*d[5]
	end
	local function image(p,key,x,y,w,h,z,c)
		local d=regions[key]
		local obj=surface(p,key,x,y,w,h,nil,nil,z,"ImageLabel")
		obj.ImageContent=content
		obj.ImageColor3=c or white
		obj.ImageRectOffset=vec(d[1],d[2])
		obj.ImageRectSize=vec(d[3],d[4])
		return obj
	end
	local lastTint={}
	local function ink(obj,c)
		if lastTint[obj]==c then return end
		lastTint[obj]=c
		if obj.ClassName=="ImageLabel" then obj.ImageColor3=c
		elseif obj.ClassName=="TextLabel" then obj.TextColor3=c
		else
			for _,v in ipairs(obj:GetChildren()) do v.BackgroundColor3=c end
		end
	end
	local function mask(p,key,x,y,w,h,z,c)
		local f=surface(p,key,x,y,w,h,nil,nil,z)
		for _,r in ipairs(masks[key]) do
			local color=c
			if key=="#user" then color=rgb(19+40*(r[4]-1),8+13*(r[4]-1),16+26*(r[4]-1)) end
			local run=surface(f,"Run",r[1],r[2],r[3],1,color)
			if key=="#logo_two" then run.BackgroundTransparency=1-r[4]/3 end
		end
		return f
	end
	local function text(p,key,x,y,c,z)
		local d=regions[key]
		if not d then
			local f=surface(p,key,x,y,math.min(255,#key*9+9),19,nil,nil,z,"TextLabel")
			f.Font=Enum.Font.GothamMedium f.Text=key f.TextColor3=c f.TextSize=15
			f.TextXAlignment=Enum.TextXAlignment.Left
			return f
		end
		local pad=d[5]
		local w,h=d[3]/2,d[4]/2
		if content then return image(p,key,x-pad,y-pad,w,h,z,c) end
		if masks[key] then return mask(p,key,x-pad,y-pad,w,h,z,c) end
		local f=surface(p,key,x,y,w-2*pad,h-2*pad,nil,nil,z,"TextLabel")
		f.Font=Enum.Font.GothamMedium
		f.Text=key
		f.TextColor3=c
		f.TextScaled=true
		f.TextXAlignment=Enum.TextXAlignment.Left
		return f
	end
	local function setText(obj,key,x,y)
		local d=regions[key]
		if obj.ClassName=="TextLabel" and not d then
			obj.Text=key obj.Name=key obj.Size=at(230,19) obj.Position=at(x,y)
			return
		end
		local pad=d[5]
		obj.Name=key
		if content then
			obj.ImageRectOffset=vec(d[1],d[2])
			obj.ImageRectSize=vec(d[3],d[4])
			obj.Position=at(x-pad,y-pad)
			obj.Size=at(d[3]/2,d[4]/2)
		else
			obj.Position=at(x,y)
			obj.Size=at(width(key),d[4]/2-2*pad)
			obj.Text=key
		end
	end
	local function art(p,key,x,y,w,h,z)
		if content then return image(p,key,x,y,w,h,z) end
		if masks[key] then return mask(p,key,x,y,w,h,z,key=="#logo_two" and accent or rgb(51,51,51)) end
		local isCheck=key=="#check"
		local f=surface(p,key,x,y,w,h,nil,nil,z)
		if isCheck then
			local function segment(ax,ay,bx,by)
				local part=surface(f,"Mark",(ax+bx)/2,(ay+by)/2,math.sqrt((bx-ax)^2+(by-ay)^2)+.6,2.4,accent,1)
				part.AnchorPoint=vec(.5,.5)
				part.Rotation=math.deg(math.atan2(by-ay,bx-ax))
			end
			segment(4.6,9,8.2,12.6) segment(8.2,12.6,15.4,5.4)
		else
			for j=0,8 do surface(f,"Triangle",2.5+j*.6,3+j,11-j*1.2,1,tabColor) end
		end
		return f
	end
	local win=surface(gui,"Window",0,0,838,535,bg,10,2,"CanvasGroup")
	win.AnchorPoint=vec(.5,.5)
	win.Position=UDim2.fromScale(.5,.5)
	win.ClipsDescendants=true
	win.GroupTransparency=1
	win.Active=true
	outline(win,edge)
	local scale=make("UIScale",win,{Scale=1})
	local sidebar=surface(win,"Sidebar",0,0,161,535,card,nil,1)
	surface(sidebar,"Separator",160,0,1,535,edge)
	local wordmark=art(sidebar,"#logo_one",23,30,120,25,2)
	local logoArt=art(sidebar,"#logo_two",36,-7,85,98,3)
	text(sidebar,"Aimbot",13,81,grey,3)
	text(sidebar,"Visuals",13,210,grey,3)
	text(sidebar,"Miscellaneous",13,348,grey,3)
	local account=surface(sidebar,"Profile",9,486,143,37,tabColor,5,3)
	outline(account,edge)
	art(account,"#user",6,4,28,28,2)
	text(account,"bouy",40,2,white,2)
	text(account,"Till: ",40,17,grey,2)
	text(account,"25.09.2023",40+width("Till: "),17,white,2)
	local panels=surface(win,"Panels",0,0,838,535,nil,nil,2)
	local particleLayer=surface(win,"Particles",0,0,838,535,nil,nil,3)
	local page=surface(win,"Controls",0,0,838,535,nil,nil,4)
	local visible,alpha,current=true,0,1
	local openList,drag,edit
	local mouse,touch=Enum.UserInputType.MouseButton1,Enum.UserInputType.Touch
	local function viewSize()
		local camera=workspace.CurrentCamera
		return camera and camera.ViewportSize or vec(838,535)
	end
	local function closeList()
		if openList then
			openList.ui.Visible=false
			openList.arrow.Rotation=0
			openList=nil
		end
	end
	local function release(cancelled)
		local old=drag
		drag=nil
		if old then old.endDrag(cancelled) end
	end
	local function clearInput()
		release(true)
		closeList()
		if edit then edit:ReleaseFocus() end
	end
	local returnButton=button(gui,"Reopen",20,54,46,46,nil,8)
	returnButton.BackgroundColor3=card
	returnButton.BackgroundTransparency=0
	returnButton.Visible=false
	make("UICorner",returnButton,{CornerRadius=UDim.new(0,8)})
	outline(returnButton,edge)
	if content then image(returnButton,"#logo_two",0,-4,46,53,2)
	else returnButton.Text="P" returnButton.TextSize=22 returnButton.TextColor3=accent end
	local function focus()
		local hat=playerGui:FindFirstChild("HATUI")
		local event=hat and hat:FindFirstChild("Minimize")
		if event then event:Fire() end
	end
	local function fold()
		clearInput()
		visible=not visible
		returnButton.Visible=not visible
		if visible then focus() end
	end
	returnButton.Activated:Connect(fold)
	local minimize=make("BindableEvent",gui,{Name="Minimize"})
	minimize.Event:Connect(function() if visible then fold() end end)
	focus()
	local position
	local function resize(vp)
		local phone=UIS.TouchEnabled
		local side=phone and (vp.X>vp.Y and 42 or 9) or 8
		local top=phone and 62 or 6
		local service=game:GetService("GuiService")
		if service then
			local a=service:GetGuiInset()
			top=math.max(top,a.Y+4)
		end
		local k=math.max(.05,math.min(1,(vp.X-side*2)/838,(vp.Y-top-8)/535))
		if state:GetAttribute("Smaller") then k*=.87 end
		scale.Scale=k
		local hx,hy=419*k,267.5*k
		local x,y=vp.X/2,(vp.Y+top-8)/2
		if position then
			x=clamp(position.X,hx+side,math.max(hx+side,vp.X-hx-side))
			y=clamp(position.Y,hy+top,math.max(hy+top,vp.Y-hy-8))
			position=vec(x,y)
		end
		win.Position=at(x,y)
		returnButton.Position=at(vp.X-side-48,top+5)
	end
	local function begin(input,move,done)
		if drag or (input.UserInputType~=mouse and input.UserInputType~=touch) then return end
		drag={input=input,touch=input.UserInputType==touch,move=move,endDrag=done}
		move(input.Position)
	end
	local function moveWindow(b,logo)
		b.InputBegan:Connect(function(i)
			local origin=win.AbsolutePosition
			local start=vec(origin.X+win.AbsoluteSize.X*.5,origin.Y+win.AbsoluteSize.Y*.5)
			local x,y=i.Position.X,i.Position.Y
			local moved=false
			begin(i,function(p)
				local dx,dy=p.X-x,p.Y-y
				if not moved and dx*dx+dy*dy<25 then return end
				moved=true
				if state:GetAttribute("FixPos") then return end
				position=vec(start.X+dx,start.Y+dy)
				resize(viewSize())
			end,function(cancelled)
				if not cancelled and not moved and logo and i.UserInputState==Enum.UserInputState.End then fold() end
			end)
		end)
	end
	local logoToggle=button(sidebar,"Logo",10,4,140,73)
	logoToggle.TextColor3=accent logoToggle.TextSize=16 logoToggle.Font=Enum.Font.GothamMedium
	moveWindow(logoToggle,true)
	moveWindow(button(win,"MoveWindow",161,0,677,14,nil,7),false)
	listen(UIS.InputChanged,function(input)
		local d=drag
		if d and ((d.touch and input==d.input) or (not d.touch and input.UserInputType==Enum.UserInputType.MouseMovement)) then d.move(input.Position) end
	end)
	listen(UIS.InputEnded,function(input)
		if drag and (input==drag.input or (not drag.touch and input.UserInputType==mouse)) then release() end
	end)
	listen(UIS.WindowFocusReleased,clearInput)
	listen(UIS.InputBegan,function(input,processed)
		if input.KeyCode==Enum.KeyCode.Escape and openList then closeList() return end
		local hot=playerGui:FindFirstChild("HATUI") and Enum.KeyCode.RightShift or Enum.KeyCode.Insert
		if input.KeyCode==hot and not processed and not UIS:GetFocusedTextBox() then fold() end
		if openList and (input.UserInputType==touch or input.UserInputType==mouse) then
			local function inside(o)
				local p,sz=o.AbsolutePosition,o.AbsoluteSize
				return input.Position.X>=p.X and input.Position.Y>=p.Y and input.Position.X<p.X+sz.X and input.Position.Y<p.Y+sz.Y
			end
			if not inside(openList.ui) and not inside(openList.button) then closeList() end
		end
	end)

	-- The original keeps three time-dependent values per widget.
	local updates={}
	local function animate(b,isTab,selected,paint)
		local over,held=false,false
		local index=building
		local h,f,s=0,0,0
		b.MouseEnter:Connect(function() over=true end)
		b.MouseLeave:Connect(function() over=false end)
		b.InputBegan:Connect(function(input)
			if input.UserInputType==mouse or input.UserInputType==touch then held=true end
		end)
		b.InputEnded:Connect(function(input)
			if input.UserInputType==mouse or input.UserInputType==touch then
				held=false
				if input.UserInputType==touch then over=false end
			end
		end)
		table.insert(updates,function(dt)
			if not isTab and current~=index then over=false held=false return end
			local hover=(over or held) and not openList
			local a=math.min(1,alpha*1.2)
			local on=selected()
			h=clamp(h+dt*(hover and .2 or -.2),0,.15)*a
			f=clamp(f+dt*(hover and 2.55 or -2.55),h,1)*a
			s=clamp(s+dt*(isTab and on and 2.55 or -2.55),h,1)*a
			paint(f,s,on,hover)
		end)
	end
	local tabs={{"r","Legit Bot",99},{"e","Rage Bot",136},{"a","Anti-Aims",174},
		{"x","Players",228},{"w","World",266},{"v","View",304},{"z","Main",369},
		{"s","Inventory",407},{"c","Configs",445}}
	local more=false
	local function selectTab(i)
		clearInput()
		current=i
		more=false
		if i~=9 then lastPage=i end
		for j,root in pairs(roots) do root.Visible=j==i end
		panels.Visible=false
		page.Visible=false
		state:SetAttribute("Tab",tabs[i][2])
	end
	for i,t in ipairs(tabs) do
		local y=t[3]
		local tile=surface(sidebar,"Tab_"..i,13,y,135,30,tabColor,5,4)
		tile.BackgroundTransparency=1
		local rim=outline(surface(sidebar,"Hover_"..i,12,y,136,30,nil,5,5),hoverColor,1)
		local stripe=surface(tile,"Selection",0,5,0,20,accent,2,2)
		local icon=text(tile,"@"..t[1],10,5,inactive,3)
		local caption=text(tile,t[2],40,5,inactive,3)
		local hit=button(sidebar,"TabButton_"..i,13,y,135,30,function() selectTab(i) end)
		animate(hit,true,function() return current==i end,function(f,s,on,over)
			tile.BackgroundTransparency=on and 1-s or 1
			rim.Transparency=over and 1-f or 1
			stripe.Visible=on
			stripe.Size=at(2*s,20)
			local dim=state:GetAttribute("Bright") and rgb(194,190,191) or inactive
			icon.Visible=not state:GetAttribute("HideIcons")
			local tint=on and (s==1 and white or dim:Lerp(white,s)) or dim:Lerp(white,.5*f)
			ink(icon,tint)
			ink(caption,tint)
		end)
	end
	selectTab(1)
	local function panel(name,x,y,w,h)
		local f=surface(panels,name,x,y-23,w,h+16,card,5)
		outline(f,edge)
		text(f,name,10,8,grey,2)
		return surface(page,name,x,y,w,h-7)
	end
	local groups={}
	local function checkbox(p,y,label,id,group,initial)
		local shared=id=="Particles2" and "Particles" or id=="LabFire" and "Autofire" or (LINKED and group or id)
		local g=groups[shared]
		if not g then g={value=initial,items={}} groups[shared]=g end
		local outlineBox=surface(p,"Box_"..id,14,y-1,21,21,nil,3)
		local line=outline(outlineBox,tabColor)
		local mark=art(p,"#check",15,y,20,20,3)
		ink(mark,accent)
		local caption=text(p,label,40,y,initial and white or grey,2)
		local function refresh()
			state:SetAttribute(id,g.value)
			mark.Visible=g.value
			ink(caption,g.value and white or grey)
		end
		table.insert(g.items,refresh)
		refresh()
		local function set(on)
			g.value=on
			for _,fn in ipairs(g.items) do fn() end
			if id=="Smaller" then resize(viewSize()) end
		end
		register(id,function() return g.value end,set)
		local b=button(p,"Toggle_"..id,8,y-4,304,28,function()
			closeList()
			set(not g.value)
		end)
		animate(b,false,function() return g.value end,function(f,_,on)
			line.Color=tabColor:Lerp(hoverColor,f)
			ink(caption,on and white or grey:Lerp(white,f))
		end)
	end
	local function slider(p,y,label,id,initial)
		local linked=id=="LabFov" and controls.Fov
		local line=outline(surface(p,"Border_"..id,15,y+13,289,23,nil,3),edge)
		local track=surface(p,"Track_"..id,20,y+18,278,13,bg,3,2)
		local fill=surface(track,"Fill",0,1,9,11,accent,3)
		text(p,label,20,y-7,grey,2)
		local number=text(p,"0%",298-width("0%"),y-5,grey,2)
		local input=surface(p,"Input_"..id,20,y+18,278,13,card,3,13,"TextBox")
		input.TextColor3=white
		input.TextSize=12
		input.Font=Enum.Font.GothamMedium
		input.ClearTextOnFocus=false
		input.Visible=false
		local value
		local function set(n)
			n=clamp(round(n),0,100)
			if value==n then return end
			value=n
			state:SetAttribute(id,n)
			local key=n.."%"
			setText(number,key,298-width(key),y-5)
			-- Inner track 278, padding 2 per side and a 5 px grab.
			fill.Size=at(9+269*n/100,11)
		end
		set(initial)
		register(id,function() return value end,set)
		if linked then
			local baseWrite=linked.write
			local function both(n)
				baseWrite(n)
				set(n)
			end
			controls.LabFov.write=both linked.write=both
			linked.default=initial
			both(initial)
		end
		local function apply(n) controls[id].write(n) end
		input.FocusLost:Connect(function()
			local n=tonumber(input.Text:match("^%s*([%+%-]?%d+)%s*%%?%s*$"))
			if n then apply(n) end
			input.Visible=false
			if edit==input then edit=nil end
		end)
		local function typeValue()
			if edit and edit~=input then edit:ReleaseFocus() end
			edit=input
			input.Text=tostring(value)
			input.Visible=true
			input:CaptureFocus()
			input.CursorPosition=#input.Text+1
			input.SelectionStart=1
		end
		local b=button(p,"Slide_"..id,13,y+11,292,27)
		b.InputBegan:Connect(function(i)
			if i.KeyCode==Enum.KeyCode.Left or i.KeyCode==Enum.KeyCode.DPadLeft then apply(value-1) return end
			if i.KeyCode==Enum.KeyCode.Right or i.KeyCode==Enum.KeyCode.DPadRight then apply(value+1) return end
			if i.UserInputType~=mouse and i.UserInputType~=touch then return end
			closeList()
			if i.UserInputType==mouse and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then typeValue() return end
			begin(i,function(pos)
				local rel=(pos.X-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X)
				apply((278*rel-4.5)*100/269)
			end,function() line.Color=edge end)
		end)
		animate(b,false,function() return false end,function(f) line.Color=edge:Lerp(hoverColor,f) end)
	end
	local function combo(p,y,label,id,items)
		local frame=surface(p,"Combo_"..id,15,y+10,288,31,nil,5)
		outline(frame,edge)
		if label~="" then text(p,label,20,y-10,grey,2) end
		local preview=text(frame,items[1],10,6,grey,2)
		local arrow=art(frame,"#arrow",262,8,16,16,3)
		ink(arrow,tabColor)
		local popup=surface(win,"List_"..id,0,0,288,30*#items,rgb(28,28,28),nil,30)
		outline(popup,edge)
		popup.Visible=false
		popup.Active=true
		popup.ClipsDescendants=true
		local b=button(p,"Open_"..id,15,y+10,288,31)
		local list={ui=popup,arrow=arrow,button=b}
		local currentItem=1
		state:SetAttribute(id,items[1])
		register(id,function() return currentItem end,function(j)
			currentItem=j
			setText(preview,items[j],10,6)
			state:SetAttribute(id,items[j])
		end)
		for j,name in ipairs(items) do
			local top=(j-1)*30
			local bar=surface(popup,"Selected_"..j,0,top+2,0,26,rgb(94,159,255),2,2)
			text(popup,name,9,top+6,grey,3)
			button(popup,"Pick_"..id.."_"..j,0,top,288,30,function()
				currentItem=j
				setText(preview,name,10,6)
				state:SetAttribute(id,name)
				closeList()
			end)
			local progress=0
			table.insert(updates,function(dt)
				if openList~=list then return end
				progress=clamp(progress+dt*(currentItem==j and 2 or -2),0,1)*alpha
				bar.Size=at(4*progress,26)
				bar.BackgroundTransparency=1-progress
			end)
		end
		b.Activated:Connect(function()
			local wasOpen=openList==list
			closeList()
			if wasOpen then return end
			local rel=(frame.AbsolutePosition-win.AbsolutePosition)/scale.Scale
			popup.Position=at(clamp(rel.X,3,547),rel.Y+31+#items*30>531 and rel.Y-#items*30 or rel.Y+31)
			popup.Visible=true
			arrow.Rotation=180
			openList=list
		end)
	end

	-- Keep the source demo controls on a separate page. They have no gameplay effects.
	local c=panel("Override config",169,38,320,57)
	combo(c,0,"","Override",{"Auto Snipers (G3SG1, SCAR-20, SC...)","Types","Select"})
	c=panel("General",169,134,320,240)
	checkbox(c,10,"Enable Particles","Particles","Particles",true)
	slider(c,40,"Fov","Fov",60)
	checkbox(c,87,"Autofire","Autofire","Autofire",false)
	checkbox(c,117,"Autowall","Autowall","GeneralActive",true)
	checkbox(c,147,"Silent aim","SilentAim","GeneralActive",true)
	checkbox(c,177,"Quick peek","QuickPeek","GeneralActive",true)
	c=panel("Exploits",169,413,320,107)
	checkbox(c,10,"Lag Peek","LagPeek","ExploitsActive",true)
	checkbox(c,40,"Hide Shots","HideShots","ExploitsActive",true)
	checkbox(c,70,"Double Tab","DoubleTab","ExploitsActive",true)
	c=panel("Accuracy",505,38,320,286)
	checkbox(c,10,"Automatic stop","AutomaticStop","AccuracyActive",true)
	combo(c,40,"Combo","Combo",{"Type","Types","Select"})
	checkbox(c,89,"Hitchance","Hitchance","AccuracyActive",true)
	slider(c,119,"Hitchance value","HitchanceValue",60)
	slider(c,166,"Damage value","DamageValue",20)
	slider(c,213,"Damage override value","DamageOverrideValue",56)
	c=panel("Misc",505,363,320,157)
	checkbox(c,10,"Prefer a point","PreferPoint","PreferPoint",false)
	checkbox(c,40,"Prefer body aim","PreferBodyAim","MiscActive",true)
	checkbox(c,70,"Ignore limbs when moving","IgnoreLimbs","MiscActive",true)

	-- Additional pages store local choices. The stage draws a fictional sample.
	local definitions={
		[1]={
			{"Aim assist","AimEnabled|Enabled","AimOutside|Track outside FOV","LabRing|Show FOV","LabFire|Auto shot",{"LabFov","Field of view",72}},
			{"Movement",{"LabSmooth","Smoothing",34},{"LabSpeed","Target speed",43},"LabPause|Pause target","LabSweep|Horizontal sweep"},
			{"Aim point","LabUpper|Upper point","LabDot|Show point","LabGrid|Grid","LabFeedback|Hit feedback",{"LabSize","Target size",54}}
		},
		[2]={
			{"Rage Bot","RageEnabled|Enabled","ShowCircle|Show FOV","RageMarker|Crosshair","RageFocus|Auto shot",{"RageRadius","Field of view",83}},
			{"Profile","RageHits|Hit markers","RagePoints|Aim point","RageBody|Lower point","RageGuide|Grid",{"RageSize","Target size",54}},
			{"Display","RagePulse|Pulse","RageOutline|Outline","RageValues|Show values","RageInvert|Invert colors",{"RageOpacity","Opacity",85}}
		},
		[3]={
			{"Anti-Aims","Pose|Enabled","PoseDir|Direction arrow","PoseBase|Base ring","PoseLines|Angle guides",{"PoseAngle","Yaw",50}},
			{"Animation","PoseSpin|Rotation","PoseOsc|Sway","PoseFlip|Mirror","PoseLock|Pause",{"PoseRate","Speed",45}},
			{"Indicators","PoseSide|Side indicator","PoseAxis|Center cross","PoseDegrees|Show angle","PoseGlow|Highlight tip",{"PoseLength","Arrow length",66}}
		},
		[4]={
			{"Players","ShowPlayer|Show figure","Boxes|Box","Corners|Corner box","Bones|Skeleton",{"BoxSize","Scale",65}},
			{"Details","Names|Username","Distance|Distance","Health|Health bar","Armor|Armor bar",{"PlayerHealth","Health",78}},
			{"Appearance","Head|Head dot","Joints|Joint markers","PlayerFill|Fill","PlayerOutline|Outline",{"FillAlpha","Fill opacity",35}}
		},
		[5]={
			{"World","DarkSky|Night mode","Stars|Stars","Sun|Sun","Grid|Grid",{"Sky","Brightness",45}},
			{"Weather","Rain|Rain","Snow|Snow","Wind|Wind","Freeze|Pause weather",{"FallSpeed","Speed",40}},
			{"Environment","Horizon|Horizon","Fog|Fog","Sunset|Sunset","Clouds|Clouds",{"FogLevel","Fog density",50}}
		},
		[6]={
			{"View","Reticle|Crosshair","Center|Center dot","Ring|Ring","Scope|Scope mask",{"Gap","Center gap",22}},
			{"Style","Outer|Outer lines","Accent|Accent color","Dynamic|Pulse","Shadow|Outline",{"Length","Line length",65}},
			{"Frame","Guides|Thirds grid","Safe|Safe zone","HLine|Horizon","Coords|Coordinates",{"Thickness","Thickness",33}}
		},
		[7]={
			{"Main","Particles2|Enable particles","Still|Pause particles","SmallDots|Small particles","SoftDots|Soft particles",{"Speed","Particle speed",50}},
			{"Window","FixPos|Lock position","Smaller|Compact window","NoFade|Instant open","ShowAccount|Show profile",{"Solid","Panel opacity",100}},
			{"Interface","Bright|Brighter tabs","HideIcons|Hide tab icons","NoMotion|Reduced motion","ShowLogo|Show logo",{"HoverSpeed","Animation speed",50}}
		},
		[8]={
			{"Inventory","Item|Display item","Rare|Rarity accent","Frame|Card outline","Code|Item number",{"ItemScale","Item size",60}},
			{"Finish","Gold|Gold tint","Blue|Blue tint","Shine|Shimmer","Spin|Rotate",{"SpinRate","Rotation speed",36}},
			{"Item details","Name|Item name","Quality|Quality meter","Spark|Sparkles","Tag|Favorite",{"Wear","Wear",24}}
		},
		[9]={
			{"Session profile A","!SaveA|Save settings","!LoadA|Load settings","!ClearA|Clear slot"},
			{"Session profile B","!SaveB|Save settings","!LoadB|Load settings","!ClearB|Clear slot"},
			{"Preferences","SavePosition|Include position","SaveTab|Include last page","!Reset|Restore defaults","!Recenter|Center window"}
		}
	}
	local defaults={AimEnabled=true,LabRing=true,LabDot=true,LabGrid=true,LabFeedback=true,RageEnabled=true,ShowCircle=true,RageMarker=true,RageValues=true,RagePoints=true,Pose=true,PoseDir=true,PoseBase=true,PoseDegrees=true,
		ShowPlayer=true,Boxes=true,Bones=true,Names=true,Health=true,Stars=true,Sun=true,DarkSky=true,Horizon=true,
		Reticle=true,Center=true,Accent=true,Particles2=true,ShowAccount=true,ShowLogo=true,Item=true,Name=true,Frame=true,Quality=true,Shine=true,Spin=true}
	local function get(id) return state:GetAttribute(id) end
	local slots={}

	local clearScore={}
	local message="Choose a slot"
	local function command(id)
		local slot=id:sub(-1)
		if id=="Recenter" then position=nil resize(viewSize()) message="Window centered"
		elseif id=="Reset" then
			for k,c in pairs(controls) do c.write(c.default) end
			position=nil resize(viewSize())
			message="Defaults restored"
			for _,reset in pairs(clearScore) do reset() end
		elseif id:sub(1,4)=="Save" then
			local data={}
			for k,c in pairs(controls) do data[k]=c.read() end
			slots[slot]={data=data,tab=get("SaveTab") and lastPage,move=get("SavePosition"),where=position}
			message="Saved to "..slot
		elseif id:sub(1,4)=="Load" then
			local t=slots[slot]
			if not t then message="Slot "..slot.." is empty" return end
			for k,v in pairs(t.data) do controls[k].write(v) end
			if t.move then position=t.where end
			resize(viewSize())
			message="Loaded "..slot
			if t.tab then selectTab(t.tab) end
		else slots[slot]=nil message="Cleared "..slot end
	end
	local function addPanel(root,name,x,y)
		local f=surface(root,name,x,y,320,245,card,6)
		outline(f,edge)
		text(f,name,14,10,rgb(177,173,174),2)
		surface(f,"Line",14,34,292,1,edge)
		return f
	end
	local function tools(p,def)
		local y=45
		for i=2,#def do
			local row=def[i]
			if type(row)=="table" then
				slider(p,y+4,row[2],row[1],row[3])
				y+=54
			else
				local id,name=row:match("^(.-)|(.+)$")
				if id:sub(1,1)=="!" then
					local key=id:sub(2)
					local b=button(p,"Action_"..key,14,y,292,38,function() command(key) end)
					b.BackgroundTransparency=0 b.BackgroundColor3=tabColor
					make("UICorner",b,{CornerRadius=UDim.new(0,5)})
					local e=outline(b,edge)
					text(b,name,14,9,white,2)
					animate(b,false,function() return false end,function(f) e.Color=edge:Lerp(accent,f) end)
					y+=50
				else
					checkbox(p,y+3,name,id,id,defaults[id]==true)
					y+=34
				end
			end
		end
	end
	for i=1,9 do
		local root=surface(win,"Page_"..i,0,0,838,535,nil,nil,4)
		root.Visible=false
		roots[i]=root
		building=i
		for j,d in ipairs(definitions[i]) do
			tools(addPanel(root,d[1],j==3 and 505 or 169,j==2 and 274 or 15),d)
		end
	end
	building=1
	local labStep={}
	do
-- Self-contained 2D range. Its only moving objects are children of this panel.
local function range(parent,w,h,accent,prefix,opt,active)
	local function create(kind,name,x,y,sx,sy,color,z)
		local o=Instance.new(kind)
		o.Name=name
		o.BorderSizePixel=0
		o.AnchorPoint=vec(.5,.5)
		o.Position=at(x,y)
		o.Size=at(sx,sy)
		o.ZIndex=z or 1
		o.BackgroundColor3=color or white
		o.BackgroundTransparency=color and 0 or 1
		o.Parent=parent
		return o
	end
	local function block(name,x,y,a,b,c,z)
		return create("Frame",name,x,y,a,b,c,z)
	end
	local function circle(name,d,c,z,thickness)
		local o=block(name,w/2,h/2,d,d,c,z)
		local k=Instance.new("UICorner")
		k.CornerRadius=UDim.new(0,400) k.Parent=o
		if thickness then
			o.BackgroundTransparency=1
			local e=Instance.new("UIStroke")
			e.Color=c e.Thickness=thickness e.Parent=o
			return o,e
		end
		return o
	end
	local function caption(name,y)
		local o=create("TextLabel",name,w/2,y,w-8,18,nil,12)
		o.Text="" o.Font=Enum.Font.GothamMedium o.TextSize=13 o.TextColor3=white
		return o
	end
	local cx,cy=w/2,h/2
	local x,y=cx,cy
	local hits,shots,streak,t,waitTime,flash=0,0,0,0,0,0
	local radius,tx,ty=12,cx,cy
	local okay=rgb(100,221,171)
	local miss=rgb(255,126,132)
	local grid={}
	for k=-3,3 do
		local o=block("Vertical",cx+k*w/8,cy,1,h-54,white)
		o.BackgroundTransparency=k==0 and .85 or .95
		table.insert(grid,o)
	end
	for k=-2,2 do
		local o=block("Horizontal",cx,cy+k*(h-54)/6,w-10,1,white)
		o.BackgroundTransparency=k==0 and .85 or .95
		table.insert(grid,o)
	end
	local status=caption("AimStatus",13)
	local score=caption("AimScore",h-13)
	local field,edge=circle("Field",80,accent,2,1)
	local outer,outerEdge=circle("FieldOutline",80,white,2,1)
	outerEdge.Transparency=.7
	local target,rim=circle("PracticeDisc",22,accent,4,2)
	local core=circle("DiscCore",9,accent,5)
	local point=circle("CenterPoint",4,white,6)
	local ping,pingEdge=circle("Feedback",20,okay,8,2)
	local cross1=block("SightX",cx,cy,18,2,white,10)
	local cross2=block("SightY",cx,cy,2,18,white,10)
	local pad=create("TextButton","TapRange",cx,cy,w,h-44,nil,15)
	pad.AutoButtonColor=false pad.Text="" pad.Active=true
	local function tally()
		score.Text=string.format("%d / %d hits    •    %d%%    •    %d streak",hits,shots,shots>0 and round(100*hits/shots) or 0,streak)
		state:SetAttribute(prefix.."Hits",hits)
		state:SetAttribute(prefix.."Shots",shots)
		state:SetAttribute(prefix.."Streak",streak)
	end
	local function shot(px,py)
		local hit=(px-tx)^2+(py-ty)^2<=radius*radius
		shots+=1
		if hit then hits+=1 streak+=1 else streak=0 end
		ping.Position=at(px,py)
		pingEdge.Color=hit and okay or miss
		flash=.3
		waitTime=0
		tally()
	end
	local function reset()
		x,y=cx,cy
		hits,shots,streak,t,waitTime,flash=0,0,0,0,0,0
		ping.Visible=false
		tally()
	end
	reset()
	pad.InputBegan:Connect(function(i)
		if i.UserInputType~=Enum.UserInputType.Touch and i.UserInputType~=Enum.UserInputType.MouseButton1 then return end
		if not active() then return end
		local p,s=pad.AbsolutePosition,pad.AbsoluteSize
		if s.X<1 or s.Y<1 then return end
		local u,v=(i.Position.X-p.X)/s.X,(i.Position.Y-p.Y)/s.Y
		if u<0 or u>1 or v<0 or v>1 then return end
		x,y=u*w,22+v*(h-44)
		shot(x,y)
	end)
	local function step(dt)
		local a=opt()
		dt=math.min(.1,dt)
		if not a.paused then t+=dt*(.28+.014*a.speed) end
		local c=a.invert and white or accent
		radius=8+.105*a.size
		local d=radius*2
		local dist=12+(h/2-40)*a.fov/100
		if a.pulse then dist*=1+.045*math.sin(3*t) end
		local rx,ry=w*.213,(h/2-29-radius)*.87
		local u=math.sin(t)
		local v=math.sin(2*t+.2)
		if a.path=="Orbit" then u=math.cos(t) v=math.sin(t)
		elseif a.path=="Sweep" then v=0
		elseif a.path=="Steps" then
			local k=math.floor(t*1.5)
			u=math.sin(23*k+.5) v=math.cos(7*k)
		end
		tx,ty=cx+rx*u,cy+ry*v
		local inRange=(tx-cx)^2+(ty-cy)^2<=dist*dist
		local follow=a.enabled and (inRange or a.unlimited)
		if follow then
			local k=a.smooth==0 and 1 or 1-math.exp(-dt/(a.smooth*.0027))
			x+=(tx-x)*k
			y+=(ty+a.offset*radius-y)*k
		end
		local aligned=(tx-x)^2+(ty-y)^2<=radius^2
		if follow and a.auto and aligned then
			waitTime+=dt
			if waitTime>=.16+.006*a.delay then shot(x,y) end
		else waitTime=0 end
		local mode=not a.enabled and "Tap the disc" or not follow and "Outside FOV" or aligned and "On target" or "Tracking"
		status.Text=mode..(a.values and ("   /   "..round(dist).." px") or "")
		status.TextColor3=follow and aligned and okay or white
		field.Size=at(2*dist,2*dist) field.Visible=a.ring
		outer.Size=at(2*dist+7,2*dist+7) outer.Visible=a.outline
		edge.Color=c edge.Transparency=1-a.alpha*.68
		target.Position=at(tx,ty) target.Size=at(d,d)
		rim.Color=c rim.Transparency=1-a.alpha
		core.Position=target.Position core.Size=at(d*.55,d*.55)
		core.BackgroundColor3=c core.BackgroundTransparency=1-a.alpha*.78
		point.Visible=a.point point.Position=at(tx,ty+a.offset*radius)
		cross1.Position=at(x,y) cross2.Position=at(x,y)
		cross1.Visible=a.cross cross2.Visible=a.cross
		cross1.BackgroundColor3=aligned and okay or white
		cross2.BackgroundColor3=cross1.BackgroundColor3
		for _,o in ipairs(grid) do o.Visible=a.grid end
		flash=math.max(0,flash-dt)
		ping.Visible=flash>0 and a.feedback
		if ping.Visible then
			local sz=16+(1-flash/.3)*24
			ping.Size=at(sz,sz) pingEdge.Transparency=1-flash/.3
		end
	end
	step(0)
	return step,reset
end

		local function small(p,name,label,x,y,w,fn)
			local b=button(p,name,x,y,w,28,fn,14)
			b.BackgroundTransparency=0 b.BackgroundColor3=tabColor
			b.Text=label b.TextColor3=accent b.TextSize=14 b.Font=Enum.Font.GothamMedium
			make("UICorner",b,{CornerRadius=UDim.new(0,4)})
		end
		local function source(on)
			clearInput()
			more=on
			panels.Visible=on page.Visible=on roots[1].Visible=not on
		end
		small(page,"ReturnRange","Back to practice",521,474,288,function() source(false) end)
		for i=1,2 do
			local f=addPanel(roots[i],i==1 and "Practice" or "Snap practice",505,274)
			local board=surface(f,"Board",14,44,292,188,bg,5,3,"CanvasGroup")
			board.ClipsDescendants=true
			if i==1 then small(f,"MoreOptions","Original UI",118,4,101,function() source(true) end) end
			small(f,"ClearScore"..i,"Reset",231,4,74,function() clearScore[i]() end)
			labStep[i],clearScore[i]=range(board,292,188,accent,i==1 and "Range" or "Snap",function()
				if i==1 then
					return {enabled=get("AimEnabled"),auto=get("LabFire"),unlimited=get("AimOutside"),
						smooth=get("LabSmooth"),paused=get("NoMotion") or get("LabPause"),delay=32,
						fov=get("LabFov"),speed=get("LabSpeed"),size=get("LabSize"),path=get("LabSweep") and "Sweep" or "Figure eight",
						offset=get("LabUpper") and -.5 or 0,ring=get("LabRing"),point=get("LabDot"),cross=true,
						grid=get("LabGrid"),feedback=get("LabFeedback"),values=true,alpha=1}
				end
				return {enabled=get("RageEnabled"),auto=get("RageFocus"),unlimited=false,smooth=0,
					paused=get("NoMotion"),delay=14,fov=get("RageRadius"),speed=62,size=get("RageSize"),
					path="Steps",offset=get("RageBody") and .5 or 0,ring=get("ShowCircle"),point=get("RagePoints"),
					cross=get("RageMarker"),grid=get("RageGuide"),feedback=get("RageHits"),values=get("RageValues"),
					pulse=get("RagePulse"),outline=get("RageOutline"),invert=get("RageInvert"),alpha=.25+.0075*get("RageOpacity")}
			end,function() return visible and current==i and not more and alpha>.95 and not openList and not edit end)
		end
		selectTab(1)
	end
	local box=addPanel(win,"Preview",505,274)
	box.ZIndex=5
	box.Visible=false
	local stage=surface(box,"Stage",14,44,292,188,bg,5,3,"CanvasGroup")
	stage.ClipsDescendants=true
	local rose=rgb(213,156,170)
	local soft=rgb(132,130,139)
	local nodes={}
	local n,clock,weatherTime,angle,spin=0,0,0,0,0
	local function rect(x,y,w,h,c,r,alpha,rotation,stroke,caption)
		n+=1
		local index=n
		local o=nodes[index]
		if not o then
			o=surface(stage,"Shape"..index,0,0,1,1,nil,0,1,"TextLabel")
			o.AnchorPoint=vec(.5,.5)
			o.Text="" o.Font=Enum.Font.GothamMedium o.TextSize=14
			nodes[index]=o outline(o,white)
		end
		o.Position=at(x,y) o.Size=at(w,h) o.Rotation=rotation or 0
		o.BackgroundColor3=c o.TextColor3=c o.Text=caption or ""
		o.TextTransparency=1-(alpha or 1)
		o.BackgroundTransparency=(caption or stroke) and 1 or 1-(alpha or 1)
		o:FindFirstChild("UICorner").CornerRadius=UDim.new(0,r or 0)
		local e=o:FindFirstChild("UIStroke")
		e.Enabled=stroke~=nil e.Thickness=stroke or 1 e.Color=c e.Transparency=1-(alpha or 1)
		o.Visible=true
		return o
	end

	local function dot(x,y,d,c,a,line)
		return rect(x,y,d,d,c,d,a,0,line)
	end
	local function say(s,x,y,c,w)
		rect(x or 146,y,w or 272,20,c or white,0,1,0,nil,s)
	end
	local function line(x,y,x2,y2,c,w,a)
		local dx,dy=x2-x,y2-y
		rect((x+x2)/2,(y+y2)/2,math.sqrt(dx^2+dy^2),w or 2,c,1,a,math.deg(math.atan2(dy,dx)))
	end
	local function cross(x,y,size,c)
		rect(x,y,size,2,c) rect(x,y,2,size,c)
	end
	local function stars(offset)
		for i=1,19 do dot((i*47+offset)%280+6,i*i*13%157+10,2,white,.6) end
	end
	local poseTime=0
	local function stagePaint(dt)
		local i=current
		box.Visible=i>2
		if i<=2 then
			if visible and not more and alpha>.95 and not openList and not edit then labStep[i](dt) end
			return
		end
		n=0
		if get("NoMotion") then dt=0 end
		clock+=dt
		local wave=math.sin(clock*3)
		local x,y=146,94
		stage.BackgroundColor3=bg
		if i==3 then
			if not get("PoseLock") then poseTime+=dt end
			if not get("PoseLock") and get("PoseSpin") then angle+=dt*get("PoseRate")*.04 end
			local t=(get("PoseAngle")-50)*math.pi/50+angle+(get("PoseOsc") and math.sin(poseTime*3)*.4 or 0)
			if get("PoseFlip") then t=-t end
			local r=22+get("PoseLength")*.5
			local px,py=x+math.sin(t)*r,y-math.cos(t)*r
			if get("Pose") then
				if get("PoseBase") then dot(x,y,140,soft,.55,1) end
				if get("PoseLines") then for j=1,12 do dot(x+70*math.sin(j*math.pi/6),y+70*math.cos(j*math.pi/6),4,white) end end
				if get("PoseAxis") then cross(x,y,18,white) end
				if get("PoseDir") then line(x,y,px,py,rose,3) dot(px,py,9,rose) end
				if get("PoseGlow") then dot(px,py,23,rose,.26) end
				if get("PoseDegrees") then say(round(math.deg(t)%360).."°",x,174,white) end
				if get("PoseSide") then say(math.sin(t)<0 and "L" or "R",math.sin(t)<0 and 32 or 260,y,rose,24) end
			else say("Preview off",x,y,soft) end
		elseif i==4 then
			if get("ShowPlayer") then
				local k=.63+get("BoxSize")*.004
				if get("PlayerFill") then rect(x,y,80*k,132*k,rose,3,get("FillAlpha")/100) end
				if get("Boxes") then rect(x,y,80*k,132*k,rose,3,1,0,1) end
				for _,s in ipairs({-1,1}) do
					if get("Corners") then
						for _,l in ipairs({-1,1}) do
							rect(x+s*36*k,y+l*69*k,16*k,2,white)
							rect(x+s*44*k,y+l*62*k,2,16*k,white)
						end
					end
					if get("Bones") then
						line(x,y-24*k,x+s*30*k,y+5*k,white,2)
						line(x,y+10*k,x+s*19*k,y+56*k,white,2)
					end
					if get("Joints") then dot(x+s*30*k,y+5*k,7,rose) dot(x+s*19*k,y+56*k,7,rose) end
				end
				dot(x,y-42*k,24*k,soft,1,get("PlayerOutline") and 2 or nil)
				if get("Bones") then line(x,y-30*k,x,y+10*k,white,2) end
				if get("Head") then dot(x,y-42*k,6,rose) end
				if get("Names") then say("Sample",x,12,white) end
				if get("Distance") then say("24 m",x,176,soft) end
				local h=132*k*get("PlayerHealth")/100
				if get("Health") and h>0 then rect(x-58*k,y+66*k-h/2,4,h,rgb(138,213,164),2) end
				if get("Armor") then rect(x+58*k,y+18*k,4,96*k,rgb(135,169,240),2) end
			else say("Preview off",x,y,soft) end
		elseif i==5 then
			if not get("Freeze") then weatherTime+=dt*(.5+get("FallSpeed")*.023) end
			local sky=get("DarkSky") and rgb(36,48,80) or rgb(125,179,225)
			if get("Sunset") then sky=sky:Lerp(rgb(243,144,108),.64) end
			stage.BackgroundColor3=bg:Lerp(sky,.25+get("Sky")*.0075)
			if get("Stars") then stars(0) end
			if get("Sun") then dot(217,44,38,rgb(255,222,166)) end
			if get("Clouds") then for j=1,3 do rect(24+j*54,17+j*18,83,14,white,7,.3) end end
			if get("Horizon") then rect(x,119,292,1,white,0,.6) end
			if get("Grid") then for j=1,7 do
				rect(x,120+j*j*1.4,292,1,white,0,.3)
				line(x+(j-4)*20,120,x+(j-4)*55,188,white,1,.25)
			end end
			if get("Fog") then rect(x,123,292,55,white,0,.55*get("FogLevel")/100) end
			for j=1,40 do
				local snow=j>20
				if get(snow and "Snow" or "Rain") then
					rect((j*47+(get("Wind") and 21*weatherTime or 0))%292,(j*71+weatherTime*(snow and 34 or 145))%188,snow and 3 or 1,snow and 3 or 11,white,2,.8)
				end
			end
		elseif i==6 then
			local gap=5+get("Gap")*.28+(get("Dynamic") and wave*4 or 0)
			local len=5+get("Length")*.32
			local c=get("Accent") and rose or white
			if get("Scope") then dot(x,y,210,black,.65,47) end
			if get("Safe") then rect(x,y,244,158,soft,3,.8,0,1) end
			if get("Guides") then for s=1,2 do rect(97*s,y,1,188,soft,0,.45) rect(x,63*s,292,1,soft,0,.45) end end
			if get("HLine") then rect(x,y,292,1,soft) end
			if get("Ring") then dot(x,y,gap*2+len,c,1,1) end
			if get("Center") then dot(x,y,4,c) end
			if get("Reticle") then
				for j=1,4 do
					local a=j*math.pi/2
					local xx,yy=x+math.cos(a)*(gap+len/2),y+math.sin(a)*(gap+len/2)
					local w=1+get("Thickness")*.05
					if get("Shadow") then rect(xx,yy,len+3,w+3,black,1,1,j*90) end
					rect(xx,yy,len,w,c,1,1,j*90)
					if get("Outer") then dot(x+math.cos(a)*(gap+len+8),y+math.sin(a)*(gap+len+8),4,c) end
				end
			end
			if get("Coords") then say("X 146   Y 94",x,173,soft) end
		elseif i==7 then
			say("Playback",x,40,rose)
			say(get("Particles") and (get("Still") and "Paused" or "Particles on") or "Particles off",x,84)
			say(get("FixPos") and "Window locked" or "Drag the logo to move",x,112,soft)
			say(playerGui:FindFirstChild("HATUI") and "Right Shift to toggle" or "Insert to toggle",x,149,white)
		elseif i==8 then
			if get("Spin") then spin=(spin+dt*get("SpinRate"))%360 end
			local c=get("Gold") and rgb(248,199,104) or rose
			if get("Blue") then c=c:Lerp(rgb(89,174,244),.76) end
			local w=28+get("ItemScale")*.45
			if get("Spark") then stars(clock*7) end
			if get("Frame") then rect(x,y,266,163,get("Rare") and c or soft,7,.65,0,1) end
			if get("Item") then
				rect(x,y,w,w,c,7,.7,spin+45)
				rect(x,y,w*.72,w*.72,white,5,get("Shine") and .6+wave*.36 or .6,spin+45,2)
				dot(x,y,w*.28,bg)
			end
			if get("Code") then say("#082",43,28,soft,49) end
			if get("Tag") then say("★",246,28,c,38) end
			if get("Name") then say(get("Rare") and "Prism  /  Rare" or "Prism",x,30,white) end
			if get("Quality") then rect(x,156,148,5,soft,2) rect(x-get("Wear")*.74,156,math.max(.1,148-get("Wear")*1.48),5,c,2) end
		elseif i==9 then
			say(message,x,40,rose)
			say("A     "..(slots.A and "Saved" or "Empty"),x,81)
			say("B     "..(slots.B and "Saved" or "Empty"),x,111)
			say("Profiles last until you leave",x,154,soft)
		end
		for j=n+1,#nodes do nodes[j].Visible=false end
	end

	local rng=Random.new()
	local dots={}
	for i=1,49 do
		local d=surface(particleLayer,"Particle"..i,0,0,0,0,accent,4)
		d.AnchorPoint=vec(.5,.5)
		d.BackgroundTransparency=128/255
		dots[i]={view=d}
	end
	local function particles(dt,vp)
		particleLayer.Visible=groups.Particles.value and not get("NoMotion")
		if not particleLayer.Visible then return end
		local origin=win.AbsolutePosition
		local k=scale.Scale
		for _,d in ipairs(dots) do
			if not d.pos then
				d.pos=vec(rng:NextInteger(1,math.max(1,math.floor(vp.X))),15)
				d.speed=rng:NextInteger(1,25)
				d.radius=rng:NextInteger(1,3)
				d.target=vec(rng:NextInteger(0,math.max(0,math.floor(vp.X)-1)),vp.Y*2)
			end
			local diameter=d.radius*(get("SmallDots") and 1 or 2)
			d.view.Size=at(diameter,diameter)
			d.view.BackgroundTransparency=get("SoftDots") and .84 or .6
			d.pos=d.pos:Lerp(d.target,math.min(1,dt*d.speed/60))
			local x,y=(d.pos.X-origin.X)/k,(d.pos.Y-origin.Y)/k
			d.view.Visible=x>=-3 and x<=841 and y>=-3 and y<=538
			if d.view.Visible then d.view.Position=at(x,y) end
			if d.pos.Y>vp.Y then d.pos=nil end
		end
	end
	local lastVP,stageTime,lastStage=nil,0,nil
	listen(Run.RenderStepped,function(dt)
		local vp=viewSize()
		if vp.X<=0 or vp.Y<=0 then return end
		if lastVP~=vp then
			lastVP=vp
			clearInput()
			resize(vp)
		end
		alpha=(get("NoFade") or get("NoMotion")) and (visible and 1 or 0) or clamp(alpha+3*dt*(visible and 1 or -1),0,1)
		win.BackgroundTransparency=.42*(1-get("Solid")/100)
		account.Visible=get("ShowAccount")
		wordmark.Visible=get("ShowLogo")
		logoArt.Visible=get("ShowLogo")
		logoToggle.Text=get("ShowLogo") and "" or "Minimize"
		win.GroupTransparency=1-alpha
		blur.Size=BLUR_SIZE*alpha
		blur.Enabled=blur.Size>0
		win.Visible=alpha>.01
		if not win.Visible then stageTime=0 return end
		local speed=get("NoMotion") and 5 or dt*(.25+.015*get("HoverSpeed"))
		for _,update in ipairs(updates) do update(speed) end
		stageTime+=dt
		if stageTime>=1/30 or lastStage~=current then lastStage=current stagePaint(stageTime) stageTime=0 end
		particles(get("Still") and 0 or dt*(.2+.016*get("Speed")),vp)
	end)
end

-- Embedded artwork and masks
local regions={
	["#logo_one"]={2,2,120,25,0},
	["#logo_two"]={126,2,85,98,0},
	["#user"]={215,2,28,28,0},
	["#check"]={247,2,40,40,0},
	["#arrow"]={291,2,32,32,0},
	["Enable Particles"]={327,2,192,40,2},
	["Fov"]={523,2,48,40,2},
	["Autofire"]={575,2,100,40,2},
	["Autowall"]={679,2,110,40,2},
	["Silent aim"]={793,2,124,40,2},
	["Quick peek"]={2,104,136,40,2},
	["Lag Peek"]={142,104,110,40,2},
	["Hide Shots"]={256,104,130,40,2},
	["Double Tab"]={390,104,140,40,2},
	["Automatic stop"]={534,104,188,40,2},
	["Hitchance"]={726,104,126,40,2},
	["Hitchance value"]={2,148,196,40,2},
	["Damage value"]={202,148,180,40,2},
	["Damage override value"]={386,148,280,40,2},
	["Prefer a pont"]={670,148,156,40,2},
	["Prefer body aim"]={830,148,192,40,2},
	["ignore limbs when moving"]={2,192,314,40,2},
	["Override config"]={320,192,196,42,2},
	["General"]={520,192,106,42,2},
	["Exploits"]={630,192,100,42,2},
	["Accuracy"]={734,192,126,42,2},
	["Misc"]={864,192,64,42,2},
	["@r"]={932,192,44,44,2},
	["Legit Bot"]={2,240,126,46,2},
	["@e"]={132,240,44,44,2},
	["Rage Bot"]={180,240,132,46,2},
	["@a"]={316,240,44,44,2},
	["Anti-Aims"]={364,240,148,46,2},
	["@x"]={516,240,44,44,2},
	["Players"]={564,240,108,46,2},
	["@w"]={676,240,44,44,2},
	["World"]={724,240,90,46,2},
	["@v"]={818,240,44,44,2},
	["View"]={866,240,74,46,2},
	["@z"]={944,240,44,44,2},
	["Main"]={2,290,76,46,2},
	["@s"]={82,290,44,44,2},
	["Inventory"]={130,290,138,46,2},
	["@c"]={272,290,44,44,2},
	["Configs"]={320,290,114,46,2},
	["Aimbot"]={438,290,98,42,2},
	["Visuals"]={540,290,96,42,2},
	["Miscellaneous"]={640,290,184,42,2},
	["bouy"]={828,290,68,40,2},
	["Till: "]={900,290,52,40,2},
	["25.09.2023"]={2,340,132,40,2},
	["Auto Snipers (G3SG1, SCAR-20, SC...)"]={138,340,426,40,2},
	["Types"]={568,340,76,40,2},
	["Type"]={648,340,64,40,2},
	["Select"]={716,340,80,40,2},
	["Combo"]={800,340,96,40,2},
	["0%"]={900,340,42,40,2},
	["1%"]={946,340,36,40,2},
	["2%"]={2,384,40,40,2},
	["3%"]={46,384,40,40,2},
	["4%"]={90,384,42,40,2},
	["5%"]={136,384,42,40,2},
	["6%"]={182,384,42,40,2},
	["7%"]={228,384,40,40,2},
	["8%"]={272,384,42,40,2},
	["9%"]={318,384,42,40,2},
	["10%"]={364,384,50,40,2},
	["11%"]={418,384,44,40,2},
	["12%"]={466,384,48,40,2},
	["13%"]={518,384,48,40,2},
	["14%"]={570,384,50,40,2},
	["15%"]={624,384,50,40,2},
	["16%"]={678,384,50,40,2},
	["17%"]={732,384,48,40,2},
	["18%"]={784,384,50,40,2},
	["19%"]={838,384,50,40,2},
	["20%"]={892,384,54,40,2},
	["21%"]={950,384,48,40,2},
	["22%"]={2,428,54,40,2},
	["23%"]={60,428,54,40,2},
	["24%"]={118,428,56,40,2},
	["25%"]={178,428,54,40,2},
	["26%"]={236,428,56,40,2},
	["27%"]={296,428,54,40,2},
	["28%"]={354,428,54,40,2},
	["29%"]={412,428,54,40,2},
	["30%"]={470,428,56,40,2},
	["31%"]={530,428,48,40,2},
	["32%"]={582,428,54,40,2},
	["33%"]={640,428,54,40,2},
	["34%"]={698,428,56,40,2},
	["35%"]={758,428,56,40,2},
	["36%"]={818,428,56,40,2},
	["37%"]={878,428,54,40,2},
	["38%"]={936,428,56,40,2},
	["39%"]={2,472,56,40,2},
	["40%"]={62,472,56,40,2},
	["41%"]={122,472,50,40,2},
	["42%"]={176,472,56,40,2},
	["43%"]={236,472,56,40,2},
	["44%"]={296,472,56,40,2},
	["45%"]={356,472,56,40,2},
	["46%"]={416,472,56,40,2},
	["47%"]={476,472,54,40,2},
	["48%"]={534,472,56,40,2},
	["49%"]={594,472,56,40,2},
	["50%"]={654,472,56,40,2},
	["51%"]={714,472,50,40,2},
	["52%"]={768,472,54,40,2},
	["53%"]={826,472,56,40,2},
	["54%"]={886,472,56,40,2},
	["55%"]={946,472,56,40,2},
	["56%"]={2,516,56,40,2},
	["57%"]={62,516,54,40,2},
	["58%"]={120,516,56,40,2},
	["59%"]={180,516,56,40,2},
	["60%"]={240,516,56,40,2},
	["61%"]={300,516,50,40,2},
	["62%"]={354,516,56,40,2},
	["63%"]={414,516,56,40,2},
	["64%"]={474,516,56,40,2},
	["65%"]={534,516,56,40,2},
	["66%"]={594,516,56,40,2},
	["67%"]={654,516,54,40,2},
	["68%"]={712,516,56,40,2},
	["69%"]={772,516,56,40,2},
	["70%"]={832,516,54,40,2},
	["71%"]={890,516,48,40,2},
	["72%"]={942,516,54,40,2},
	["73%"]={2,560,54,40,2},
	["74%"]={60,560,54,40,2},
	["75%"]={118,560,54,40,2},
	["76%"]={176,560,54,40,2},
	["77%"]={234,560,52,40,2},
	["78%"]={290,560,54,40,2},
	["79%"]={348,560,54,40,2},
	["80%"]={406,560,56,40,2},
	["81%"]={466,560,50,40,2},
	["82%"]={520,560,54,40,2},
	["83%"]={578,560,56,40,2},
	["84%"]={638,560,56,40,2},
	["85%"]={698,560,56,40,2},
	["86%"]={758,560,56,40,2},
	["87%"]={818,560,54,40,2},
	["88%"]={876,560,56,40,2},
	["89%"]={936,560,56,40,2},
	["90%"]={2,604,56,40,2},
	["91%"]={62,604,50,40,2},
	["92%"]={116,604,54,40,2},
	["93%"]={174,604,56,40,2},
	["94%"]={234,604,56,40,2},
	["95%"]={294,604,56,40,2},
	["96%"]={354,604,56,40,2},
	["97%"]={414,604,54,40,2},
	["98%"]={472,604,56,40,2},
	["99%"]={532,604,56,40,2},
	["100%"]={592,604,64,40,2},
}
local masks={
	["#logo_one"]={{0,0,2,1},{16,0,3,1},{29,0,3,1},{33,0,13,1},{55,0,2,1},{60,0,13,1},{81,0,2,1},{102,0,1,1},{108,0,2,1},{0,1,3,1},{15,1,4,1},{28,1,4,1},{33,1,13,1},{55,1,3,1},{60,1,13,1},{81,1,3,1},{101,1,3,1},{107,1,3,1},{0,2,4,1},{15,2,4,1},{28,2,4,1},{34,2,12,1},{55,2,4,1},{61,2,12,1},{81,2,4,1},{101,2,4,1},{107,2,4,1},{0,3,4,1},{14,3,5,1},{27,3,5,1},{40,3,6,1},{55,3,4,1},{68,3,5,1},{81,3,4,1},{100,3,5,1},{107,3,4,1},{0,4,5,1},{14,4,5,1},{27,4,5,1},{41,4,5,1},{55,4,4,1},{68,4,5,1},{81,4,4,1},{100,4,5,1},{107,4,5,1},{0,5,5,1},{14,5,5,1},{27,5,5,1},{41,5,5,1},{55,5,4,1},{68,5,5,1},{81,5,4,1},{99,5,5,1},{107,5,5,1},{0,6,5,1},{14,6,5,1},{27,6,5,1},{41,6,5,1},{55,6,4,1},{69,6,4,1},{81,6,4,1},{99,6,5,1},{108,6,5,1},{0,7,5,1},{14,7,5,1},{27,7,5,1},{41,7,5,1},{55,7,4,1},{70,7,3,1},{81,7,4,1},{99,7,5,1},{108,7,5,1},{0,8,5,1},{14,8,5,1},{27,8,5,1},{41,8,5,1},{55,8,4,1},{71,8,2,1},{81,8,4,1},{98,8,5,1},{109,8,4,1},{0,9,5,1},{14,9,5,1},{27,9,5,1},{41,9,5,1},{55,9,4,1},{81,9,4,1},{98,9,5,1},{109,9,5,1},{0,10,5,1},{8,10,11,1},{27,10,5,1},{41,10,5,1},{55,10,4,1},{62,10,9,1},{81,10,4,1},{97,10,5,1},{110,10,4,1},{0,11,5,1},{7,11,12,1},{27,11,5,1},{41,11,5,1},{55,11,4,1},{61,11,10,1},{81,11,4,1},{97,11,5,1},{110,11,5,1},{0,12,5,1},{6,12,13,1},{27,12,5,1},{41,12,5,1},{55,12,4,1},{61,12,9,1},{81,12,4,1},{96,12,5,1},{104,12,11,1},{0,13,5,1},{7,13,12,1},{27,13,5,1},{41,13,5,1},{55,13,4,1},{61,13,8,1},{81,13,4,1},{96,13,5,1},{103,13,13,1},{0,14,5,1},{14,14,5,1},{27,14,5,1},{41,14,5,1},{55,14,4,1},{81,14,4,1},{96,14,5,1},{102,14,14,1},{0,15,5,1},{14,15,5,1},{27,15,5,1},{41,15,5,1},{55,15,4,1},{71,15,2,1},{81,15,4,1},{95,15,5,1},{103,15,14,1},{0,16,5,1},{14,16,5,1},{27,16,5,1},{41,16,5,1},{55,16,4,1},{70,16,3,1},{81,16,4,1},{95,16,5,1},{112,16,5,1},{0,17,5,1},{14,17,5,1},{27,17,5,1},{41,17,5,1},{55,17,4,1},{69,17,4,1},{81,17,4,1},{94,17,5,1},{113,17,5,1},{0,18,5,1},{14,18,5,1},{27,18,5,1},{41,18,5,1},{55,18,4,1},{69,18,4,1},{81,18,4,1},{94,18,5,1},{113,18,5,1},{0,19,5,1},{14,19,5,1},{27,19,5,1},{41,19,5,1},{55,19,4,1},{68,19,5,1},{81,19,4,1},{94,19,4,1},{114,19,5,1},{0,20,5,1},{14,20,5,1},{27,20,6,1},{41,20,5,1},{55,20,4,1},{68,20,5,1},{81,20,4,1},{93,20,5,1},{114,20,5,1},{0,21,5,1},{14,21,5,1},{27,21,11,1},{41,21,5,1},{55,21,4,1},{61,21,12,1},{81,21,4,1},{94,21,4,1},{115,21,4,1},{1,22,4,1},{14,22,4,1},{27,22,12,1},{41,22,4,1},{56,22,3,1},{61,22,12,1},{82,22,3,1},{94,22,3,1},{115,22,3,1},{2,23,3,1},{14,23,3,1},{28,23,11,1},{41,23,3,1},{57,23,2,1},{60,23,13,1},{83,23,2,1},{95,23,2,1},{116,23,1,1}},
	["#logo_two"]={{27,23,2,1},{29,23,19,2},{48,23,3,1},{24,24,1,1},{25,24,1,2},{26,24,26,3},{52,24,1,2},{53,24,1,1},{23,25,1,1},{24,25,30,3},{54,25,1,2},{55,25,1,1},{23,26,1,2},{24,26,32,3},{56,26,1,2},{22,27,1,1},{23,27,34,3},{57,27,1,2},{58,27,1,1},{22,28,1,1},{23,28,35,3},{58,28,1,2},{22,29,1,2},{23,29,36,3},{59,29,1,1},{22,30,1,2},{23,30,36,3},{59,30,1,2},{22,31,1,2},{23,31,36,3},{59,31,1,2},{22,32,9,1},{31,32,16,2},{47,32,13,3},{32,33,17,1},{49,33,11,3},{32,34,18,1},{50,34,10,3},{32,35,18,1},{50,35,1,2},{51,35,9,3},{61,35,2,1},{31,36,20,1},{51,36,8,3},{59,36,1,2},{61,36,2,1},{31,37,20,1},{51,37,8,3},{59,37,1,2},{61,37,1,2},{62,37,1,1},{31,38,20,1},{51,38,8,3},{59,38,1,1},{61,38,1,3},{62,38,1,2},{31,39,19,1},{50,39,1,2},{51,39,7,3},{58,39,1,2},{59,39,2,1},{61,39,1,3},{62,39,1,2},{31,40,19,1},{50,40,1,2},{51,40,6,3},{57,40,1,2},{58,40,2,1},{60,40,1,2},{61,40,1,3},{62,40,1,2},{30,41,20,1},{50,41,6,3},{56,41,1,2},{57,41,2,1},{59,41,1,2},{60,41,2,3},{62,41,1,2},{30,42,20,1},{50,42,3,3},{53,42,2,2},{55,42,4,1},{59,42,3,3},{62,42,1,1},{29,43,28,1},{57,43,1,2},{58,43,4,3},{62,43,1,1},{29,44,26,1},{55,44,1,2},{56,44,6,3},{29,45,4,1},{33,45,20,2},{53,45,8,3},{61,45,1,2},{27,46,1,1},{28,46,1,2},{29,46,32,3},{61,46,1,1},{26,47,1,1},{27,47,33,3},{60,47,1,2},{25,48,1,1},{26,48,34,3},{60,48,1,1},{25,49,1,2},{26,49,33,3},{59,49,1,2},{25,50,34,3},{59,50,1,1},{24,51,1,1},{25,51,33,3},{58,51,1,1},{24,52,1,1},{25,52,32,3},{57,52,1,1},{24,53,1,2},{25,53,30,3},{55,53,1,2},{56,53,1,1},{24,54,1,2},{25,54,28,3},{53,54,1,2},{54,54,1,1},{24,55,1,2},{25,55,25,3},{50,55,2,2},{52,55,1,1},{24,56,1,2},{25,56,11,3},{36,56,11,2},{47,56,3,1},{24,57,1,2},{25,57,5,3},{30,57,2,2},{32,57,16,1},{24,58,1,2},{25,58,2,3},{27,58,1,2},{28,58,4,1},{32,58,3,2},{35,58,12,1},{24,59,2,2},{26,59,3,1},{29,59,1,2},{30,59,5,3},{35,59,1,2},{36,59,10,1},{24,60,1,2},{25,60,3,1},{28,60,7,3},{35,60,1,2},{36,60,8,1},{26,61,1,1},{27,61,8,3},{35,61,1,2},{36,61,7,1},{25,62,1,1},{26,62,9,3},{35,62,1,2},{36,62,5,1},{25,63,1,2},{26,63,9,3},{35,63,1,2},{36,63,4,1},{25,64,1,2},{26,64,9,3},{35,64,1,2},{36,64,1,1},{24,65,1,1},{25,65,10,3},{35,65,1,2},{24,66,1,1},{25,66,10,3},{35,66,1,2},{24,67,1,1},{25,67,10,3},{35,67,1,2},{24,68,1,1},{25,68,10,3},{35,68,1,2},{24,69,1,1},{25,69,10,3},{35,69,1,2},{24,70,1,1},{25,70,10,3},{35,70,1,1},{24,71,1,1},{25,71,9,3},{34,71,1,1},{24,72,1,1},{25,72,7,3},{32,72,1,2},{33,72,1,1},{24,73,1,1},{25,73,5,3},{30,73,1,2},{31,73,1,1},{24,74,5,1}},
	["#user"]={{10,0,1,2},{11,0,1,1},{12,0,6,2},{7,1,4,2},{11,1,1,1},{12,1,9,2},{6,2,16,2},{4,3,6,3},{10,3,2,2},{12,3,11,3},{4,4,4,3},{8,4,4,2},{12,4,11,3},{23,4,1,2},{24,4,1,3},{3,5,5,3},{8,5,1,2},{9,5,2,3},{11,5,1,2},{12,5,11,3},{23,5,1,2},{24,5,1,3},{2,6,10,3},{12,6,1,2},{13,6,6,3},{19,6,1,4},{20,6,3,3},{23,6,1,2},{24,6,2,3},{1,7,3,2},{4,7,5,3},{9,7,1,2},{10,7,2,3},{12,7,1,2},{13,7,10,3},{23,7,1,2},{24,7,3,3},{1,8,2,2},{3,8,3,1},{6,8,1,2},{7,8,16,3},{23,8,1,2},{24,8,3,3},{1,9,1,2},{2,9,1,3},{3,9,1,2},{4,9,1,1},{5,9,1,2},{6,9,2,1},{8,9,2,2},{10,9,1,4},{11,9,12,3},{23,9,1,2},{24,9,3,3},{0,10,2,2},{2,10,1,3},{3,10,1,2},{4,10,2,3},{6,10,1,2},{7,10,3,1},{10,10,12,3},{22,10,3,2},{25,10,1,3},{26,10,2,2},{0,11,1,2},{1,11,5,3},{6,11,1,4},{7,11,2,2},{9,11,2,1},{11,11,1,2},{12,11,2,3},{14,11,5,4},{19,11,1,3},{20,11,1,4},{21,11,1,3},{22,11,1,2},{23,11,4,3},{27,11,1,2},{0,12,2,2},{2,12,1,3},{3,12,1,2},{4,12,4,3},{8,12,4,2},{12,12,10,3},{22,12,1,2},{23,12,1,3},{24,12,1,2},{25,12,1,3},{26,12,2,2},{0,13,2,2},{2,13,1,3},{3,13,2,2},{5,13,1,1},{6,13,1,2},{7,13,3,3},{10,13,1,4},{11,13,13,3},{24,13,1,2},{25,13,1,3},{26,13,2,2},{0,14,2,2},{2,14,2,3},{4,14,2,2},{6,14,1,1},{7,14,1,2},{8,14,11,3},{19,14,2,2},{21,14,2,1},{23,14,1,2},{24,14,1,1},{25,14,3,2},{0,15,2,2},{2,15,2,3},{4,15,1,2},{5,15,14,3},{19,15,2,2},{21,15,2,1},{23,15,1,2},{24,15,4,1},{0,16,2,2},{2,16,2,3},{4,16,1,2},{5,16,13,3},{18,16,3,4},{21,16,1,3},{22,16,1,4},{23,16,2,3},{25,16,2,1},{27,16,1,2},{0,17,2,2},{2,17,13,3},{15,17,1,2},{16,17,8,3},{24,17,1,2},{25,17,1,1},{26,17,2,2},{1,18,1,2},{2,18,2,3},{4,18,1,2},{5,18,17,3},{22,18,1,2},{23,18,1,1},{24,18,3,2},{1,19,1,2},{2,19,4,3},{6,19,5,4},{11,19,12,3},{23,19,4,2},{1,20,1,2},{2,20,5,3},{7,20,1,2},{8,20,12,3},{20,20,1,2},{21,20,2,3},{23,20,4,2},{2,21,21,3},{23,21,3,2},{3,22,2,3},{5,22,1,2},{6,22,16,3},{22,22,3,2},{3,23,4,2},{7,23,7,3},{14,23,1,2},{15,23,1,1},{16,23,1,2},{17,23,4,3},{21,23,3,2},{5,24,3,2},{8,24,12,3},{20,24,4,2},{6,25,3,2},{9,25,7,3},{16,25,6,2},{7,26,11,2},{18,26,3,1},{10,27,4,2},{14,27,4,1}},
	["@r"]={{5,4,3,1},{14,4,3,1},{5,5,3,1},{14,5,3,1},{5,6,3,1},{14,6,3,1},{5,7,12,1},{5,8,12,1},{5,9,3,1},{10,9,2,1},{14,9,3,1},{5,10,3,1},{10,10,2,1},{14,10,3,1},{5,11,12,1},{5,12,12,1},{5,13,12,1},{5,14,12,1},{5,15,12,1},{5,16,12,1},{5,17,12,1}},
	["@e"]={{11,5,1,1},{10,6,3,1},{9,7,4,1},{8,8,4,1},{9,9,4,1},{9,10,4,1},{8,11,4,1},{9,12,3,1},{9,13,4,1},{9,14,4,1},{8,15,4,1},{9,16,2,1}},
	["@a"]={{5,4,2,1},{10,4,2,1},{5,5,2,1},{9,5,4,1},{5,6,3,1},{10,6,2,1},{6,7,7,1},{7,8,7,1},{8,9,7,1},{9,10,7,1},{9,11,4,1},{15,11,2,1},{9,12,4,1},{15,12,2,1},{9,13,4,1},{9,14,4,1},{9,15,4,1},{9,16,4,1},{9,17,4,1},{9,18,4,1}},
	["@x"]={{7,5,3,1},{12,5,3,1},{6,6,5,1},{13,6,3,1},{6,7,6,1},{13,7,3,1},{6,8,6,1},{13,8,3,1},{6,9,6,1},{13,9,3,1},{6,10,5,1},{13,10,3,1},{8,11,2,1},{13,11,1,1},{5,12,7,1},{15,12,2,1},{3,13,11,1},{15,13,4,1},{3,14,12,1},{16,14,3,1},{2,15,13,1},{16,15,4,1},{2,16,13,1},{16,16,4,1},{3,17,12,1},{16,17,3,1}},
	["@w"]={{9,2,4,1},{6,3,10,1},{5,4,12,1},{4,5,6,1},{13,5,5,1},{3,6,6,1},{14,6,5,1},{3,7,6,1},{13,7,3,1},{17,7,2,1},{2,8,6,1},{14,8,1,1},{17,8,3,1},{2,9,5,1},{13,9,7,1},{2,10,2,1},{5,10,4,1},{13,10,7,1},{2,11,2,1},{5,11,5,1},{13,11,7,1},{2,12,2,1},{5,12,6,1},{14,12,6,1},{2,13,2,1},{5,13,6,1},{15,13,5,1},{2,14,3,1},{6,14,5,1},{15,14,5,1},{3,15,2,1},{7,15,3,1},{15,15,4,1},{3,16,7,1},{15,16,4,1},{4,17,5,1},{14,17,4,1},{5,18,12,1},{7,19,8,1},{9,20,4,1}},
	["@v"]={{8,6,6,1},{6,7,10,1},{4,8,5,1},{10,8,8,1},{3,9,5,1},{9,9,10,1},{2,10,3,1},{6,10,2,1},{9,10,7,1},{17,10,3,1},{2,11,2,1},{6,11,10,1},{18,11,2,1},{2,12,2,1},{7,12,8,1},{18,12,2,1},{2,13,3,1},{7,13,8,1},{17,13,3,1},{3,14,3,1},{8,14,6,1},{16,14,3,1},{4,15,4,1},{14,15,4,1},{6,16,10,1},{8,17,6,1}},
	["@z"]={{10,2,2,1},{9,3,4,1},{5,4,2,1},{9,4,4,1},{15,4,2,1},{4,5,14,1},{4,6,14,1},{4,7,14,1},{5,8,5,1},{12,8,5,1},{3,9,5,1},{13,9,6,1},{2,10,6,1},{14,10,6,1},{2,11,6,1},{14,11,6,1},{2,12,6,1},{14,12,6,1},{4,13,5,1},{13,13,5,1},{5,14,12,1},{4,15,14,1},{4,16,14,1},{4,17,14,1},{5,18,1,1},{9,18,4,1},{16,18,1,1},{9,19,4,1},{10,20,2,1}},
	["@s"]={{6,6,2,1},{5,7,4,1},{6,8,4,1},{7,9,4,1},{8,10,4,1},{9,11,4,1},{10,12,4,1},{11,13,4,1},{12,14,3,1},{13,15,3,1}},
	["@c"]={{10,5,2,1},{8,6,6,1},{7,7,2,1},{13,7,2,1},{4,8,4,1},{14,8,4,1},{3,9,2,1},{17,9,2,1},{2,10,2,1},{18,10,2,1},{2,11,1,1},{19,11,1,1},{2,12,1,1},{19,12,1,1},{2,13,2,1},{18,13,2,1},{3,14,2,1},{6,14,2,1},{14,14,2,1},{17,14,2,1},{4,15,6,1},{12,15,6,1},{8,16,6,1}},
}
build(table.concat({
	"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",
}),regions,masks)
--[[
The MIT License (MIT)

Copyright (c) 2014-2022 Omar Cornut

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

]]
