local Map = {}
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local COLORS = {Color3.fromRGB(70,145,255),Color3.fromRGB(255,110,125),Color3.fromRGB(155,100,255),Color3.fromRGB(75,205,165),Color3.fromRGB(255,190,80)}
local function part(parent,name,size,cf,color,material)
 local p=Instance.new("Part")
 p.Name=name;p.Size=size;p.CFrame=cf;p.Anchored=true;p.Color=color;p.Material=material or Enum.Material.SmoothPlastic
 p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent
 return p
end
local function sign(parent,text,cf,size)
 local p=part(parent,"Sign",size,cf,Color3.fromRGB(25,30,48))
 local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Front;gui.PixelsPerStud=40;gui.Parent=p
 local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.Text=text;label.TextScaled=true;label.TextColor3=Color3.new(1,1,1);label.Font=Enum.Font.GothamBold;label.Parent=gui
 return label
end
function Map.Build(onSlot)
 local old=Workspace:FindFirstChild("ACL_World");if old then old:Destroy() end
 local world=Instance.new("Folder");world.Name="ACL_World";world.Parent=Workspace
 part(world,"Island",Vector3.new(390,2,430),CFrame.new(0,-2,0),Color3.fromRGB(28,33,45),Enum.Material.Slate)
 local spawn=Instance.new("SpawnLocation");spawn.Name="CentralSpawn";spawn.Size=Vector3.new(10,1,10);spawn.CFrame=CFrame.new(0,1,24);spawn.Anchored=true;spawn.Neutral=true;spawn.Transparency=1;spawn.CanCollide=false;spawn.Parent=world
 local bases={}
 for i=1,10 do
  local side=i<=5 and -1 or 1
  local lane=(i-1)%5
  local center=Vector3.new(side*120,0,(lane-2)*78)
  local model=Instance.new("Model");model.Name="Base_"..i;model:SetAttribute("OwnerUserId",0);model.Parent=world
  local color=COLORS[(i-1)%#COLORS+1]
  local origin=CFrame.lookAt(center,center+Vector3.new(-side,0,0))
  local function at(x,y,z) return origin*CFrame.new(x,y,z) end
  local steel=Color3.fromRGB(52,60,76)
  local wall=Color3.fromRGB(82,91,108)
  local glass=Color3.fromRGB(35,53,70)
  part(model,"WarehouseFloor",Vector3.new(68,1,70),at(0,-.3,0),Color3.fromRGB(47,52,64),Enum.Material.Concrete)
  part(model,"FoundationTrim",Vector3.new(70,.35,72),at(0,-.95,0),color,Enum.Material.Neon)
  part(model,"Roof",Vector3.new(70,2,72),at(0,23,0),steel,Enum.Material.Metal)
  part(model,"BackWall",Vector3.new(68,23,2),at(0,11,35),wall,Enum.Material.Concrete)
  for _,x in ipairs({-34,34}) do
   part(model,"SideWall",Vector3.new(2,23,70),at(x,11,0),wall,Enum.Material.Concrete)
   for _,z in ipairs({-22,0,22}) do
    local window=part(model,"SealedSideWindow",Vector3.new(2.2,7,10),at(x,14,z),glass,Enum.Material.Glass)
    window.Transparency=.2
    part(model,"WindowBar",Vector3.new(2.5,7,.6),at(x,14,z),steel,Enum.Material.Metal)
   end
  end
  part(model,"FrontLeft",Vector3.new(17,23,2),at(-25.5,11,-35),wall,Enum.Material.Concrete)
  part(model,"FrontRight",Vector3.new(17,23,2),at(25.5,11,-35),wall,Enum.Material.Concrete)
  part(model,"GarageLintel",Vector3.new(34,8,2),at(0,19,-35),steel,Enum.Material.Metal)
  for _,x in ipairs({-17,17}) do
   part(model,"GarageFrame",Vector3.new(1,15,2.5),at(x,7,-35),color,Enum.Material.Metal)
  end
  part(model,"GarageThreshold",Vector3.new(34,.3,5),at(0,.15,-37),color,Enum.Material.Metal)
  part(model,"FrontSignPanel",Vector3.new(31,5,1),at(0,20,-36.3),steel,Enum.Material.Metal)
  local title=sign(model,"BASE "..i.." | LIVRE",at(0,20,-37),Vector3.new(30,4,1))
  for _,x in ipairs({-22,0,22}) do
   for _,z in ipairs({-19,19}) do
    local fixture=part(model,"CeilingLight",Vector3.new(14,.35,5),at(x,21,z),Color3.fromRGB(240,245,255),Enum.Material.Neon)
    fixture.CanCollide=false
    local lamp=Instance.new("PointLight")
    lamp.Name="WarehouseLighting"
    lamp.Brightness=2.5
    lamp.Range=48
    lamp.Color=Color3.fromRGB(245,247,255)
    lamp.Shadows=false
    lamp.Parent=fixture
   end
  end
  local slots={}
  for n=1,6 do
   local side=n<=3 and -1 or 1
   local row=(n-1)%3
   local pos=at(side*25,0,(row-1)*21)
   local pedestal=part(model,"Slot_"..n,Vector3.new(9,1,9),pos*CFrame.new(0,.6,0),Color3.fromRGB(66,72,99))
   pedestal:SetAttribute("WallSide",side)
   part(model,"SlotGlow_"..n,Vector3.new(9.3,.2,9.3),pos*CFrame.new(0,.1,0),color,Enum.Material.Neon)
   local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Posicionar carta";prompt.ObjectText="Slot "..n;prompt.HoldDuration=.2;prompt.MaxActivationDistance=12;prompt.Parent=pedestal
   prompt.Triggered:Connect(function(player) onSlot(player,i,n) end)
   slots[n]={pedestal=pedestal,prompt=prompt}
  end
  bases[i]={model=model,title=title,slots=slots,center=center,spawn=at(0,5,-19).Position}
 end
 local track=Instance.new("Folder")
 track.Name="CardRail"
 track.Parent=world
 part(track,"TrackBed",Vector3.new(22,.6,390),CFrame.new(0,-.25,0),Color3.fromRGB(37,43,58),Enum.Material.Metal)
 for _,x in ipairs({-8,8}) do
  part(track,"Rail",Vector3.new(1.1,.6,385),CFrame.new(x,.35,0),Color3.fromRGB(105,211,255),Enum.Material.Neon)
 end
 for z=-185,185,10 do
  part(track,"RailTie",Vector3.new(19,.35,2),CFrame.new(0,.1,z),Color3.fromRGB(92,104,126),Enum.Material.Metal)
 end
 for _,z in ipairs({-194,194}) do
  local portal=part(track,"Portal",Vector3.new(25,29,3),CFrame.new(0,14,z),Color3.fromRGB(97,53,179),Enum.Material.Neon)
  portal.Transparency=.35
  portal.CanCollide=false
  local light=Instance.new("PointLight")
  light.Brightness=2;light.Range=35;light.Parent=portal
 end
 return bases
end
local function decorateCard(board,card)
 local rarityColors={Common=Color3.fromRGB(175,180,190),Rare=Color3.fromRGB(70,145,255),Epic=Color3.fromRGB(180,95,255),Legendary=Color3.fromRGB(255,196,48),Mythic=Color3.fromRGB(255,80,110),Secret=Color3.fromRGB(65,240,220)}
 local accent=rarityColors[card.rarity] or Color3.new(1,1,1)
 board.Color=Color3.fromRGB(12,15,24)
 board.Material=Enum.Material.SmoothPlastic
 for _,face in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do
  local gui=Instance.new("SurfaceGui")
  gui.Name="CardArtwork";gui.Face=face;gui.PixelsPerStud=90
  gui.LightInfluence=0;gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
  gui.ClipsDescendants=true;gui.Parent=board
  local backing=Instance.new("Frame")
  backing.Name="FullBleedCanvas";backing.Size=UDim2.fromScale(1,1)
  backing.BackgroundColor3=Color3.fromRGB(14,17,26);backing.BorderSizePixel=0;backing.ClipsDescendants=true
  backing.Parent=gui
  local art=Instance.new("ImageLabel")
  art.Name="CharacterArt";art.Position=UDim2.fromScale(0,0)
  art.Size=UDim2.fromScale(1,1);art.BackgroundTransparency=1
  art.BorderSizePixel=0;art.Image=card.image or ""
  art.ScaleType=Enum.ScaleType.Crop;art.ResampleMode=Enum.ResamplerMode.Default
  art.Parent=backing
  if not card.image or card.image=="" then
   local placeholder=Instance.new("TextLabel")
   placeholder.Size=UDim2.fromScale(1,1);placeholder.BackgroundTransparency=1
   placeholder.Text=string.upper(string.sub(card.name,1,1));placeholder.Font=Enum.Font.GothamBlack
   placeholder.TextScaled=true;placeholder.TextColor3=accent;placeholder.Parent=backing
  end
  local shade=Instance.new("Frame")
  shade.Name="BottomShade";shade.AnchorPoint=Vector2.new(0,1)
  shade.Position=UDim2.fromScale(0,1);shade.Size=UDim2.fromScale(1,.11)
  shade.BackgroundColor3=Color3.fromRGB(7,10,17);shade.BackgroundTransparency=.55
  shade.BorderSizePixel=0;shade.Parent=backing
  local outline=Instance.new("UIStroke")
  outline.Name="RarityFrame";outline.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  outline.Color=accent;outline.Thickness=7;outline.Transparency=.04;outline.Parent=backing
  local inner=Instance.new("Frame")
  inner.Name="InnerFrame";inner.Position=UDim2.fromScale(.017,.017)
  inner.Size=UDim2.fromScale(.966,.966);inner.BackgroundTransparency=1
  inner.Parent=backing
  local innerStroke=Instance.new("UIStroke")
  innerStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  innerStroke.Color=Color3.fromRGB(240,244,255);innerStroke.Thickness=2
  innerStroke.Transparency=.5;innerStroke.Parent=inner
  for _,corner in ipairs({
   {UDim2.fromScale(.035,.025),UDim2.fromScale(.20,.012)},
   {UDim2.fromScale(.765,.025),UDim2.fromScale(.20,.012)},
   {UDim2.fromScale(.035,.963),UDim2.fromScale(.20,.012)},
   {UDim2.fromScale(.765,.963),UDim2.fromScale(.20,.012)}
  }) do
   local ornament=Instance.new("Frame")
   ornament.Name="RarityAccent";ornament.Position=corner[1];ornament.Size=corner[2]
   ornament.BackgroundColor3=accent;ornament.BorderSizePixel=0;ornament.Parent=backing
  end
 end
 local info=Instance.new("BillboardGui")
 info.Name="FloatingCardInfo";info.Adornee=board;info.AlwaysOnTop=false
 info.Size=UDim2.new(6.5,0,2.9,0)
 info.StudsOffsetWorldSpace=Vector3.new(0,board.Size.Y/2+3.2,0)
 info.MaxDistance=45;info.Parent=board
 local panel=Instance.new("Frame")
 panel.Name="TransparentBlackCard";panel.Size=UDim2.fromScale(1,1)
 panel.BackgroundColor3=Color3.fromRGB(0,0,0);panel.BackgroundTransparency=.28
 panel.BorderSizePixel=0;panel.Parent=info
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(.12,0);corner.Parent=panel
 local stroke=Instance.new("UIStroke");stroke.Color=accent;stroke.Thickness=1.5;stroke.Transparency=.15;stroke.Parent=panel
 local padding=Instance.new("UIPadding")
 padding.PaddingTop=UDim.new(.045,0);padding.PaddingBottom=UDim.new(.045,0)
 padding.PaddingLeft=UDim.new(.055,0);padding.PaddingRight=UDim.new(.055,0);padding.Parent=panel
 local layout=Instance.new("UIListLayout")
 layout.FillDirection=Enum.FillDirection.Vertical;layout.HorizontalAlignment=Enum.HorizontalAlignment.Center
 layout.VerticalAlignment=Enum.VerticalAlignment.Center;layout.SortOrder=Enum.SortOrder.LayoutOrder
 layout.Padding=UDim.new(.025,0);layout.Parent=panel
 local function line(name,order,height,value,textColor)
  local label=Instance.new("TextLabel")
  label.Name=name;label.LayoutOrder=order;label.Size=UDim2.new(1,0,height,0)
  label.BackgroundTransparency=1;label.Text=value;label.TextColor3=textColor
  label.TextScaled=true;label.TextWrapped=true;label.Font=Enum.Font.GothamBold
  label.Parent=panel
  return label
 end
 line("Price",1,.30,"$"..tostring(card.price or 0),Color3.fromRGB(255,227,116))
 line("CharacterName",2,.37,card.name,Color3.new(1,1,1))
 line("Rarity",3,.21,string.upper(card.rarity),accent)
end
function Map.RailCard(card)
 local world=Workspace:FindFirstChild("ACL_World")
 local rail=world and world:FindFirstChild("CardRail")
 if not rail then return nil end
 local model=Instance.new("Model")
 model.Name="Rail_"..card.id
 model.Parent=rail
 local holder=part(model,"Card",Vector3.new(7,10,.5),CFrame.new(0,7,-182),Color3.fromRGB(25,29,48))
 holder.CanCollide=false
 decorateCard(holder,card)
 local prompt=Instance.new("ProximityPrompt")
 prompt.ActionText="Coletar carta";prompt.ObjectText=card.name
 prompt.MaxActivationDistance=12;prompt.HoldDuration=.4;prompt.Parent=holder
 return model,holder,prompt
end
function Map.Display(base,slot,card)
 local pedestal=base.slots[slot].pedestal
 local old=pedestal:FindFirstChild("CardDisplay");if old then old:Destroy() end
 if not card then return end
 local side=pedestal:GetAttribute("WallSide") or -1
 local facing=side==-1 and -math.pi/2 or math.pi/2
 local board=part(pedestal,"CardDisplay",Vector3.new(6,8,.4),pedestal.CFrame*CFrame.new(0,4.6,0)*CFrame.Angles(0,facing,0),Color3.fromRGB(25,29,48))
 board.CanCollide=false
 decorateCard(board,card)
end
return Map
