local WindUI
for _,u in ipairs({"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua","https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"}) do local ok,lib=pcall(function() return loadstring(game:HttpGet(u))() end) if ok and type(lib)=="table" then WindUI=lib break end end
if not WindUI then return end

local Players,RunService,Lighting,Stats,HttpService,ReplicatedStorage,TweenService,UIS,CoreGui=game:GetService("Players"),game:GetService("RunService"),game:GetService("Lighting"),game:GetService("Stats"),game:GetService("HttpService"),game:GetService("ReplicatedStorage"),game:GetService("TweenService"),game:GetService("UserInputService"),game:GetService("CoreGui")
local LP,PLACE_ID=Players.LocalPlayer,126509999114328
if getgenv and getgenv().ProHubCleanup then pcall(getgenv().ProHubCleanup) end

local alive,conns=true,{}
local activeGrabPart=nil
local function bind(s,f) local c=s:Connect(f) table.insert(conns,c) return c end
local function make(cls,p,par) local i=Instance.new(cls) for k,v in pairs(p) do i[k]=v end if par then i.Parent=par end return i end
local function getRoot(c) return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso") or c.PrimaryPart or c:FindFirstChildWhichIsA("BasePart")) end
local function extractGrabbedPart(model)
	for _,d in ipairs(model:GetDescendants()) do
		if d:IsA("WeldConstraint") or d:IsA("Weld") then
			for _,p in ipairs({d.Part0,d.Part1}) do
				if p and p:IsA("BasePart") and not p:IsDescendantOf(model) and (not LP.Character or not p:IsDescendantOf(LP.Character)) then
					return p
				end
			end
		end
	end
	return nil
end
local function parseCol(c,fb)
	if typeof(c)=="Color3" then return c end
	if type(c)=="table" then
		if typeof(c.Color)=="Color3" then return c.Color end if typeof(c.Value)=="Color3" then return c.Value end if typeof(c[1])=="Color3" then return c[1] end
		local r,g,b=c.R or c.r,c.G or c.g,c.B or c.b
		if type(r)=="number" and type(g)=="number" and type(b)=="number" then return (r>1 or g>1 or b>1) and Color3.fromRGB(r,g,b) or Color3.new(r,g,b) end
	end
	return fb
end

local hudParent=(function()
	if type(gethui)=="function" then local ok,u=pcall(gethui) if ok and typeof(u)=="Instance" then return u end end
	local ok=pcall(function() local p=Instance.new("Folder") p.Parent=CoreGui p:Destroy() end)
	return ok and CoreGui or LP:WaitForChild("PlayerGui")
end)()
for _,r in ipairs({hudParent,CoreGui,LP:FindFirstChild("PlayerGui")}) do if r then for _,n in ipairs({"ProHubEspOverlay"}) do local o=r:FindFirstChild(n) if o then o:Destroy() end end end end

local execName=(function()
	for _,fn in ipairs({identifyexecutor,getexecutorname,get_executor_name}) do
		if type(fn)=="function" then local ok,n=pcall(fn) if ok and type(n)=="string" and n~="" then local t=n:match("^%s*(.-)%s*$") return t:lower():find("arceus",1,true) and "Arceus X" or t end end
	end
	return "Unknown"
end)()

local WHITE=Color3.fromRGB(255,255,255)
local TINT_DEFAULT=Color3.fromRGB(117,82,148)
local st={
	showComments=false,notifications=true,
	powerFling=false,powerFlingPower=500,
	dildo=false,dildoLength=12,
	fpsBoost=false,fullbright=false,noFog=false,customFov=false,fov=70,thirdPerson=false,
	magicCircle=false,magicCircleColor=WHITE,
	aura=false,auraColor=WHITE,
	jumpCircle=false,jumpCircleColor=WHITE,
	worldTint=false,worldTintColor=TINT_DEFAULT,
	customGrabTrail=false,grabTrailColor=WHITE,
	customPallet=false,palletColor=WHITE,
	espBox=false,espStyle="Corner",espColor=WHITE,espOpacity=100,espFill=false,espHealth=true,espNames=false,espDistance=false,espMaxDist=500,
	espLines=false,lineColor=WHITE,lineThickness=1.5,lineOpacity=85,
	fly=false,flySpeed=60,walkSpeed=16,jumpPower=50,infJump=false,noclip=false
}

pcall(function()
	if type(hookmetamethod)=="function" then
		local oldIdx
		oldIdx=hookmetamethod(game,"__index",function(self,k)
			if not checkcaller() and typeof(self)=="Instance" and self:IsA("Humanoid") and LP.Character and self:IsDescendantOf(LP.Character) then
				if k=="WalkSpeed" and st.walkSpeed~=16 then return 16 end
				if k=="JumpPower" and st.jumpPower~=50 then return 50 end
				if k=="PlatformStand" and st.fly then return false end
			end
			return oldIdx(self,k)
		end)
	end
end)

pcall(function() WindUI:AddTheme({Name="ProHubDark",Accent="#FFFFFF",Dialog="#0A0A0D",Outline="#22222A",Text="#F2F2F7",Placeholder="#8A8A98",Background="#07070A",Button="#131318",Icon="#FFFFFF"}) end)
local Window=WindUI:CreateWindow({Title="ProHub",Icon="zap",Author="99 Nights In The Forest",Folder="ProHub",Size=UDim2.fromOffset(560,400),MinSize=Vector2.new(440,300),Transparent=true,Theme="ProHubDark",SideBarWidth=160,HasOutline=true})
pcall(function() Window:EditOpenButton({Title="ProHub",Icon="zap",CornerRadius=UDim.new(1,0),StrokeThickness=1.5,Color=ColorSequence.new(Color3.fromRGB(8,8,10),Color3.fromRGB(18,18,22)),OnlyMobile=false,Enabled=true,Draggable=true}) end)
local function notify(m,d) if st.notifications then pcall(function() WindUI:Notify({Title="ProHub",Content=m,Duration=d or 2}) end) end end

local MainTab,CombatTab,VisualsTab,MiscTab,PlayerTab,SettingsTab=Window:Tab({Title="Main",Icon="house"}),Window:Tab({Title="Combat",Icon="swords"}),Window:Tab({Title="Visuals",Icon="eye"}),Window:Tab({Title="Misc",Icon="layers"}),Window:Tab({Title="Player",Icon="user"}),Window:Tab({Title="Settings",Icon="settings"})

local regItems,cfgControls={},{}
local function findCard(t)
	local roots={CoreGui,LP:FindFirstChild("PlayerGui")}
	if type(gethui)=="function" then local ok,h=pcall(gethui) if ok and typeof(h)=="Instance" then table.insert(roots,1,h) end end
	for _,r in ipairs(roots) do if r then for _,o in ipairs(r:GetDescendants()) do if o:IsA("TextLabel") and o.Text==t then local cur=o.Parent while cur and cur.Parent do if cur.Parent:IsA("ScrollingFrame") then return cur,o end cur=cur.Parent end end end end end
end
local function updateCard(it)
	local el=it.elem pcall(function() if el.SetTitle then el:SetTitle(it.title) end end) if not it.desc then return end
	if st.showComments then pcall(function() if el.SetDesc then el:SetDesc(it.desc) end end) end
	local card,lbl=it.card,it.lbl if not card or not card.Parent then card,lbl=findCard(it.title) it.card,it.lbl=card,lbl end if not card then return end
	local usc=card:FindFirstChildOfClass("UISizeConstraint") if it.minY==nil then it.minY=usc and usc.MinSize.Y or 0 it.auto=card.AutomaticSize it.sz=card.Size end
	local uiD=type(el)=="table" and type(el.UIElements)=="table" and el.UIElements.Desc or nil
	if typeof(uiD)=="Instance" and uiD:IsA("TextLabel") then uiD.Visible=st.showComments
	else for _,d in ipairs(card:GetDescendants()) do if d:IsA("TextLabel") and d~=lbl and not d:FindFirstAncestorWhichIsA("GuiButton") and (d.Text=="" or d.Text==it.desc) then d.Visible=st.showComments end end end
	if st.showComments then if usc then usc.MinSize=Vector2.new(usc.MinSize.X,it.minY) end card.AutomaticSize,card.Size=it.auto,it.sz
	else if usc then usc.MinSize=Vector2.new(usc.MinSize.X,0) end card.AutomaticSize=Enum.AutomaticSize.Y end
end
local function reg(e,t,d) table.insert(regItems,{elem=e,title=t,desc=d}) end
local function refreshUI() for _,it in ipairs(regItems) do updateCard(it) end end
local function numVal(v,fb) return type(v)=="number" and v or (type(v)=="table" and tonumber(v.Value or v.Default or v.Current) or fb) end
local function addTog(tab,k,t,d,def,fn,noCfg)
	local el=tab:Toggle({Title=t,Value=def,Callback=function(v) local b=v and true or false if k then st[k]=b end if fn then fn(b) end end}) reg(el,t,d)
	if k and not noCfg then cfgControls[k]={kind="bool",get=function() return st[k] end,set=function(v) st[k]=v pcall(function() el:Set(v) end) if fn then fn(v) end end} end return el
end
local function addSld(tab,k,t,d,mn,mx,df,sp,fn)
	local el=tab:Slider({Title=t,Step=sp,Value={Min=mn,Max=mx,Default=df},Callback=function(v) local n=numVal(v,df) st[k]=n if fn then fn(n) end end}) reg(el,t,d)
	cfgControls[k]={kind="num",get=function() return st[k] end,set=function(v) st[k]=v pcall(function() el:Set(v) end) if fn then fn(v) end end} return el
end
local function addCol(tab,k,t,d,dc,fn)
	local el=tab:Colorpicker({Title=t,Default=dc,Value=dc,Callback=function(c) local col=parseCol(c,st[k]) st[k]=col if fn then fn(col) end end}) reg(el,t,d)
	cfgControls[k]={kind="col",get=function() return {r=st[k].R,g=st[k].G,b=st[k].B} end,set=function(v) local c=Color3.new(v.r,v.g,v.b) st[k]=c pcall(function() if el.Set then el:Set(c) elseif el.SetValue then el:SetValue(c) end end) if fn then fn(c) end end} return el
end
local function addDrp(tab,k,t,d,vals,df,fn)
	local el=tab:Dropdown({Title=t,Values=vals,Value=df,Callback=function(v) local p=type(v)=="table" and (v.Value or v[1]) or v if type(p)=="string" and p~="" then if k then st[k]=p end if fn then fn(p) end end end})
	pcall(function() if el.Set then el:Set(df) end end) reg(el,t,d)
	if k then cfgControls[k]={kind="str",get=function() return st[k] end,set=function(v) st[k]=v pcall(function() el:Set(v) end) if fn then fn(v) end end} end return el
