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
 part(world,"Island",Vector3.new(330,2,330),CFrame.new(0,-2,0),Color3.fromRGB(28,33,45),Enum.Material.Slate)
 part(world,"CentralPlaza",Vector3.new(65,1,65),CFrame.new(0,-.5,0),Color3.fromRGB(53,61,85),Enum.Material.Concrete)
 part(world,"CentralMonument",Vector3.new(10,16,10),CFrame.new(0,8,0),Color3.fromRGB(93,79,155),Enum.Material.Neon)
 local spawn=Instance.new("SpawnLocation");spawn.Name="CentralSpawn";spawn.Size=Vector3.new(10,1,10);spawn.CFrame=CFrame.new(0,1,24);spawn.Anchored=true;spawn.Neutral=true;spawn.Parent=world
 local bases={}
 for i=1,10 do
  local angle=(i-1)*math.pi/5
  local center=Vector3.new(math.cos(angle)*105,0,math.sin(angle)*105)
  local model=Instance.new("Model");model.Name="Base_"..i;model:SetAttribute("OwnerUserId",0);model.Parent=world
  local color=COLORS[(i-1)%#COLORS+1]
  part(model,"Platform",Vector3.new(44,1,38),CFrame.new(center+Vector3.new(0,-.4,0)),Color3.fromRGB(43,48,67))
  part(model,"Trim",Vector3.new(46,.35,40),CFrame.new(center+Vector3.new(0,-.95,0)),color,Enum.Material.Neon)
  local direction=Vector3.new(-math.cos(angle),0,-math.sin(angle))
  local face=CFrame.lookAt(center+Vector3.new(0,5,0),center+direction*10+Vector3.new(0,5,0))
  local title=sign(model,"BASE "..i.." | LIVRE",face*CFrame.new(0,0,17),Vector3.new(30,5,1))
  local slots={}
  for n=1,6 do
   local col=(n-1)%3;local row=math.floor((n-1)/3)
   local pos=center+Vector3.new((col-1)*12,0,(row-.5)*15)
   local pedestal=part(model,"Slot_"..n,Vector3.new(9,1,9),CFrame.new(pos+Vector3.new(0,.6,0)),Color3.fromRGB(66,72,99))
   part(model,"SlotGlow_"..n,Vector3.new(9.3,.2,9.3),CFrame.new(pos+Vector3.new(0,.1,0)),color,Enum.Material.Neon)
   local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Posicionar carta";prompt.ObjectText="Slot "..n;prompt.HoldDuration=.2;prompt.MaxActivationDistance=12;prompt.Parent=pedestal
   prompt.Triggered:Connect(function(player) onSlot(player,i,n) end)
   slots[n]={pedestal=pedestal,prompt=prompt}
  end
  bases[i]={model=model,title=title,slots=slots,center=center}
 end
 return bases
end
function Map.Display(base,slot,card)
 local pedestal=base.slots[slot].pedestal
 local old=pedestal:FindFirstChild("CardDisplay");if old then old:Destroy() end
 if not card then return end
 local board=part(pedestal,"CardDisplay",Vector3.new(6,8,.4),pedestal.CFrame*CFrame.new(0,4.6,0),Color3.fromRGB(25,29,48))
 board.CanCollide=false
 local surface=Instance.new("SurfaceGui");surface.Face=Enum.NormalId.Front;surface.PixelsPerStud=50;surface.Parent=board
 local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundColor3=Color3.fromRGB(24,27,44);label.TextColor3=Color3.new(1,1,1);label.Font=Enum.Font.GothamBold;label.TextScaled=true;label.TextWrapped=true;label.Text=card.name.."\n$"..card.income.."/s";label.Parent=surface
 if card.image and card.image~="" then
  local image=Instance.new("ImageLabel");image.Size=UDim2.fromScale(1,.77);image.BackgroundTransparency=1;image.Image=card.image;image.ScaleType=Enum.ScaleType.Fit;image.Parent=surface
  label.Position=UDim2.fromScale(0,.77);label.Size=UDim2.fromScale(1,.23)
 end
end
return Map
