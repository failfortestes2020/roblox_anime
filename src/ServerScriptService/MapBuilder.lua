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
function Map.RailCard(card)
 local world=Workspace:FindFirstChild("ACL_World")
 local rail=world and world:FindFirstChild("CardRail")
 if not rail then return nil end
 local model=Instance.new("Model")
 model.Name="Rail_"..card.id
 model.Parent=rail
 local holder=part(model,"Card",Vector3.new(7,10,.5),CFrame.new(0,7,-182),Color3.fromRGB(25,29,48))
 holder.CanCollide=false
 local gui=Instance.new("SurfaceGui")
 gui.Face=Enum.NormalId.Front;gui.PixelsPerStud=45;gui.Parent=holder
 local label=Instance.new("TextLabel")
 label.Size=UDim2.fromScale(1,1);label.BackgroundColor3=Color3.fromRGB(24,28,45)
 label.TextColor3=Color3.new(1,1,1);label.TextScaled=true;label.TextWrapped=true
 label.Font=Enum.Font.GothamBold;label.Text=card.name;label.Parent=gui
 if card.image and card.image~="" then
  local image=Instance.new("ImageLabel")
  image.Size=UDim2.fromScale(1,.8);image.BackgroundTransparency=1
  image.Image=card.image;image.ScaleType=Enum.ScaleType.Fit;image.Parent=gui
  label.Position=UDim2.fromScale(0,.8);label.Size=UDim2.fromScale(1,.2)
 end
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
 local surface=Instance.new("SurfaceGui");surface.Face=Enum.NormalId.Front;surface.PixelsPerStud=50;surface.Parent=board
 local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundColor3=Color3.fromRGB(24,27,44);label.TextColor3=Color3.new(1,1,1);label.Font=Enum.Font.GothamBold;label.TextScaled=true;label.TextWrapped=true;label.Text=card.name.."\n$"..card.income.."/s";label.Parent=surface
 if card.image and card.image~="" then
  local image=Instance.new("ImageLabel");image.Size=UDim2.fromScale(1,.77);image.BackgroundTransparency=1;image.Image=card.image;image.ScaleType=Enum.ScaleType.Fit;image.Parent=surface
  label.Position=UDim2.fromScale(0,.77);label.Size=UDim2.fromScale(1,.23)
 end
end
return Map