end
local function addBtn(tab,t,d,fn) local el=tab:Button({Title=t,Callback=fn}) reg(el,t,d) return el end

-- Main Tab
local ExecutorInfo=MainTab:Paragraph({Title="Executor Info",Desc="Executor: "..execName})
local PlayerInfo=MainTab:Paragraph({Title="Player Info",Desc=string.format("Account Age: %d days",LP.AccountAge)})
local lastOnline=tostring(#Players:GetPlayers())
local PlaceInfo=MainTab:Paragraph({Title="Place Info",Desc="99 Nights Online: "..lastOnline})
local ServerInfo=MainTab:Paragraph({Title="Server Info",Desc=string.format("Online: %d/%d",#Players:GetPlayers(),Players.MaxPlayers)})
local PingInfo=MainTab:Paragraph({Title="Ping Info",Desc="Ping: 0 ms"})
local FpsInfo=MainTab:Paragraph({Title="Fps Info",Desc="FPS: 60"})
local MatchInfo=MainTab:Paragraph({Title="Match Info",Desc="Day: 0"})

-- Visuals Engine
local fpsCache={active=false,q=nil,sh=Lighting.GlobalShadows,sf=Lighting.ShadowSoftness,w=nil,ef=setmetatable({},{__mode="k"}),sd=setmetatable({},{__mode="k"}),pe=setmetatable({},{__mode="k"})}
local function isProHub(o)
	if not o then return true end if o.Name:find("ProHub",1,true) then return true end
	local p=o.Parent while p and p~=workspace and p~=game do if p.Name:find("ProHub",1,true) then return true end p=p.Parent end return false
end

-- Custom Grab Trail Engine (FTAP, live color refresh)
local isGrabVisual,setCustomGrabTrail,updateGrabTrail,onGrabTrailColorChanged,stopGrabTrail,bindCharGrab
do
	local grabTrailObjs=setmetatable({},{__mode="k"})
	local origGrabCols=setmetatable({},{__mode="k"})
	local watchedGrabContainers=setmetatable({},{__mode="k"})
	local charGrabConn,camGrabConn,camPropConn=nil,nil,nil
	local activeGrabContainer=nil
	local lastDeepGrabScan=0
	local cachedGrabCol,cachedGrabSeq=nil,nil
	local lpNameLower=LP.Name:lower()

	local function getGrabSeq(col)
		if cachedGrabCol~=col or not cachedGrabSeq then
			cachedGrabCol=col
			cachedGrabSeq=ColorSequence.new(col)
		end
		return cachedGrabSeq
	end

	local function isGrabContainer(o)
		if not o or isProHub(o) then return false end
		local ln=o.Name:lower()
		return ln=="grabparts" or ln=="dragpart" or ln=="beampart" or ln=="grabbeam" or ln=="grabline" or ln=="grabtrail" or ln=="linepart" or ln=="grablines" or ln=="grablinepart"
	end

	local function hasGrabContainerAncestor(inst)
		local p=inst
		while p and p~=workspace and p~=game do
			if isGrabContainer(p) then return true end
			p=p.Parent
		end
		return false
	end

	isGrabVisual=function(o,fromGrabContainer)
		if not o or isProHub(o) then return false end
		if not fromGrabContainer and (o:FindFirstAncestorWhichIsA("Accessory") or o:FindFirstAncestorWhichIsA("Tool")) then
			return false
		end
		if o:IsA("Beam") or o:IsA("Trail") or o:IsA("ParticleEmitter") or o:IsA("SelectionBox") or o:IsA("Highlight") or o:IsA("LineHandleAdornment") or o:IsA("CylinderHandleAdornment") then
			if fromGrabContainer or hasGrabContainerAncestor(o.Parent) then return true end
			local ln=o.Name:lower()
			if ln:find("grab",1,true) or ln:find("drag",1,true) then return true end
			local pName=o.Parent and o.Parent.Name:lower() or ""
			if pName:find(lpNameLower,1,true) and (pName:find("line",1,true) or pName:find("beam",1,true) or pName:find("grab",1,true)) then return true end
			if o:IsA("Beam") or o:IsA("Trail") then
				local a0,a1=o.Attachment0,o.Attachment1
				for _,a in ipairs({a0,a1}) do
					if a and a.Parent then
						if hasGrabContainerAncestor(a.Parent) then return true end
						if activeGrabPart and (a.Parent==activeGrabPart or a.Parent:IsDescendantOf(activeGrabPart)) then return true end
						if workspace.CurrentCamera and a.Parent:IsDescendantOf(workspace.CurrentCamera) then return true end
					end
				end
				if (ln:find("line",1,true) or ln:find("beam",1,true)) and (a0 or a1) then
					for _,a in ipairs({a0,a1}) do
						if a and a.Parent and LP.Character and a.Parent:IsDescendantOf(LP.Character) then return true end
					end
				end
			end
		elseif o:IsA("BasePart") then
			local ln=o.Name:lower()
			if ln:find("grabline",1,true) or ln:find("grabbeam",1,true) then return true end
			if (fromGrabContainer or hasGrabContainerAncestor(o.Parent)) and ln~="grabpart" and ln~="dragpart" and (ln:find("beam",1,true) or ln:find("line",1,true) or ln:find("trail",1,true) or ln:find("laser",1,true)) then
				return true
			end
		elseif o:IsA("Color3Value") then
			local ln=o.Name:lower()
			if (fromGrabContainer or hasGrabContainerAncestor(o.Parent)) and ln:find("color",1,true) then return true end
			if ln:find("grabcolor",1,true) or ln:find("grablinecolor",1,true) or ln:find("grabbeamcolor",1,true) then return true end
		end
		return false
	end

	local function applyGrabColor(obj,col,forceRefresh)
		if not obj or not obj.Parent then return end
		local seq=getGrabSeq(col)
		pcall(function()
			if obj:IsA("Trail") then
				if origGrabCols[obj]==nil then origGrabCols[obj]={prop="Color",val=obj.Color} end
				obj.Color=seq
				if forceRefresh then pcall(function() obj:Clear() end) end
			elseif obj:IsA("Beam") then
				if origGrabCols[obj]==nil then origGrabCols[obj]={prop="Color",val=obj.Color} end
				obj.Color=seq
				if forceRefresh and obj.Enabled then
					obj.Enabled=false
					obj.Enabled=true
				end
			elseif obj:IsA("ParticleEmitter") then
				if origGrabCols[obj]==nil then origGrabCols[obj]={prop="Color",val=obj.Color} end
				obj.Color=seq
				if forceRefresh and obj.Enabled then
					obj.Enabled=false
					obj.Enabled=true
				end
			elseif obj:IsA("SelectionBox") or obj:IsA("LineHandleAdornment") or obj:IsA("CylinderHandleAdornment") then
				if origGrabCols[obj]==nil then origGrabCols[obj]={prop="Color3",val=obj.Color3} end
				obj.Color3=col
			elseif obj:IsA("Highlight") then
				if origGrabCols[obj]==nil then origGrabCols[obj]={prop="Highlight",f=obj.FillColor,o=obj.OutlineColor} end
				obj.FillColor,obj.OutlineColor=col,col
			elseif obj:IsA("BasePart") then
				if origGrabCols[obj]==nil then origGrabCols[obj]={prop="Color",val=obj.Color} end
				obj.Color=col
			elseif obj:IsA("Color3Value") then
				if origGrabCols[obj]==nil then origGrabCols[obj]={prop="Value",val=obj.Value} end
				obj.Value=col
			end
		end)
	end

	local function trackGrabObj(obj,fromGrabContainer,forceRefresh)
		if not st.customGrabTrail or not isGrabVisual(obj,fromGrabContainer) then return end
		local isNew=not grabTrailObjs[obj]
		grabTrailObjs[obj]=true
		applyGrabColor(obj,st.grabTrailColor,forceRefresh or isNew)
	end

	local function disconnectGrabWatchers()
		for _,cs in pairs(watchedGrabContainers) do
			for _,c in ipairs(cs) do if c and c.Connected then c:Disconnect() end end
		end
		table.clear(watchedGrabContainers)
		activeGrabContainer=nil
		activeGrabPart=nil
	end

	local function restoreGrabColors()
		disconnectGrabWatchers()
		for obj,rec in pairs(origGrabCols) do
			if obj and obj.Parent then
				pcall(function()
					if rec.prop=="Highlight" then obj.FillColor,obj.OutlineColor=rec.f,rec.o
					else obj[rec.prop]=rec.val end
				end)
			end
		end
		table.clear(origGrabCols)
		table.clear(grabTrailObjs)
		cachedGrabCol,cachedGrabSeq=nil,nil
	end

	local function watchGrabContainer(container)
		if not container or not container.Parent or watchedGrabContainers[container] then return end
		local list={}
		watchedGrabContainers[container]=list
		activeGrabContainer=container
		trackGrabObj(container,true,true)
		for _,d in ipairs(container:GetDescendants()) do trackGrabObj(d,true,true) end
		table.insert(list,container.DescendantAdded:Connect(function(d)
			if alive and st.customGrabTrail then trackGrabObj(d,true,true) end
		end))
		table.insert(list,container.AncestryChanged:Connect(function(_,parent)
			if parent==nil then
				for _,c in ipairs(list) do if c and c.Connected then c:Disconnect() end end
				watchedGrabContainers[container]=nil
				if activeGrabContainer==container then
					activeGrabContainer=nil
					activeGrabPart=nil
				end
			end
		end))
		task.spawn(function()
			local tEnd=tick()+0.8
			while container.Parent and watchedGrabContainers[container]==list and tick()<tEnd and st.customGrabTrail do
				local gp=extractGrabbedPart(container)
				if gp then
					activeGrabPart=gp
					if not gp:FindFirstAncestorWhichIsA("Accessory") and not gp:FindFirstAncestorWhichIsA("Tool") then
						for _,d in ipairs(gp:GetDescendants()) do
							if d:IsA("Trail") or d:IsA("Beam") or d:IsA("ParticleEmitter") then trackGrabObj(d,true,true) end
						end
						table.insert(list,gp.DescendantAdded:Connect(function(d)
							if alive and st.customGrabTrail and (d:IsA("Trail") or d:IsA("Beam") or d:IsA("ParticleEmitter")) then
								trackGrabObj(d,true,true)
							end
						end))
					end
					break
				end
				task.wait(0.03)
			end
		end)
	end

	local function inspectDescendant(d,forceRefresh)
		if not alive or not st.customGrabTrail or not d or isProHub(d) then return end
		if isGrabContainer(d) then
			watchGrabContainer(d)
		elseif isGrabVisual(d,false) then
			trackGrabObj(d,false,forceRefresh)
		elseif d:IsA("Beam") or d:IsA("Trail") then
			task.delay(0.05,function()
				if alive and st.customGrabTrail and d and d.Parent and isGrabVisual(d,false) then
					trackGrabObj(d,false,true)
				end
			end)
		end
	end

	local function scanNode(node,forceRefresh)
		if not node or not st.customGrabTrail then return end
		for _,d in ipairs(node:GetDescendants()) do
			if isGrabContainer(d) then watchGrabContainer(d)
			elseif isGrabVisual(d,false) then trackGrabObj(d,false,forceRefresh) end
		end
	end

	local function scanAllGrabTrails(forceRefresh,forceDeep)
		if not st.customGrabTrail then return end
		for c in pairs(watchedGrabContainers) do
			if c and c.Parent then
				for _,d in ipairs(c:GetDescendants()) do trackGrabObj(d,true,forceRefresh) end
			end
		end
		for _,o in ipairs(workspace:GetChildren()) do
			if isGrabContainer(o) then watchGrabContainer(o)
			elseif isGrabVisual(o,false) then trackGrabObj(o,false,forceRefresh) end
		end
		if activeGrabPart and activeGrabPart.Parent then
			for _,d in ipairs(activeGrabPart:GetDescendants()) do
				if d:IsA("Trail") or d:IsA("Beam") or d:IsA("ParticleEmitter") then trackGrabObj(d,true,forceRefresh) end
			end
		end
		if workspace.CurrentCamera then scanNode(workspace.CurrentCamera,forceRefresh) end
		if LP.Character then scanNode(LP.Character,forceRefresh) end
		local tr=workspace:FindFirstChildOfClass("Terrain")
		if tr then
			for _,d in ipairs(tr:GetChildren()) do
				if isGrabVisual(d,false) then trackGrabObj(d,false,forceRefresh) end
			end
		end
		if forceDeep or (tick()-lastDeepGrabScan)>=0.25 then
			lastDeepGrabScan=tick()
			for _,d in ipairs(workspace:GetDescendants()) do
				if isGrabContainer(d) then watchGrabContainer(d)
				elseif isGrabVisual(d,false) then trackGrabObj(d,false,forceRefresh) end
			end
		end
	end

	bindCharGrab=function(c)
		if charGrabConn and charGrabConn.Connected then charGrabConn:Disconnect() end
		charGrabConn=nil
		if not c then return end
		if st.customGrabTrail then scanNode(c,true) end
		charGrabConn=c.DescendantAdded:Connect(function(d)
			inspectDescendant(d,true)
		end)
	end

	local function bindCamGrab(cam)
		if camGrabConn and camGrabConn.Connected then camGrabConn:Disconnect() end
		camGrabConn=nil
		if not cam then return end
		if st.customGrabTrail then scanNode(cam,true) end
		camGrabConn=cam.DescendantAdded:Connect(function(d)
			inspectDescendant(d,true)
		end)
	end

	bind(workspace.ChildAdded,function(obj)
		inspectDescendant(obj,true)
	end)
	bind(workspace.DescendantAdded,function(obj)
		if not alive or not st.customGrabTrail then return end
		if obj:IsA("Beam") or obj:IsA("Trail") or obj:IsA("ParticleEmitter") or obj:IsA("SelectionBox") or obj:IsA("Highlight") or obj:IsA("LineHandleAdornment") or obj:IsA("CylinderHandleAdornment") or obj:IsA("Color3Value") or isGrabContainer(obj) then
			inspectDescendant(obj,true)
		end
	end)
	bindCamGrab(workspace.CurrentCamera)
	camPropConn=workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		if alive then bindCamGrab(workspace.CurrentCamera) end
	end)
	if LP.Character then bindCharGrab(LP.Character) end

	setCustomGrabTrail=function(on)
		st.customGrabTrail=on
		if on then
			lastDeepGrabScan=0
			scanAllGrabTrails(true,true)
		else
			restoreGrabColors()
		end
	end

	updateGrabTrail=function(forceRefresh)
		if not st.customGrabTrail then return end
		local col=st.grabTrailColor
		for obj in pairs(grabTrailObjs) do
			if obj and obj.Parent then applyGrabColor(obj,col,forceRefresh)
			else grabTrailObjs[obj]=nil end
		end
	end

	onGrabTrailColorChanged=function(col)
		cachedGrabCol=col
		cachedGrabSeq=ColorSequence.new(col)
		if not st.customGrabTrail then return end
		scanAllGrabTrails(true,false)
		updateGrabTrail(true)
	end

	stopGrabTrail=function()
		if charGrabConn and charGrabConn.Connected then charGrabConn:Disconnect() end
		if camGrabConn and camGrabConn.Connected then camGrabConn:Disconnect() end
		if camPropConn and camPropConn.Connected then camPropConn:Disconnect() end
		charGrabConn,camGrabConn,camPropConn=nil,nil,nil
		restoreGrabColors()
	end
end

-- Custom Pallet Engine (FTAP, live color refresh)
local setCustomPallet,onPalletColorChanged,stopCustomPallet
do
	local palletObjs=setmetatable({},{__mode="k"})
	local origPalletProps=setmetatable({},{__mode="k"})
	local watchedPallets=setmetatable({},{__mode="k"})
	local lastPalletScan=0

	local function isPalletName(name)
		if type(name)~="string" then return false end
		local ln=name:lower()
		return ln:find("pallet",1,true)~=nil and ln:find("palette",1,true)==nil
	end

	local function isInPlayerCharacter(o)
		local cur=o
		while cur and cur~=workspace and cur~=game do
			if cur:IsA("Model") and Players:GetPlayerFromCharacter(cur) then return true end
			cur=cur.Parent
		end
		return false
	end

	local function isPalletContainer(o)
		if not o or isProHub(o) then return false end
		return (o:IsA("Model") or o:IsA("Folder") or o:IsA("Tool")) and isPalletName(o.Name) and not isInPlayerCharacter(o)
	end

	local function hasPalletAncestor(o)
		local p=o
		while p and p~=workspace and p~=game do
			if isPalletContainer(p) then return true end
			p=p.Parent
		end
		return false
	end

	local function isPalletVisual(o,fromContainer)
		if not o or isProHub(o) or isInPlayerCharacter(o) then return false end
		if o:IsA("BasePart") then
			if o.Transparency>=1 then return false end
			if o.Transparency>=0.99 and o.Name:lower():find("sound",1,true) then return false end
			return fromContainer or isPalletName(o.Name) or hasPalletAncestor(o.Parent)
		elseif o:IsA("Decal") or o:IsA("Texture") or o:IsA("SurfaceAppearance") or o:IsA("SpecialMesh") then
			local par=o.Parent
			if par and par:IsA("BasePart") and par.Transparency>=1 then return false end
			return fromContainer or hasPalletAncestor(o.Parent) or (par~=nil and isPalletName(par.Name))
		end
		return false
	end

	local function applyPalletColor(obj,col)
		if not obj or not obj.Parent then return end
		pcall(function()
			if obj:IsA("BasePart") then
				if origPalletProps[obj]==nil then
					local rec={kind="part",col=obj.Color,mat=obj.Material}
					if obj:IsA("MeshPart") then rec.tex=obj.TextureID end
					origPalletProps[obj]=rec
				end
				obj.Color=col
				if obj:IsA("MeshPart") and obj.TextureID~="" and not obj:FindFirstChildOfClass("SurfaceAppearance") then
					pcall(function() obj.TextureID="" end)
				end
			elseif obj:IsA("SurfaceAppearance") then
				if origPalletProps[obj]==nil then origPalletProps[obj]={kind="sa",col=obj.Color} end
				obj.Color=col
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				if origPalletProps[obj]==nil then origPalletProps[obj]={kind="tex",col=obj.Color3} end
				obj.Color3=col
			elseif obj:IsA("SpecialMesh") then
				if origPalletProps[obj]==nil then origPalletProps[obj]={kind="sm",vc=obj.VertexColor} end
				obj.VertexColor=Vector3.new(col.R,col.G,col.B)
			end
		end)
	end

	local function trackPalletObj(obj,fromContainer)
		if not st.customPallet or not isPalletVisual(obj,fromContainer) then return end
		palletObjs[obj]=true
		applyPalletColor(obj,st.palletColor)
	end

	local function disconnectPalletWatchers()
		for _,cs in pairs(watchedPallets) do
			for _,c in ipairs(cs) do if c and c.Connected then c:Disconnect() end end
		end
		table.clear(watchedPallets)
	end

	local function restorePalletColors()
		disconnectPalletWatchers()
		for obj,rec in pairs(origPalletProps) do
			if obj and obj.Parent then
				pcall(function()
					if rec.kind=="part" then
						obj.Color=rec.col
						obj.Material=rec.mat
						if rec.tex~=nil then pcall(function() obj.TextureID=rec.tex end) end
					elseif rec.kind=="sa" then
						obj.Color=rec.col
					elseif rec.kind=="tex" then
						obj.Color3=rec.col
					elseif rec.kind=="sm" then
						obj.VertexColor=rec.vc
					end
				end)
			end
		end
		table.clear(origPalletProps)
		table.clear(palletObjs)
	end

	local function watchPalletContainer(container)
		if not container or not container.Parent or watchedPallets[container] then return end
		local list={}
		watchedPallets[container]=list
		for _,d in ipairs(container:GetDescendants()) do trackPalletObj(d,true) end
		table.insert(list,container.DescendantAdded:Connect(function(d)
			if alive and st.customPallet then trackPalletObj(d,true) end
		end))
		table.insert(list,container.AncestryChanged:Connect(function(_,parent)
			if parent==nil then
				for _,c in ipairs(list) do if c and c.Connected then c:Disconnect() end end
				watchedPallets[container]=nil
			end
		end))
	end

	local function scanAllPallets()
		if not st.customPallet then return end
		lastPalletScan=tick()
		for _,d in ipairs(workspace:GetDescendants()) do
			if isPalletContainer(d) then watchPalletContainer(d)
			elseif isPalletVisual(d,false) then trackPalletObj(d,false) end
		end
	end

	bind(workspace.DescendantAdded,function(obj)
		if not alive or not st.customPallet or not obj or isProHub(obj) then return end
		if isPalletContainer(obj) then watchPalletContainer(obj)
		elseif isPalletVisual(obj,false) then trackPalletObj(obj,false) end
	end)

	setCustomPallet=function(on)
		st.customPallet=on
		if on then scanAllPallets() else restorePalletColors() end
	end

	onPalletColorChanged=function(col)
		if not st.customPallet then return end
		if next(palletObjs)==nil and (tick()-lastPalletScan)>=0.5 then scanAllPallets() end
		for obj in pairs(palletObjs) do
			if obj and obj.Parent then applyPalletColor(obj,col)
			else palletObjs[obj]=nil end
		end
	end

	stopCustomPallet=restorePalletColors
end

-- Third Person Engine (Resonance-style FTAP unlock)
local setThirdPerson,updateThirdPerson,stopThirdPerson
do
	local origCamMode=LP.CameraMode
	local origMinZoom=LP.CameraMinZoomDistance
	local origMaxZoom=LP.CameraMaxZoomDistance
	local tpActive=false
	local tpSnapping=false
	local tpSnapToken=0
	local tpConns={}
	local tpCharParts=setmetatable({},{__mode="k"})

	local function disconnectTpConns()
		for _,c in ipairs(tpConns) do if c and c.Connected then c:Disconnect() end end
		table.clear(tpConns)
	end

	local function enforceTpProps()
		if not alive or not st.thirdPerson then return end
		if LP.CameraMode~=Enum.CameraMode.Classic then
			pcall(function() LP.CameraMode=Enum.CameraMode.Classic end)
		end
		if LP.CameraMaxZoomDistance<128 then
			pcall(function() LP.CameraMaxZoomDistance=128 end)
		end
		if tpSnapping then
			if LP.CameraMinZoomDistance~=12 then
				pcall(function() LP.CameraMinZoomDistance=12 end)
			end
		elseif LP.CameraMinZoomDistance>0.5 then
			pcall(function() LP.CameraMinZoomDistance=0.5 end)
		end
	end

	local function snapZoomOut()
		tpSnapToken+=1
		local myTok=tpSnapToken
		tpSnapping=true
		pcall(function()
			LP.CameraMode=Enum.CameraMode.Classic
			LP.CameraMaxZoomDistance=128
			LP.CameraMinZoomDistance=12
		end)
		task.delay(0.1,function()
			if tpSnapToken~=myTok then return end
			tpSnapping=false
			if alive and st.thirdPerson then
				pcall(function()
					LP.CameraMinZoomDistance=0.5
					LP.CameraMaxZoomDistance=128
				end)
			end
		end)
	end

	local function restoreCharTransparency()
		for obj in pairs(tpCharParts) do
			if obj and obj.Parent then
				pcall(function() obj.LocalTransparencyModifier=0 end)
			end
		end
		table.clear(tpCharParts)
	end

	updateThirdPerson=function()
		if not alive or not st.thirdPerson then return end
		enforceTpProps()
		local ch=LP.Character
		local cam=workspace.CurrentCamera
		if not ch or not cam then return end
		if (cam.CFrame.Position-cam.Focus.Position).Magnitude>1.8 then
			for _,d in ipairs(ch:GetDescendants()) do
				if (d:IsA("BasePart") or d:IsA("Decal")) and d.Name~="HumanoidRootPart" then
					if d.LocalTransparencyModifier~=0 then
						tpCharParts[d]=true
						d.LocalTransparencyModifier=0
					end
				end
			end
		end
	end

	setThirdPerson=function(on)
		st.thirdPerson=on
		if on then
			if not tpActive then
				tpActive=true
				origCamMode=LP.CameraMode
				origMinZoom=LP.CameraMinZoomDistance
				origMaxZoom=LP.CameraMaxZoomDistance
				disconnectTpConns()
				table.insert(tpConns,LP:GetPropertyChangedSignal("CameraMode"):Connect(enforceTpProps))
				table.insert(tpConns,LP:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(enforceTpProps))
				table.insert(tpConns,LP:GetPropertyChangedSignal("CameraMinZoomDistance"):Connect(enforceTpProps))
			end
			snapZoomOut()
		elseif tpActive then
			tpActive=false
			tpSnapToken+=1
			tpSnapping=false
			disconnectTpConns()
			restoreCharTransparency()
			pcall(function()
				LP.CameraMinZoomDistance=0.5
				LP.CameraMaxZoomDistance=origMaxZoom
				LP.CameraMinZoomDistance=origMinZoom
				LP.CameraMode=origCamMode
			end)
		end
	end

	stopThirdPerson=function()
		if tpActive then
			st.thirdPerson=false
			setThirdPerson(false)
		else
			disconnectTpConns()
		end
	end
end

local function boostObj(o)
	if not st.fpsBoost or isProHub(o) then return end
	if o:IsA("BasePart") then if fpsCache.sd[o]==nil then fpsCache.sd[o]=o.CastShadow end o.CastShadow=false
	elseif o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Smoke") or o:IsA("Fire") or o:IsA("Sparkles") then
		if st.customGrabTrail and isGrabVisual(o,false) then return end
		if fpsCache.ef[o]==nil then fpsCache.ef[o]=o.Enabled end o.Enabled=false
	end
end
bind(workspace.DescendantAdded,function(o) if alive and st.fpsBoost then boostObj(o) end end)

local function setFpsBoost(on)
	st.fpsBoost=on local tr=workspace:FindFirstChildOfClass("Terrain")
	if on then
		if not fpsCache.active then fpsCache.active=true fpsCache.sh,fpsCache.sf=Lighting.GlobalShadows,Lighting.ShadowSoftness pcall(function() fpsCache.q=settings().Rendering.QualityLevel end) if tr then fpsCache.w={ws=tr.WaterWaveSize,sp=tr.WaterWaveSpeed,wr=tr.WaterReflectance,wt=tr.WaterTransparency} end end
		Lighting.GlobalShadows,Lighting.ShadowSoftness=false,0 pcall(function() settings().Rendering.QualityLevel=Enum.QualityLevel.Level01 end)
		if tr then tr.WaterWaveSize,tr.WaterWaveSpeed,tr.WaterReflectance,tr.WaterTransparency=0,0,0,0 if type(sethiddenproperty)=="function" then pcall(sethiddenproperty,tr,"Decoration",false) end end
		for _,p in ipairs(Lighting:GetChildren()) do if p:IsA("PostEffect") and not p.Name:find("ProHub",1,true) then if fpsCache.pe[p]==nil then fpsCache.pe[p]=p.Enabled end p.Enabled=false end end
		task.spawn(function() local all=workspace:GetDescendants() for i=1,#all do if not st.fpsBoost then break end boostObj(all[i]) if i%800==0 then task.wait() end end end)
	elseif fpsCache.active then
		fpsCache.active=false if not st.fullbright then Lighting.GlobalShadows,Lighting.ShadowSoftness=fpsCache.sh,fpsCache.sf end
		if fpsCache.q then pcall(function() settings().Rendering.QualityLevel=fpsCache.q end) end
		if tr and fpsCache.w then tr.WaterWaveSize,tr.WaterWaveSpeed,tr.WaterReflectance,tr.WaterTransparency=fpsCache.w.ws,fpsCache.w.sp,fpsCache.w.wr,fpsCache.w.wt if type(sethiddenproperty)=="function" then pcall(sethiddenproperty,tr,"Decoration",true) end end
		for p,w in pairs(fpsCache.pe) do if p and p.Parent then p.Enabled=w end end for e,w in pairs(fpsCache.ef) do if e and e.Parent then e.Enabled=w end end for s,w in pairs(fpsCache.sd) do if s and s.Parent then s.CastShadow=w end end
		table.clear(fpsCache.pe) table.clear(fpsCache.ef) table.clear(fpsCache.sd)
	end
end

local origLight={b=Lighting.Brightness,t=Lighting.ClockTime,s=Lighting.GlobalShadows,a=Lighting.Ambient,o=Lighting.OutdoorAmbient}
local function setFullbright(on)
	st.fullbright=on
	if on then origLight={b=Lighting.Brightness,t=Lighting.ClockTime,s=Lighting.GlobalShadows,a=Lighting.Ambient,o=Lighting.OutdoorAmbient} Lighting.Brightness,Lighting.ClockTime,Lighting.GlobalShadows=2,14,false Lighting.Ambient,Lighting.OutdoorAmbient=Color3.fromRGB(178,178,178),Color3.fromRGB(178,178,178)
	else Lighting.Brightness,Lighting.ClockTime,Lighting.GlobalShadows,Lighting.Ambient,Lighting.OutdoorAmbient=origLight.b,origLight.t,st.fpsBoost and false or origLight.s,origLight.a,origLight.o end
end

local origFog,origAtm={e=Lighting.FogEnd,s=Lighting.FogStart},setmetatable({},{__mode="k"})
local function setNoFog(on)
	st.noFog=on
	if on then origFog={e=Lighting.FogEnd,s=Lighting.FogStart} Lighting.FogEnd,Lighting.FogStart=100000,0 for _,v in ipairs(Lighting:GetChildren()) do if v:IsA("Atmosphere") then if origAtm[v]==nil then origAtm[v]=v.Density end v.Density=0 end end
	else Lighting.FogEnd,Lighting.FogStart=origFog.e,origFog.s for a,d in pairs(origAtm) do if a and a.Parent then a.Density=d end end table.clear(origAtm) end
end

local origFov=(workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView) or 70
local function setCustomFov(on) st.customFov=on local cam=workspace.CurrentCamera if cam then if on then origFov=cam.FieldOfView cam.FieldOfView=st.fov else cam.FieldOfView=origFov end end end
local function clearTint() for _,n in ipairs({"ProHubColorCorrection","ProHubBloom"}) do local o=Lighting:FindFirstChild(n) if o then o:Destroy() end end end
local function removeMagicCircle(c) local r=getRoot(c) if not r then return end local mc=r:FindFirstChild("ProHub_MagicCircle") if mc then mc:Destroy() end for _,ch in ipairs(r:GetChildren()) do if ch:IsA("Attachment") and (ch.Name:sub(1,10)=="ProHub_Out" or ch.Name:sub(1,9)=="ProHub_In") then ch:Destroy() end end end

local function spawnJumpCircle()
	local ch=LP.Character local hrp=getRoot(ch) if not hrp then return end
	local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.FilterDescendantsInstances={ch}
	local res=workspace:Raycast(hrp.Position,Vector3.new(0,-6,0),rp) local pos=res and res.Position or (hrp.Position-Vector3.new(0,2.8,0)) local col=st.jumpCircleColor
	pcall(function()
		local p=make("Part",{Name="ProHub_JumpRing",Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,Transparency=1,Size=Vector3.new(1,0.05,1),CFrame=CFrame.new(pos+Vector3.new(0,0.06,0))},workspace)
		for _,fc in ipairs({Enum.NormalId.Top,Enum.NormalId.Bottom}) do
			local sg=make("SurfaceGui",{Face=fc,CanvasSize=Vector2.new(256,256),LightInfluence=0},p)
			local fr=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(0.88,0.88),BackgroundColor3=col,BackgroundTransparency=0.74},sg) make("UICorner",{CornerRadius=UDim.new(1,0)},fr)
			local s=make("UIStroke",{Color=col,Thickness=7,Transparency=0.05},fr)
			TweenService:Create(fr,TweenInfo.new(0.55),{BackgroundTransparency=1}):Play() TweenService:Create(s,TweenInfo.new(0.55),{Transparency=1,Thickness=1}):Play()
		end
		TweenService:Create(p,TweenInfo.new(0.55,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=Vector3.new(8.2,0.05,8.2)}):Play()
		task.delay(0.6,function() if p and p.Parent then p:Destroy() end end)
	end)
end

local auraObjs={}
local function clearAura() for _,v in ipairs(auraObjs) do pcall(function() v:Destroy() end) end table.clear(auraObjs) end
local function ensureAura(ch)
	local hrp,head=getRoot(ch),ch and ch:FindFirstChild("Head") if not hrp or not head or (hrp:FindFirstChild("ProHub_AuraLight") and ch:FindFirstChild("ProHub_AuraFloor")) then return end
	clearAura() local ac=st.auraColor local acL,acB=ac:Lerp(Color3.new(1,1,1),0.35),ac:Lerp(Color3.new(1,1,1),0.65)
	pcall(function()
		table.insert(auraObjs,make("PointLight",{Name="ProHub_AuraLight",Color=ac,Brightness=2.5,Range=11,Enabled=not st.jumpCircle},hrp))
		local fp=make("Part",{Name="ProHub_AuraFloor",Anchored=false,CanCollide=false,CanQuery=false,Massless=true,Transparency=1,Size=Vector3.new(6.8,0.05,6.8),CFrame=hrp.CFrame*CFrame.new(0,-2.85,0)},ch) make("WeldConstraint",{Part0=hrp,Part1=fp},fp)
		for _,fc in ipairs({Enum.NormalId.Top,Enum.NormalId.Bottom}) do
			local fsg=make("SurfaceGui",{Face=fc,CanvasSize=Vector2.new(320,320),LightInfluence=0},fp)
			local gl=make("Frame",{Name="AuraGlow",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(0.65,0.65),BackgroundColor3=ac,BackgroundTransparency=0.62,Visible=not st.jumpCircle},fsg) make("UICorner",{CornerRadius=UDim.new(1,0)},gl)
			for i=1,4 do
				local sc=0.94-(i-1)*0.19 local r=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(sc,sc),BackgroundTransparency=1},fsg) make("UICorner",{CornerRadius=UDim.new(1,0)},r)
				local rs=make("UIStroke",{Thickness=7-i,Color=acL},r) make("UIGradient",{Color=ColorSequence.new(ac,Color3.new(1,1,1)),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.45,0.15),NumberSequenceKeypoint.new(0.8,0.75),NumberSequenceKeypoint.new(1,0.95)})},rs)
			end
		end
		table.insert(auraObjs,fp)
		local hp=make("Part",{Name="ProHub_AuraHalo",Anchored=false,CanCollide=false,CanQuery=false,Massless=true,Transparency=1,Size=Vector3.new(3.1,0.05,3.1),CFrame=head.CFrame*CFrame.new(0,1.15,0)*CFrame.Angles(math.rad(15),0,math.rad(-15))},ch) make("WeldConstraint",{Part0=head,Part1=hp},hp)
		for _,fc in ipairs({Enum.NormalId.Top,Enum.NormalId.Bottom}) do
			local hsg=make("SurfaceGui",{Face=fc,AlwaysOnTop=false,CanvasSize=Vector2.new(240,240),LightInfluence=0},hp)
			for i=1,2 do
				local sc=i==1 and 0.84 or 0.72 local hr=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(sc,sc),BackgroundTransparency=1},hsg) make("UICorner",{CornerRadius=UDim.new(1,0)},hr)
				local hs=make("UIStroke",{Thickness=i==1 and 8 or 4,Color=i==1 and acB or ac},hr) make("UIGradient",{Color=ColorSequence.new(ac,Color3.new(1,1,1)),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.7,0.1),NumberSequenceKeypoint.new(1,0.65)})},hs)
			end
		end
		table.insert(auraObjs,hp)
	end)
end

-- Player-only ESP Overlay
local EspGui=make("ScreenGui",{Name="ProHubEspOverlay",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},hudParent)
local EspFolder,LinesFolder=make("Folder",{Name="Boxes"},EspGui),make("Folder",{Name="Lines"},EspGui)
local espEntries,lineEntries,origHumNames={},{},setmetatable({},{__mode="k"})

local function cleanupEsp(plr)
	if espEntries[plr] and espEntries[plr].root then espEntries[plr].root:Destroy() end
	espEntries[plr]=nil
	if lineEntries[plr] then lineEntries[plr]:Destroy() end
	lineEntries[plr]=nil
end

local function restoreNicks()
	for h,p in pairs(origHumNames) do
		if h and h.Parent then pcall(function() h.DisplayDistanceType,h.HealthDisplayType=p.D,p.H end) end
	end
	table.clear(origHumNames)
end

local function getEspBox(plr)
	local e=espEntries[plr]
	if e and e.root and e.root.Parent then return e end
	local root=make("Frame",{Name=plr.Name.."_ESP",BackgroundTransparency=1,BorderSizePixel=0,Visible=false,ZIndex=3},EspFolder)
	local fill=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=3},root)
	local fc=make("UICorner",{},fill)
	local out=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,Visible=false,ZIndex=4},root)
	local oc=make("UICorner",{},out)
	local strk=make("UIStroke",{Thickness=1.5},out)
	local corners={}
	for idx,d in ipairs({{Vector2.new(0,0),UDim2.fromScale(0,0),true},{Vector2.new(0,0),UDim2.fromScale(0,0),false},{Vector2.new(1,0),UDim2.fromScale(1,0),true},{Vector2.new(1,0),UDim2.fromScale(1,0),false},{Vector2.new(0,1),UDim2.fromScale(0,1),true},{Vector2.new(0,1),UDim2.fromScale(0,1),false},{Vector2.new(1,1),UDim2.fromScale(1,1),true},{Vector2.new(1,1),UDim2.fromScale(1,1),false}}) do
		corners[idx]={f=make("Frame",{AnchorPoint=d[1],Position=d[2],BorderSizePixel=0,ZIndex=5},root),h=d[3]}
	end
	local hpBg=make("Frame",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(0,-4,0,0),Size=UDim2.new(0,3,1,0),BackgroundColor3=Color3.fromRGB(12,12,16),BackgroundTransparency=0.3,BorderSizePixel=0,ZIndex=4},root)
	make("UICorner",{CornerRadius=UDim.new(1,0)},hpBg)
	local hpFill=make("Frame",{AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),Size=UDim2.fromScale(1,1),BorderSizePixel=0,ZIndex=5},hpBg)
	make("UICorner",{CornerRadius=UDim.new(1,0)},hpFill)
	local nLbl=make("TextLabel",{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,0,-3),Size=UDim2.fromOffset(160,14),BackgroundTransparency=1,Text=plr.DisplayName,TextColor3=Color3.new(1,1,1),TextStrokeColor3=Color3.fromRGB(10,10,14),TextStrokeTransparency=0.35,Font=Enum.Font.GothamBold,TextSize=10,ZIndex=6},root)
	local dLbl=make("TextLabel",{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,1,3),Size=UDim2.fromOffset(120,13),BackgroundTransparency=1,TextColor3=Color3.fromRGB(220,220,230),TextStrokeColor3=Color3.fromRGB(10,10,14),TextStrokeTransparency=0.35,Font=Enum.Font.GothamBold,TextSize=9,Visible=false,ZIndex=6},root)
	e={root=root,fill=fill,fc=fc,out=out,oc=oc,strk=strk,corners=corners,hpBg=hpBg,hpFill=hpFill,nLbl=nLbl,dLbl=dLbl}
	espEntries[plr]=e
	return e
end

bind(Players.PlayerRemoving,cleanupEsp)

local function drawPlayerEsp(plr,cam,cPos,hideN,sTr,fTr,isC,rad,o2D,lTr)
	local ch=plr.Character
	local hum,hrp=ch and ch:FindFirstChildOfClass("Humanoid"),getRoot(ch)
	if hum then
		if hideN then
			if not origHumNames[hum] then origHumNames[hum]={D=hum.DisplayDistanceType,H=hum.HealthDisplayType} end
			if hum.DisplayDistanceType~=Enum.HumanoidDisplayDistanceType.None then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
			if hum.HealthDisplayType~=Enum.HumanoidHealthDisplayType.AlwaysOff then hum.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff end
		elseif origHumNames[hum] then
			local p=origHumNames[hum]
			pcall(function() hum.DisplayDistanceType,hum.HealthDisplayType=p.D,p.H end)
			origHumNames[hum]=nil
		end
	end

	local ok=hum and hum.Health>0 and hrp
	local dist=ok and (hrp.Position-cPos).Magnitude or 9e9

	if st.espBox then
		local e=espEntries[plr]
		if ok and dist<=st.espMaxDist then
			local head=ch:FindFirstChild("Head")
			local tW=head and (head.Position+Vector3.new(0,0.75,0)) or (hrp.Position+Vector3.new(0,2.7,0))
			local tSp,onT=cam:WorldToViewportPoint(tW)
			local bSp,onB=cam:WorldToViewportPoint(hrp.Position-Vector3.new(0,3.0,0))
			if (onT or onB) and tSp.Z>0.1 and bSp.Z>0.1 then
				e=getEspBox(plr)
				local h=math.max(14,math.abs(bSp.Y-tSp.Y))
				local w=math.max(9,h*0.58)
				e.root.Position,e.root.Size,e.root.Visible=UDim2.fromOffset((tSp.X+bSp.X)*0.5-w*0.5,math.min(tSp.Y,bSp.Y)),UDim2.fromOffset(w,h),true
				e.fill.BackgroundColor3,e.fill.BackgroundTransparency,e.fc.CornerRadius=st.espColor,fTr,rad
				e.out.Visible=not isC
				if not isC then e.oc.CornerRadius,e.strk.Color,e.strk.Transparency=rad,st.espColor,sTr end
				local sl=math.clamp(math.floor(w*0.28),4,16)
				for _,c in ipairs(e.corners) do
					c.f.Visible=isC
					if isC then c.f.BackgroundColor3,c.f.BackgroundTransparency,c.f.Size=st.espColor,sTr,c.h and UDim2.fromOffset(sl,1.5) or UDim2.fromOffset(1.5,sl) end
				end
				e.hpBg.Visible=st.espHealth
				if st.espHealth then
					local fr=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
					e.hpFill.Size,e.hpFill.BackgroundColor3=UDim2.fromScale(1,fr),Color3.fromHSV(fr*0.33,0.85,0.95)
				end
				e.nLbl.Visible=st.espNames
				if st.espNames then e.nLbl.Text=plr.DisplayName end
				e.dLbl.Visible=st.espDistance
				if st.espDistance then e.dLbl.Text=tostring(math.floor(dist)).."M" end
			elseif e and e.root then
				e.root.Visible=false
			end
		elseif e and e.root then
			e.root.Visible=false
		end
	end

	if st.espLines then
		local ln=lineEntries[plr]
		if ok and dist<=st.espMaxDist then
			local sp,onS=cam:WorldToViewportPoint(hrp.Position)
			if onS and sp.Z>0.1 then
				if not ln or not ln.Parent then
					ln=make("Frame",{Name=plr.Name.."_Line",AnchorPoint=Vector2.new(0.5,0.5),BorderSizePixel=0,ZIndex=2},LinesFolder)
					lineEntries[plr]=ln
				end
				local t2=Vector2.new(sp.X,sp.Y)
				local dl=t2-o2D
				ln.Position,ln.Size,ln.Rotation=UDim2.fromOffset((o2D.X+t2.X)*0.5,(o2D.Y+t2.Y)*0.5),UDim2.fromOffset(dl.Magnitude,st.lineThickness),math.deg(math.atan2(dl.Y,dl.X))
				ln.BackgroundColor3,ln.BackgroundTransparency,ln.Visible=st.lineColor,lTr,true
			elseif ln then
				ln.Visible=false
			end
		elseif ln then
			ln.Visible=false
		end
	end
end

local lastJC,wasAir,mcAng=0,false,0
local mcRay=RaycastParams.new() mcRay.FilterType=Enum.RaycastFilterType.Exclude

local function updateVisuals(dt)
	local cam=workspace.CurrentCamera
	if st.fpsBoost then Lighting.GlobalShadows,Lighting.ShadowSoftness=false,0 end
	if st.fullbright then Lighting.Brightness,Lighting.ClockTime,Lighting.GlobalShadows,Lighting.Ambient,Lighting.OutdoorAmbient=2,14,false,Color3.fromRGB(178,178,178),Color3.fromRGB(178,178,178) end
	if st.noFog then Lighting.FogEnd=100000 for _,v in ipairs(Lighting:GetChildren()) do if v:IsA("Atmosphere") then if origAtm[v]==nil then origAtm[v]=v.Density end v.Density=0 end end end
	if st.customFov and cam and math.abs(cam.FieldOfView-st.fov)>0.1 then cam.FieldOfView=st.fov end
	if st.worldTint then
		local cc=Lighting:FindFirstChild("ProHubColorCorrection") or make("ColorCorrectionEffect",{Name="ProHubColorCorrection",Saturation=0.18,Contrast=0.08},Lighting) cc.Enabled,cc.TintColor=true,st.worldTintColor
		local bl=Lighting:FindFirstChild("ProHubBloom") or make("BloomEffect",{Name="ProHubBloom",Intensity=0.45,Size=22,Threshold=1.15},Lighting) bl.Enabled=true
	else clearTint() end

	if st.customGrabTrail then updateGrabTrail(false) end

	local myHum=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if myHum then
		local s=myHum:GetState() local air=(s==Enum.HumanoidStateType.Jumping or s==Enum.HumanoidStateType.Freefall or myHum.FloorMaterial==Enum.Material.Air)
		if wasAir and not air and st.jumpCircle and (tick()-lastJC)>0.15 then lastJC=tick() spawnJumpCircle() end wasAir=air
	end

	local hrp=getRoot(LP.Character)
	if st.magicCircle and hrp then
		local mc=hrp:FindFirstChild("ProHub_MagicCircle")
		if not mc then
			mc=make("Folder",{Name="ProHub_MagicCircle"},hrp) local oa,ia={},{}
			for i=1,20 do oa[i]=hrp:FindFirstChild("ProHub_Out"..i) or make("Attachment",{Name="ProHub_Out"..i},hrp) ia[i]=hrp:FindFirstChild("ProHub_In"..i) or make("Attachment",{Name="ProHub_In"..i},hrp) end
			local function bm(a,b,w) make("Beam",{Name="ProHub_MCBeam",Attachment0=a,Attachment1=b,Width0=w,Width1=w,FaceCamera=true,LightEmission=1,Transparency=NumberSequence.new(0)},mc) end
			for i=1,20 do local n=(i==20) and 1 or (i+1) bm(oa[i],oa[n],0.18) bm(ia[i],ia[n],0.13) end
			bm(ia[1],ia[9],0.2) bm(ia[9],ia[17],0.2) bm(ia[17],ia[5],0.2) bm(ia[5],ia[13],0.2) bm(ia[13],ia[1],0.2)
		end
		local fOff=-2.85 if LP.Character then mcRay.FilterDescendantsInstances={LP.Character} local hit=workspace:Raycast(hrp.Position,Vector3.new(0,-6,0),mcRay) if hit then fOff=math.clamp(hit.Position.Y-hrp.Position.Y+0.08,-4.5,-2.0) end end
		mcAng=(mcAng+(dt or 0.016)*math.rad(55))%(math.pi*2)
		for i=1,20 do local a=mcAng+math.rad((i-1)*18) local o1,o2=hrp:FindFirstChild("ProHub_Out"..i),hrp:FindFirstChild("ProHub_In"..i) if o1 then o1.Position=Vector3.new(math.cos(a)*4.3,fOff,math.sin(a)*4.3) end if o2 then o2.Position=Vector3.new(math.cos(a)*3.65,fOff,math.sin(a)*3.65) end end
		local cs=ColorSequence.new(st.magicCircleColor) for _,b in ipairs(mc:GetChildren()) do if b:IsA("Beam") then b.Enabled,b.Color=true,cs end end
	elseif hrp then removeMagicCircle(LP.Character) end

	if st.aura and LP.Character then
		ensureAura(LP.Character) local ac=st.auraColor local acL,acB=ac:Lerp(Color3.new(1,1,1),0.35),ac:Lerp(Color3.new(1,1,1),0.65)
		local pl=hrp and hrp:FindFirstChild("ProHub_AuraLight") if pl then pl.Enabled,pl.Color=not st.jumpCircle,ac end
		for _,pn in ipairs({"ProHub_AuraFloor","ProHub_AuraHalo"}) do
			local ap=LP.Character:FindFirstChild(pn)
			if ap then for i,d in ipairs(ap:GetDescendants()) do if d:IsA("UIGradient") then d.Rotation,d.Color=(tick()*(150+i*40))%360,ColorSequence.new(ac,Color3.new(1,1,1)) elseif d:IsA("UIStroke") then d.Color=(pn=="ProHub_AuraHalo" and d.Thickness==8) and acB or acL elseif d.Name=="AuraGlow" then d.Visible,d.BackgroundColor3=not st.jumpCircle,ac end end end
		end
	elseif #auraObjs>0 then clearAura() end

	if not cam then return end
	if not st.espBox then
		for _,e in pairs(espEntries) do if e.root then e.root.Visible=false end end
		if next(origHumNames)~=nil then restoreNicks() end
	end
	if not st.espLines then
		for _,l in pairs(lineEntries) do if l then l.Visible=false end end
	end
	if not st.espBox and not st.espLines then return end

	local cPos,hideN=cam.CFrame.Position,st.espBox and st.espNames
	local sTr,fTr=1-(math.clamp(st.espOpacity,0,100)/100),st.espFill and math.clamp(1-(st.espOpacity/100)*0.25,0.75,1) or 1
	local isC,rad=(st.espStyle=="Corner"),(st.espStyle=="Rounded") and UDim.new(0,6) or UDim.new(0,0)
	local o2D,lTr=Vector2.new(cam.ViewportSize.X*0.5,cam.ViewportSize.Y),1-(math.clamp(st.lineOpacity,0,100)/100)
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP then
			drawPlayerEsp(p,cam,cPos,hideN,sTr,fTr,isC,rad,o2D,lTr)
		end
	end
end

-- Visuals Tab
local syncVis,MCTog,AuraTog=false,nil,nil
addTog(VisualsTab,"fpsBoost","Fps Boost","Maximizes FPS without altering textures",false,setFpsBoost)
MCTog=addTog(VisualsTab,"magicCircle","Magic Circle","Rotating magic pentagram circle under your feet",false,function(v) if syncVis then return end if v and st.aura then syncVis=true st.aura=false clearAura() if AuraTog then pcall(function() AuraTog:Set(false) end) end syncVis=false elseif not v then removeMagicCircle(LP.Character) end end)
addCol(VisualsTab,"magicCircleColor","Magic Circle Color","Sets Magic Circle color",WHITE)
AuraTog=addTog(VisualsTab,"aura","Aura","Floor rings, tilted halo, and glow light",false,function(v) if syncVis then return end if v then syncVis=true if st.magicCircle then st.magicCircle=false removeMagicCircle(LP.Character) if MCTog then pcall(function() MCTog:Set(false) end) end end syncVis=false else clearAura() end end)
addCol(VisualsTab,"auraColor","Aura Color","Sets Aura color",WHITE)
addTog(VisualsTab,"jumpCircle","Jump Circles","Expanding glowing ring on landing",false)
addCol(VisualsTab,"jumpCircleColor","Jump Circles Color","Sets Jump Circles color",WHITE)
addTog(VisualsTab,"worldTint","World Bloom & Tint","Applies soft bloom and world color tint",false,function(v) if not v then clearTint() end end)
addCol(VisualsTab,"worldTintColor","World Tint Color","Sets world lighting tint",TINT_DEFAULT)
addTog(VisualsTab,"customGrabTrail","Custom Grab Trail","Changes FTAP grab trail and beam color",false,setCustomGrabTrail)
addCol(VisualsTab,"grabTrailColor","Grab Trail","Sets grab trail color in FTAP",WHITE,onGrabTrailColorChanged)
addTog(VisualsTab,"customPallet","Custom Pallet","Changes pallet color in FTAP",false,setCustomPallet)
addCol(VisualsTab,"palletColor","Pallet Color","Sets custom pallet color in FTAP",WHITE,onPalletColorChanged)
addTog(VisualsTab,"espBox","ESP Box","Boxes around players",false,function(v) if not v then restoreNicks() end end)
addDrp(VisualsTab,"espStyle","Box Style","Corner, Full, or Rounded ESP box",{"Corner","Full","Rounded"},"Corner")
addCol(VisualsTab,"espColor","Box Color","Sets ESP box color",WHITE)
addSld(VisualsTab,"espOpacity","Box Opacity","ESP box opacity",10,100,100,1)
addTog(VisualsTab,"espFill","Fill Box","Subtle fill inside ESP boxes",false)
addTog(VisualsTab,"espHealth","Health Bar","Health bar next to ESP box",true)
addTog(VisualsTab,"espNames","Show Names","Shows player names and hides Roblox built-in nicknames",false,function(v) if not v then restoreNicks() end end)
addTog(VisualsTab,"espDistance","Show Distance","Shows distance in meters below each player box",false)
addTog(VisualsTab,"espLines","ESP Lines","Tracer lines from bottom of screen to players",false)
addCol(VisualsTab,"lineColor","Line Color","Sets tracer line color",WHITE)
addSld(VisualsTab,"lineThickness","Line Thickness","Tracer line thickness",1,5,1.5,0.5)
addSld(VisualsTab,"lineOpacity","Line Opacity","Tracer line opacity",10,100,85,1)
addSld(VisualsTab,"espMaxDist","ESP Max Distance","Max render distance for player ESP boxes and lines",50,2000,500,25)
addTog(VisualsTab,"fullbright","Fullbright","Brightens the entire map",false,setFullbright)
addTog(VisualsTab,"noFog","No Fog","Removes distance fog",false,setNoFog)
addTog(VisualsTab,"customFov","Custom Fov","Enables custom FOV",false,setCustomFov)
addSld(VisualsTab,"fov","Fov","Camera field of view",50,120,70,1,function(v) if st.customFov and workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView=v end end)
addTog(VisualsTab,"thirdPerson","Third Person","Unlocks third-person camera with free zoom",false,setThirdPerson)

-- Player Tab
local flyBV,flyBG=nil,nil
local function stopFly() if flyBV then flyBV:Destroy() flyBV=nil end if flyBG then flyBG:Destroy() flyBG=nil end local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h.PlatformStand=false end end
local function updateFly()
	local c=LP.Character local r,h,cam=getRoot(c),c and c:FindFirstChildOfClass("Humanoid"),workspace.CurrentCamera
	if not st.fly or not c or not r or not h or not cam then if flyBV or flyBG then stopFly() end return end
	h.PlatformStand=true
	if not flyBV or flyBV.Parent~=r then if flyBV then flyBV:Destroy() end flyBV=make("BodyVelocity",{Name="ProHub_FlyBV",MaxForce=Vector3.new(1e9,1e9,1e9)},r) end
	if not flyBG or flyBG.Parent~=r then if flyBG then flyBG:Destroy() end flyBG=make("BodyGyro",{Name="ProHub_FlyBG",MaxTorque=Vector3.new(1e9,1e9,1e9),P=9e4},r) end
	flyBG.CFrame=cam.CFrame local md,cf=h.MoveDirection,cam.CFrame
	local fl=Vector3.new(cf.LookVector.X,0,cf.LookVector.Z) fl=fl.Magnitude>1e-4 and fl.Unit or Vector3.new(0,0,-1)
	local fr=Vector3.new(cf.RightVector.X,0,cf.RightVector.Z) fr=fr.Magnitude>1e-4 and fr.Unit or Vector3.new(1,0,0)
	local dir=md.Magnitude>0.05 and (cf.LookVector*md:Dot(fl)+cf.RightVector*md:Dot(fr)) or Vector3.zero
	local up=((UIS:IsKeyDown(Enum.KeyCode.Space) or h.Jump) and st.flySpeed) or (UIS:IsKeyDown(Enum.KeyCode.LeftControl) and -st.flySpeed) or 0
	flyBV.Velocity=(dir.Magnitude>0 and dir.Unit*st.flySpeed or Vector3.zero)+Vector3.new(0,up,0)
end
local function restoreCol() local c=LP.Character if not c then return end for _,pt in ipairs(c:GetDescendants()) do if pt:IsA("BasePart") and (pt.Name=="Torso" or pt.Name=="UpperTorso" or pt.Name=="LowerTorso" or pt.Name=="HumanoidRootPart" or pt.Name=="Head") then pt.CanCollide=true end end end

-- Combat Tab: Power Fling (Grab mode by default, max 5000)
local stopPowerFling
do
	local activeGrab=nil

	local function launchPart(part)
		if not part or not part.Parent or part.Anchored then return end
		if LP.Character and part:IsDescendantOf(LP.Character) then return end
		local cam=workspace.CurrentCamera
		local dir=cam and cam.CFrame.LookVector or Vector3.new(0,0,-1)
		local vel=dir*st.powerFlingPower
		pcall(function()
			local bv=make("BodyVelocity",{Name="ProHub_PowerFlingBV",MaxForce=Vector3.new(1e9,1e9,1e9),P=1e6,Velocity=vel},part)
			part.AssemblyLinearVelocity=vel
			part.AssemblyAngularVelocity=Vector3.new(math.random(-25,25),math.random(-25,25),math.random(-25,25))
			task.delay(0.22,function() if bv and bv.Parent then bv:Destroy() end end)
		end)
	end

	bind(workspace.ChildAdded,function(obj)
		if not alive or not st.powerFling then return end
		local ln=obj.Name:lower()
		if ln~="grabparts" and ln~="dragpart" then return end
		task.spawn(function()
			local tEnd=tick()+0.6
			local gp=nil
			while obj.Parent and tick()<tEnd do
				gp=extractGrabbedPart(obj)
				if gp then break end
				task.wait(0.03)
			end
			if not gp or not obj.Parent then return end
			local rec={model=obj,part=gp,launched=false}
			activeGrab=rec
			local ancConn
			ancConn=obj.AncestryChanged:Connect(function(_,parent)
				if parent~=nil then return end
				if ancConn then ancConn:Disconnect() end
				if activeGrab==rec then activeGrab=nil end
				if not rec.launched and alive and st.powerFling then
					rec.launched=true
					launchPart(rec.part)
				end
			end)
		end)
	end)

	bind(UIS.InputEnded,function(input)
		if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
			if activeGrab and not activeGrab.launched and alive and st.powerFling then
				local rec=activeGrab
				task.delay(0.04,function()
					if rec and (not rec.model or not rec.model.Parent) and not rec.launched then
						rec.launched=true
						activeGrab=nil
						launchPart(rec.part)
					end
				end)
			end
		end
	end)

	stopPowerFling=function()
		activeGrab=nil
	end

	addTog(CombatTab,"powerFling","Power Fling","Grab boost in camera direction",false,function(v)
		if not v then stopPowerFling() end
		notify("Power Fling: "..(v and "ON" or "OFF"))
	end)
	addSld(CombatTab,"powerFlingPower","Fling Power","Launch force applied to target",100,5000,500,25)
end

-- Misc Tab: Dildo (Visual mode by default)
local stopDildo,updateDildo
do
	local shaftFolder=nil
	local shaftItems={}
	local builtLen=0
	local BROWN_MAIN,BROWN_BUMP=Color3.fromRGB(128,78,52),Color3.fromRGB(62,34,22)
	local STEP=0.78

	local function getSlots(len)
		local n=math.clamp(math.floor(len or 12),4,20)
		local s={Vector3.new(-0.62,-0.22,-0.15),Vector3.new(0.62,-0.22,-0.15)}
		for i=1,n do s[#s+1]=Vector3.new(0,0,-0.35-(i-1)*STEP) end
		return s,n
	end

	local function clearShaft()
		if shaftFolder and shaftFolder.Parent then shaftFolder:Destroy() end
		shaftFolder=nil table.clear(shaftItems) builtLen=0
	end

	local function addBumpSet(parent,baseOff,radius,seed)
		for k=0,1 do
			local ang=seed*2.2+k*math.pi
			local bp=make("Part",{
				Name="ProHub_DildoBump",Shape=Enum.PartType.Ball,Anchored=true,
				CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false,
				Material=Enum.Material.Slate,Color=BROWN_BUMP,Size=Vector3.new(0.2,0.2,0.2)
			},parent)
			table.insert(shaftItems,{p=bp,off=CFrame.new(baseOff+Vector3.new(math.cos(ang)*radius,math.sin(ang)*radius,0))})
		end
	end

	local function buildShaft()
		clearShaft()
		local slots,n=getSlots(st.dildoLength)
		builtLen=n
		shaftFolder=make("Folder",{Name="ProHub_Dildo"},workspace)
		for i=1,#slots do
			local isBase=i<=2
			local isTip=i==#slots
			local sz=isBase and 1.5 or (isTip and 1.02 or 1.08)
			local pt=make("Part",{
				Name="ProHub_DildoSeg",Shape=Enum.PartType.Ball,Anchored=true,
				CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false,
				Material=Enum.Material.Ground,Color=BROWN_MAIN,Size=Vector3.new(sz,sz,sz)
			},shaftFolder)
			table.insert(shaftItems,{p=pt,off=CFrame.new(slots[i])})
			addBumpSet(shaftFolder,slots[i],sz*0.44,i)
		end
	end

	local function syncDildoState()
		if not alive or not st.dildo then
			clearShaft()
			return
		end
		if not shaftFolder or builtLen~=math.clamp(math.floor(st.dildoLength or 12),4,20) then buildShaft() end
	end

	stopDildo=clearShaft

	updateDildo=function()
		if not alive or not st.dildo then
			if shaftFolder then stopDildo() end
			return
		end
		local root=getRoot(LP.Character)
		if not root then return end
		local baseCF=root.CFrame*CFrame.new(0,-0.65,-0.55)
		local _,n=getSlots(st.dildoLength)
		if not shaftFolder or builtLen~=n then buildShaft() end
		for i=1,#shaftItems do
			local it=shaftItems[i]
			if it.p and it.p.Parent then it.p.CFrame=baseCF*it.off end
		end
	end

	addTog(MiscTab,"dildo","Dildo","Protruding brown sphere chain",false,function(v)
		syncDildoState()
		notify("Dildo: "..(v and "ON" or "OFF"))
	end)
	addSld(MiscTab,"dildoLength","Dildo Length","Number of shaft segments",4,20,12,1,function()
		if st.dildo then buildShaft() end
	end)
end

addTog(PlayerTab,"fly","Fly","Smooth directional flight",false,function(v) if not v then stopFly() end end)
addSld(PlayerTab,"flySpeed","Fly Speed","Flight movement speed",15,300,60,5)
addSld(PlayerTab,"walkSpeed","WalkSpeed","Character walking speed",16,250,16,1,function(v) local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h.WalkSpeed=v end end)
addSld(PlayerTab,"jumpPower","Jump Power","Character jump power",50,300,50,1,function(v) local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h.UseJumpPower=true h.JumpPower=v end end)
addTog(PlayerTab,"infJump","Infinity Jump","Jump repeatedly in mid-air",false)
addTog(PlayerTab,"noclip","Noclip","Walk through walls and objects",false,function(v) if not v then restoreCol() end end)

bind(UIS.JumpRequest,function() if alive and st.infJump then local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end end)
bind(RunService.Stepped,function() if alive and st.noclip and LP.Character then for _,pt in ipairs(LP.Character:GetDescendants()) do if pt:IsA("BasePart") and pt.CanCollide then pt.CanCollide=false end end end end)
bind(LP.CharacterAdded,function(c)
	bindCharGrab(c)
	local h=c:WaitForChild("Humanoid",5)
	if h then h.WalkSpeed,h.UseJumpPower,h.JumpPower=st.walkSpeed,true,st.jumpPower end
end)

-- Settings & Config System
addTog(SettingsTab,"notifications","Script Notifications","Enables popup notifications",true)
addTog(SettingsTab,"showComments","Show Comments On Functions","Shows descriptions under functions",false,refreshUI)

local cfgFolder,memCfgs="ProHub_99Nights",{}
local hasW,hasR,hasIf,hasDel,hasLs=type(writefile)=="function",type(readfile)=="function",type(isfile)=="function",type(delfile)=="function",type(listfiles)=="function"
local function ensureDir() if type(makefolder)=="function" and type(isfolder)=="function" then pcall(function() if not isfolder(cfgFolder) then makefolder(cfgFolder) end end) end end ensureDir()
local function cleanN(s) return type(s)=="string" and (s:gsub('[\\/:*?"<>|%.]',""):match("^%s*(.-)%s*$") or "") or "" end
local function wJson(fn,t) local ok,enc=pcall(function() return HttpService:JSONEncode(t) end) if not ok then return false end memCfgs[fn]=enc if hasW then ensureDir() pcall(function() writefile(cfgFolder.."/"..fn..".json",enc) end) end return true end
local function rJson(fn) local raw=memCfgs[fn] if not raw and hasR and hasIf then local p=cfgFolder.."/"..fn..".json" local ok,ex=pcall(isfile,p) if ok and ex then local rOk,txt=pcall(readfile,p) if rOk then raw,memCfgs[fn]=txt,txt end end end if not raw then return nil end local ok,dec=pcall(function() return HttpService:JSONDecode(raw) end) return (ok and type(dec)=="table") and dec or nil end
local function listCfgs()
	local out,seen={},{} local function add(n) local s=cleanN(n) if s~="" and not seen[s] then seen[s]=true table.insert(out,s) end end
	if hasLs then ensureDir() local ok,fs=pcall(listfiles,cfgFolder) if ok and type(fs)=="table" then for _,f in ipairs(fs) do local b=tostring(f):match("([^/\\]+)%.json$") if b and b:sub(1,4)=="cfg_" then add(b:sub(5)) end end end end
	for k in pairs(memCfgs) do if k:sub(1,4)=="cfg_" then add(k:sub(5)) end end if #out==0 then table.insert(out,"default") end table.sort(out) return out
end

local meta=rJson("_meta") or {auto=false,sel="default"} local selCfg=cleanN(meta.sel) if selCfg=="" then selCfg="default" end local autoLoad=meta.auto==true
local function saveMeta() wJson("_meta",{auto=autoLoad,sel=selCfg}) end
local CfgDrop
local function applyCfg(name,isAuto)
	local t=cleanN(name) if t=="" then return end local data=rJson("cfg_"..t) if not data then if not isAuto then notify("Config not found: "..t) end return end
	syncVis=true
	for k,c in pairs(cfgControls) do local v=data[k] if v~=nil and ((c.kind=="bool" and type(v)=="boolean") or (c.kind=="num" and type(v)=="number") or (c.kind=="str" and type(v)=="string") or (c.kind=="col" and type(v)=="table" and type(v.r)=="number")) then c.set(v) end end
	if st.aura then st.magicCircle=false if MCTog then pcall(function() MCTog:Set(false) end) end end
	syncVis=false refreshUI() selCfg=t saveMeta() notify((isAuto and "Auto-loaded config: " or "Loaded config: ")..t)
end

reg(SettingsTab:Input({Title="Config Name",Placeholder="default",Callback=function(txt) local t=cleanN(txt) if t~="" then selCfg=t end end}),"Config Name","Enter config name")
CfgDrop=addDrp(SettingsTab,nil,"Select Config","Choose existing config",listCfgs(),selCfg,function(v) local t=cleanN(v) if t~="" then selCfg=t saveMeta() end end)
local function refDrop() local l=listCfgs() pcall(function() if CfgDrop.Refresh then CfgDrop:Refresh(l) end end) end

addBtn(SettingsTab,"Save Config","Saves current settings",function() local t=cleanN(selCfg) if t=="" then t="default" end selCfg=t local snap={} for k,c in pairs(cfgControls) do snap[k]=c.get() end if wJson("cfg_"..t,snap) then saveMeta() refDrop() notify("Saved config: "..t) end end)
addBtn(SettingsTab,"Load Config","Loads selected config",function() applyCfg(selCfg,false) end)
addBtn(SettingsTab,"Delete Config","Deletes selected config",function() local t=cleanN(selCfg) if t=="" then return end memCfgs["cfg_"..t]=nil if hasDel and hasIf then pcall(function() local p=cfgFolder.."/cfg_"..t..".json" if isfile(p) then delfile(p) end end) end selCfg=listCfgs()[1] or "default" saveMeta() refDrop() notify("Deleted config: "..t) end)
addBtn(SettingsTab,"Refresh Configs","Updates config list",function() refDrop() notify("Configs refreshed") end)
addTog(SettingsTab,nil,"Auto Load Config","Auto-loads config on startup",autoLoad,function(v) autoLoad=v saveMeta() end,true)
if autoLoad then task.defer(function() applyCfg(selCfg,true) end) end

-- Telemetry & Place ID 126509999114328 Updater
local cachedDayLbl=nil
local function parseDay(v) if type(v)=="number" then return tostring(math.floor(v)) end if type(v)=="string" then return v:match("[Dd]ay%s*:?%s*(%d+)") or v:match("^(%d+)$") end end
local function getMatchDay()
	for _,c in ipairs({workspace,ReplicatedStorage}) do for _,a in ipairs({"Day","CurrentDay","Days"}) do local r=parseDay(c:GetAttribute(a)) if r then return r end end end
	for _,ch in ipairs(ReplicatedStorage:GetChildren()) do if ch:IsA("ValueBase") and (ch.Name=="Day" or ch.Name=="CurrentDay" or ch.Name=="Days") then local r=parseDay(ch.Value) if r then return r end end end
	if cachedDayLbl and cachedDayLbl.Parent then local r=parseDay(cachedDayLbl.Text) if r then return r end
	else local pg=LP:FindFirstChild("PlayerGui") if pg then for _,o in ipairs(pg:GetDescendants()) do if o:IsA("TextLabel") and o.Visible then local n=o.Text:match("^[Dd]ay%s*:?%s*(%d+)$") or o.Text:match("^День%s*:?%s*(%d+)$") if n then cachedDayLbl=o return n end end end end end
	return "0"
end

local univId=nil
task.spawn(function()
	while alive do
		if not univId then
			local ok,raw=pcall(function() return game:HttpGet("https://apis.roblox.com/universes/v1/places/"..tostring(PLACE_ID).."/universe") end)
			if ok and type(raw)=="string" then local dOk,dec=pcall(function() return HttpService:JSONDecode(raw) end) if dOk and type(dec)=="table" and type(dec.universeId)=="number" then univId=dec.universeId end end
			if not univId and game.GameId and game.GameId>0 then univId=game.GameId end
		end
		if univId and univId>0 then
			local ok,raw=pcall(function() return game:HttpGet("https://games.roblox.com/v1/games?universeIds="..tostring(univId)) end)
			if ok and type(raw)=="string" then local dOk,dec=pcall(function() return HttpService:JSONDecode(raw) end) if dOk and type(dec)=="table" and dec.data and dec.data[1] and type(dec.data[1].playing)=="number" then lastOnline=tostring(dec.data[1].playing) end end
		else lastOnline=tostring(#Players:GetPlayers()) end
		pcall(function() PlaceInfo:SetDesc("99 Nights Online: "..lastOnline) end) task.wait(10)
	end
end)

local frames,elapsed=0,0
bind(RunService.RenderStepped,function(dt)
	if not alive then return end
	pcall(updateVisuals,dt)
	if st.thirdPerson then pcall(updateThirdPerson) end
	pcall(updateFly)
	if updateDildo then pcall(updateDildo,dt) end
	local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if h then if st.walkSpeed~=16 and h.WalkSpeed~=st.walkSpeed then h.WalkSpeed=st.walkSpeed end if st.jumpPower~=50 then h.UseJumpPower=true if h.JumpPower~=st.jumpPower then h.JumpPower=st.jumpPower end end end
	frames+=1 elapsed+=dt
	if elapsed>=0.5 then
		local fps=math.floor(frames/elapsed+0.5) local ok,pV=pcall(function() return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end) local ping=(ok and pV) or math.floor(LP:GetNetworkPing()*1000)
		frames,elapsed=0,0
		pcall(function() ExecutorInfo:SetDesc("Executor: "..execName) PlayerInfo:SetDesc(string.format("Account Age: %d days",LP.AccountAge)) PlaceInfo:SetDesc("99 Nights Online: "..lastOnline) ServerInfo:SetDesc(string.format("Online: %d/%d",#Players:GetPlayers(),Players.MaxPlayers)) PingInfo:SetDesc(string.format("Ping: %d ms",ping)) FpsInfo:SetDesc(string.format("FPS: %d",fps)) MatchInfo:SetDesc("Day: "..getMatchDay()) end)
	end
end)

if getgenv then
	getgenv().ProHubCleanup=function()
		alive=false stopFly() if stopPowerFling then stopPowerFling() end if stopDildo then stopDildo() end if stopGrabTrail then stopGrabTrail() end if stopThirdPerson then stopThirdPerson() end
		if st.fpsBoost then setFpsBoost(false) end
		clearAura() removeMagicCircle(LP.Character) clearTint() restoreNicks() restoreCol()
		if st.fullbright then setFullbright(false) end if st.noFog then setNoFog(false) end if st.customFov then setCustomFov(false) end
		for _,c in ipairs(conns) do if c.Connected then c:Disconnect() end end
		if EspGui and EspGui.Parent then EspGui:Destroy() end
		pcall(function() Window:Destroy() end)
	end
end
