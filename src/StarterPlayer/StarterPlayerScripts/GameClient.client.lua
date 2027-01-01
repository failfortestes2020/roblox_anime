local Players=game:GetService('Players')
local ReplicatedStorage=game:GetService('ReplicatedStorage')
local player=Players.LocalPlayer
local UserInputService=game:GetService('UserInputService')
local RunService=game:GetService('RunService')
local Catalog=require(ReplicatedStorage:WaitForChild('CardCatalog'))
local remote=ReplicatedStorage:WaitForChild('CardGameRequest')
local gui=Instance.new('ScreenGui')
gui.Name='AnimeCardLegendsUI';gui.ResetOnSpawn=false;gui.IgnoreGuiInset=false;gui.Parent=player:WaitForChild('PlayerGui')
local function create(class,parent,props)
 local item=Instance.new(class)
 for k,v in pairs(props or {}) do item[k]=v end
 item.Parent=parent
 return item
end
local background=create('Frame',gui,{Size=UDim2.fromScale(1,1),BackgroundTransparency=.25,BackgroundColor3=Color3.fromRGB(14,17,30),BorderSizePixel=0})
local panel=create('Frame',background,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(.9,0,.75,0),BackgroundColor3=Color3.fromRGB(25,29,48),BorderSizePixel=0})
create('UICorner',panel,{CornerRadius=UDim.new(0,18)})
local toggle=create('TextButton',gui,{Position=UDim2.new(0,15,0,15),Size=UDim2.fromOffset(150,40),BackgroundColor3=Color3.fromRGB(65,75,130),Text='FECHAR MENU',TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=14})
create('UICorner',toggle,{CornerRadius=UDim.new(0,9)})
toggle.MouseButton1Click:Connect(function()
 local visible=not panel.Visible
 panel.Visible=visible;background.Visible=visible
 toggle.Text=visible and 'FECHAR MENU' or 'ABRIR CARTAS'
end)
create('UISizeConstraint',panel,{MaxSize=Vector2.new(850,600),MinSize=Vector2.new(300,340)})
create('TextLabel',panel,{Position=UDim2.new(.04,0,.03,0),Size=UDim2.new(.92,0,.08,0),BackgroundTransparency=1,Text='ANIME CARD LEGENDS',TextColor3=Color3.fromRGB(238,240,255),Font=Enum.Font.GothamBold,TextScaled=true,TextXAlignment=Enum.TextXAlignment.Left})
local stats=create('TextLabel',panel,{Position=UDim2.new(.04,0,.13,0),Size=UDim2.new(.92,0,.07,0),BackgroundTransparency=1,Text='Carregando...',TextColor3=Color3.fromRGB(255,207,100),Font=Enum.Font.GothamMedium,TextScaled=true,TextXAlignment=Enum.TextXAlignment.Left})
local function button(text,x,width)
 local b=create('TextButton',panel,{Position=UDim2.new(x,0,.23,0),Size=UDim2.new(width,0,.1,0),BackgroundColor3=Color3.fromRGB(66,77,130),Text=text,TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextScaled=true,BorderSizePixel=0})
 create('UICorner',b,{CornerRadius=UDim.new(0,10)})
 return b
end
local openBtn=button('PACOTE (100)',.04,.25)
local collectionBtn=button('COLEÇÃO',.30,.21)
local previewBtn=button('CATÁLOGO',.52,.22)
local rankBtn=button('RANKING',.75,.21)
local notice=create('TextLabel',panel,{Position=UDim2.new(.04,0,.35,0),Size=UDim2.new(.92,0,.09,0),BackgroundTransparency=1,Text='Abra um pacote para começar!',TextColor3=Color3.fromRGB(222,225,242),Font=Enum.Font.GothamMedium,TextScaled=true,TextWrapped=true})
local scroller=create('ScrollingFrame',panel,{Position=UDim2.new(.04,0,.46,0),Size=UDim2.new(.92,0,.5,0),BackgroundColor3=Color3.fromRGB(19,22,38),BorderSizePixel=0,ScrollBarThickness=6,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.fromOffset(0,0)})
create('UICorner',scroller,{CornerRadius=UDim.new(0,10)})
create('UIListLayout',scroller,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
create('UIPadding',scroller,{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
local inventory=create('Frame',gui,{AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-14),Size=UDim2.new(.82,0,0,92),BackgroundColor3=Color3.fromRGB(16,19,28),BackgroundTransparency=.06,BorderSizePixel=0})
create('UISizeConstraint',inventory,{MaxSize=Vector2.new(780,92),MinSize=Vector2.new(280,92)})
create('UICorner',inventory,{CornerRadius=UDim.new(0,9)})
create('UIStroke',inventory,{Color=Color3.fromRGB(83,95,119),Thickness=2})
create('UIPadding',inventory,{PaddingLeft=UDim.new(0,7),PaddingRight=UDim.new(0,7),PaddingTop=UDim.new(0,7),PaddingBottom=UDim.new(0,7)})
local inventoryScroll=create('ScrollingFrame',inventory,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollingDirection=Enum.ScrollingDirection.X,CanvasSize=UDim2.fromOffset(0,0)})
create('UIListLayout',inventoryScroll,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder,VerticalAlignment=Enum.VerticalAlignment.Center})
local updateInventory
-- Local portal animation also handles streamed parts.
local TweenService=game:GetService('TweenService')
local function animateVoid(node)
 if not node:IsA('UIGradient') then return end
 local surface=node:FindFirstAncestor('AnimatedVoid')
 if not surface then return end
 local disk=node.Parent.Parent
 local index=tonumber(disk.Name:match('^VoidRing(%d+)$'))
 local speed=index and (1.3+index*.34) or 6
 local direction=index and index%2==0 and -1 or 1
 node.Rotation=0
 TweenService:Create(node,TweenInfo.new(speed,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1),{Rotation=direction*360}):Play()
 if index then
  local size=.92-index*.14
  disk.Size=UDim2.fromScale(size,size*.83)
  TweenService:Create(disk,TweenInfo.new(.85+index*.08,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{
   Size=UDim2.fromScale(size+.1,(size+.1)*.83),
   Position=UDim2.fromScale(.5+direction*.035,.46)
  }):Play()
 end
end
workspace.DescendantAdded:Connect(animateVoid)
for _,node in ipairs(workspace:GetDescendants()) do animateVoid(node) end
print('[Cartas V4] Portais e animacao de equipar ativos')
local heldModel
local state=nil
local raisedJoints={}
local hotbarCards={}
local holdAnimationConnection
local equippedCardId
local holdingRig
local function clearHeld()
 if holdAnimationConnection then holdAnimationConnection:Disconnect();holdAnimationConnection=nil end
 if heldModel then heldModel:Destroy();heldModel=nil end
 if holdingRig then holdingRig:Disconnect();holdingRig=nil end
 for joint,_ in pairs(raisedJoints) do
  if joint.Parent then joint.Transform=CFrame.identity end
 end
 table.clear(raisedJoints)
end
local function showHeld(card)
 clearHeld()
 equippedCardId=card and card.id or nil
 if not card then return end
 local character=player.Character
 local head=character and character:FindFirstChild('Head')
 if not head then return end
 local board=Instance.new('Part')
 board.Name='HeldAnimeCard';board.Size=Vector3.new(2.4,3.3,.15)
 board.CanCollide=false;board.CanTouch=false;board.CanQuery=false;board.Massless=true
 board.Material=Enum.Material.SmoothPlastic;board.Color=Catalog.Colors[card.rarity] or Color3.new(1,1,1)
 board.Parent=character;heldModel=board
 board.Anchored=true
 board.CFrame=head.CFrame*CFrame.new(0,-1,-1.5)
 local surface=Instance.new('SurfaceGui');surface.Face=Enum.NormalId.Front;surface.PixelsPerStud=90;surface.Parent=board
 local image=Instance.new('ImageLabel');image.Size=UDim2.fromScale(1,1);image.BackgroundColor3=Color3.fromRGB(30,30,38);image.Image=card.image or '';image.ScaleType=Enum.ScaleType.Crop;image.Parent=surface
 local label=Instance.new('TextLabel');label.Position=UDim2.fromScale(0,.84);label.Size=UDim2.fromScale(1,.16);label.BackgroundColor3=Color3.fromRGB(20,20,27);label.TextColor3=Color3.new(1,1,1);label.TextScaled=true;label.TextWrapped=true;label.Text=card.name;label.Parent=surface
 surface.LightInfluence=0
 surface.CanvasSize=Vector2.new(360,495)
 local back=surface:Clone()
 back.Face=Enum.NormalId.Back
 back.Parent=board
 local torso=character:FindFirstChild('UpperTorso') or character:FindFirstChild('Torso')
 if not torso then clearHeld();return end
 board.LocalTransparencyModifier=1
 local started
 local retry=0
 local function bind()
  for _,j in ipairs(character:GetDescendants()) do
   local p,q,frame,reversed
   if j:IsA('Motor6D') then
    p,q,frame=j.Part0,j.Part1,j.C0
   elseif j.ClassName=='AnimationConstraint' and j.Attachment0 and j.Attachment1 then
    p,q,frame=j.Attachment0.Parent,j.Attachment1.Parent,j.Attachment0.CFrame
   end
   if p and q and j.ClassName=='AnimationConstraint' and (q==torso or p.Name:match('Hand$') or (p.Name:match('LowerArm$') and q.Name:match('UpperArm$'))) then
    p,q,frame,reversed=q,p,j.Attachment1.CFrame,true
   end
   if p and q then
    for _,side in ipairs({'Left','Right'}) do
     local upper=side..'UpperArm'
     local lower=side..'LowerArm'
     local shoulder=p==torso and (q.Name==upper or q.Name==side..' Arm')
     if shoulder or (p.Name==upper and q.Name==lower) or (p.Name==lower and q.Name==side..'Hand') then
      raisedJoints[j]={reversed=reversed,basis=frame.Rotation,shoulder=shoulder,side=side}
     end
    end
   end
  end
 end
 local left,right
 holdAnimationConnection=RunService.PreSimulation:Connect(function()
  if not board.Parent or not torso.Parent then clearHeld();return end
  local now=os.clock()
  if not started and now>=retry then
   retry=now+.4
   bind()
   left=character:FindFirstChild('LeftHand') or character:FindFirstChild('Left Arm')
   right=character:FindFirstChild('RightHand') or character:FindFirstChild('Right Arm')
   local found={}
   for j,data in pairs(raisedJoints) do
    if j.Parent and data.shoulder then found[data.side]=j.ClassName end
   end
   if left and right and found.Left and found.Right then
    started=now
    print('[Cartas V4] Ombros',found.Left,found.Right)
   end
  end
  if not started then return end
  local t=now-started
  local u=math.clamp(t/.72,0,1)
  local lift=u*u*(3-2*u)
  local angle=math.rad(24+lift*(142+1.5*math.sin(t*2.4)))
  for joint,data in pairs(raisedJoints) do
   if joint.Parent then
    if data.shoulder then
     local sign=data.side=='Left' and -1 or 1
     local rotation=CFrame.Angles(0,0,sign*.15*lift)*CFrame.Angles(angle,0,0)
     if data.reversed then rotation=rotation:Inverse() end
     joint.Transform=data.basis:Inverse()*rotation*data.basis
    else
     joint.Transform=CFrame.identity
    end
   end
  end
 end)
 local function grip(arm)
  if arm.Name:find(' Arm') then
   return arm.CFrame:PointToWorldSpace(Vector3.new(0,-arm.Size.Y*.44,0))
  end
  return arm.Position
 end
 holdingRig=RunService.PreRender:Connect(function()
  if not started or not board.Parent or not left.Parent or not right.Parent then return end
  local l,r=grip(left),grip(right)
  local span=r-l
  if span.Magnitude<.1 then return end
  local x=span.Unit
  local normal=x:Cross(torso.CFrame.UpVector)
  if normal.Magnitude<.1 then return end
  local up=normal.Unit:Cross(x)
  local width=math.max(2.4,span.Magnitude+.2)
  board.Size=Vector3.new(width,width*1.375,.15)
  board.CFrame=CFrame.fromMatrix((l+r)*.5,x,up)*CFrame.new(0,board.Size.Y*.5-.1,-.07)
  board.LocalTransparencyModifier=0
 end)
end
player.CharacterAdded:Connect(function()
 clearHeld()
 task.wait(1)
 if state and state.selectedCardId then showHeld(Catalog.Get(state.selectedCardId)) end
end)
local busy=false
local function request(action)
 local ok,response=pcall(function() return remote:InvokeServer(action) end)
 if not ok then notice.Text='Erro de conexão. Tente novamente.';return nil end
 if response.error then notice.Text=response.error end
 if response.state then
  state=response.state
  if state.selectedCardId~=equippedCardId or (not response.error and action:match('^select:')) then
   if state.selectedCardId then showHeld(Catalog.Get(state.selectedCardId)) else clearHeld();equippedCardId=nil end
  end
 end
 if state then stats.Text=string.format('MOEDAS: %d     RENDA: $%d/s',state.coins,state.score);if updateInventory then updateInventory() end end
 return response
end
updateInventory=function()
 table.clear(hotbarCards)
 for _,child in ipairs(inventoryScroll:GetChildren()) do if child:IsA('TextButton') then child:Destroy() end end
 if not state then return end
 local items={}
 for id,qty in pairs(state.collection or {}) do
  local card=Catalog.Get(id)
  if card and qty>0 then table.insert(items,{card=card,qty=qty}) end
 end
 table.sort(items,function(a,b)
  if a.card.income~=b.card.income then return a.card.income>b.card.income end
  return a.card.name<b.card.name
 end)
 for i,item in ipairs(items) do
  local card=item.card
  hotbarCards[i]=card
  local selected=state.selectedCardId==card.id
  local tint=Catalog.Colors[card.rarity] or Color3.new(1,1,1)
  local btn=create('TextButton',inventoryScroll,{LayoutOrder=i,Size=UDim2.fromOffset(74,74),BackgroundColor3=selected and Color3.fromRGB(57,67,87) or Color3.fromRGB(35,41,56),Text='',BorderSizePixel=0,ClipsDescendants=true})
  create('UICorner',btn,{CornerRadius=UDim.new(0,5)})
  create('UIStroke',btn,{Color=selected and Color3.fromRGB(255,255,255) or tint,Thickness=selected and 3 or 1.5,Transparency=selected and 0 or .2})
  local art=create('ImageLabel',btn,{Position=UDim2.fromOffset(4,4),Size=UDim2.new(1,-8,1,-8),BackgroundColor3=Color3.fromRGB(24,28,39),BorderSizePixel=0,Image=card.image or '',ScaleType=Enum.ScaleType.Crop})
  if not card.image or card.image=='' then
   create('TextLabel',art,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text=string.upper(string.sub(card.name,1,2)),TextSize=29,TextColor3=tint,Font=Enum.Font.GothamBlack})
  end
  create('Frame',btn,{Size=UDim2.new(1,0,0,4),BackgroundColor3=tint,BorderSizePixel=0})
  create('TextLabel',btn,{AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-3,1,-3),Size=UDim2.fromOffset(30,19),BackgroundTransparency=.12,BackgroundColor3=Color3.fromRGB(0,0,0),Text='x'..item.qty,TextColor3=Color3.new(1,1,1),TextSize=12,Font=Enum.Font.GothamBold})
  create('TextLabel',btn,{Position=UDim2.fromOffset(4,5),Size=UDim2.fromOffset(15,15),BackgroundColor3=Color3.fromRGB(0,0,0),BackgroundTransparency=.2,Text=tostring(i),TextColor3=Color3.fromRGB(225,230,240),TextSize=11,Font=Enum.Font.GothamBold})
  btn.MouseButton1Click:Connect(function()
   local result=request('select:'..card.id)
   if result and not result.error then notice.Text='Carta equipada: '..card.name end
  end)
 end
 inventoryScroll.CanvasSize=UDim2.fromOffset(#items*79,0)
end
local numberKeys={
 [Enum.KeyCode.One]=1,[Enum.KeyCode.Two]=2,[Enum.KeyCode.Three]=3,
 [Enum.KeyCode.Four]=4,[Enum.KeyCode.Five]=5,[Enum.KeyCode.Six]=6,
 [Enum.KeyCode.Seven]=7,[Enum.KeyCode.Eight]=8,[Enum.KeyCode.Nine]=9,
 [Enum.KeyCode.Zero]=10,
 [Enum.KeyCode.KeypadOne]=1,[Enum.KeyCode.KeypadTwo]=2,[Enum.KeyCode.KeypadThree]=3,
 [Enum.KeyCode.KeypadFour]=4,[Enum.KeyCode.KeypadFive]=5,[Enum.KeyCode.KeypadSix]=6,
 [Enum.KeyCode.KeypadSeven]=7,[Enum.KeyCode.KeypadEight]=8,[Enum.KeyCode.KeypadNine]=9,
 [Enum.KeyCode.KeypadZero]=10
}
UserInputService.InputBegan:Connect(function(input,processed)
 if processed or UserInputService:GetFocusedTextBox() then return end
 local index=numberKeys[input.KeyCode]
 local card=index and hotbarCards[index]
 if not card then return end
 local result=request('select:'..card.id)
 if result and not result.error then
  notice.Text='Carta equipada: '..card.name
 end
end)
local function clear()
 for _,child in ipairs(scroller:GetChildren()) do if child:IsA('TextLabel') or child:IsA('Frame') then child:Destroy() end end
end
local function entry(text,color)
 local label=create('TextLabel',scroller,{Size=UDim2.new(1,-10,0,48),BackgroundColor3=Color3.fromRGB(32,37,59),BorderSizePixel=0,Text='  '..text,TextColor3=color or Color3.new(1,1,1),TextSize=15,Font=Enum.Font.GothamMedium,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true})
 create('UICorner',label,{CornerRadius=UDim.new(0,8)})
end
local function cardTile(card,quantity,locked)
 local tint=Catalog.Colors[card.rarity] or Color3.new(1,1,1)
 local tile=create('Frame',scroller,{Size=UDim2.fromOffset(174,248),BackgroundColor3=Color3.fromRGB(31,33,49),BorderSizePixel=0})
 create('UICorner',tile,{CornerRadius=UDim.new(0,12)})
 create('UIStroke',tile,{Color=tint,Thickness=3})
 local image=create('ImageLabel',tile,{Position=UDim2.new(0,7,0,7),Size=UDim2.new(1,-14,0,174),BackgroundColor3=Color3.fromRGB(48,46,62),BorderSizePixel=0,ScaleType=Enum.ScaleType.Fit,Image=card.image or ''})
 create('UICorner',image,{CornerRadius=UDim.new(0,7)})
 if not card.image or card.image=='' then
  create('TextLabel',image,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text='ARTE EM BREVE\n'..string.upper(card.rarity),TextColor3=tint,TextScaled=true,Font=Enum.Font.GothamBold,TextWrapped=true})
 end
 create('TextLabel',tile,{Position=UDim2.new(0,6,0,184),Size=UDim2.new(1,-12,0,25),BackgroundTransparency=1,Text=card.name,TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextScaled=true,TextWrapped=true})
 create('TextLabel',tile,{Position=UDim2.new(0,6,0,211),Size=UDim2.new(1,-12,0,27),BackgroundTransparency=1,Text=string.format('%s  |  $%d/s  |  x%d',string.upper(card.rarity),card.income,quantity),TextColor3=tint,Font=Enum.Font.GothamMedium,TextScaled=true})
 if locked then
  create('TextLabel',image,{AnchorPoint=Vector2.new(.5,1),Position=UDim2.fromScale(.5,1),Size=UDim2.new(1,0,0,27),BackgroundColor3=Color3.fromRGB(18,20,34),BackgroundTransparency=.15,Text='NÃO OBTIDA',TextColor3=Color3.fromRGB(220,222,233),TextSize=12,Font=Enum.Font.GothamBold})
 end
 return tile
end
local function gridMode()
 local layout=scroller:FindFirstChildOfClass('UIListLayout')
 if layout then layout:Destroy() end
 if not scroller:FindFirstChildOfClass('UIGridLayout') then
  create('UIGridLayout',scroller,{CellSize=UDim2.fromOffset(174,248),CellPadding=UDim2.fromOffset(12,12),SortOrder=Enum.SortOrder.LayoutOrder})
 end
end
local function listMode()
 local layout=scroller:FindFirstChildOfClass('UIGridLayout')
 if layout then layout:Destroy() end
 if not scroller:FindFirstChildOfClass('UIListLayout') then
  create('UIListLayout',scroller,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
 end
end
local function collection()
 clear()
 gridMode()
 if not state then return end
 local owned={}
 for id,qty in pairs(state.collection) do local card=Catalog.Get(id);if card then table.insert(owned,{card=card,qty=qty}) end end
 table.sort(owned,function(a,b) return a.card.income>b.card.income end)
 notice.Text=string.format('Coleção: %d/%d | Na base: %d/6 | Feche o menu e use E nos slots',#owned,#Catalog.Cards,(function() local n=0;for _ in pairs(state.slots or {}) do n+=1 end;return n end)())
 if #owned==0 then cardTile(Catalog.Cards[1],0) end
 for _,item in ipairs(owned) do cardTile(item.card,item.qty) end
end
openBtn.MouseButton1Click:Connect(function()
 if busy then return end
 busy=true
 local result=request('open')
 if result and result.cardId then
  local card=Catalog.Get(result.cardId)
  notice.Text='VOCÊ ENCONTROU: '..card.name..' ['..card.rarity..']!'
  clear()
  gridMode()
  cardTile(card,1)
 end
 task.wait(.3)
 busy=false
end)
collectionBtn.MouseButton1Click:Connect(collection)
previewBtn.MouseButton1Click:Connect(function()
 clear()
 gridMode()
 local owned=state and state.collection or {}
 local sorted={}
 for _,card in ipairs(Catalog.Cards) do table.insert(sorted,card) end
 local order={Secret=6,Mythic=5,Legendary=4,Epic=3,Rare=2,Common=1}
 table.sort(sorted,function(a,b)
  local ar,br=order[a.rarity] or 0,order[b.rarity] or 0
  if ar~=br then return ar>br end
  return a.name<b.name
 end)
 local count=0
 for _,card in ipairs(sorted) do
  local qty=owned[card.id] or 0
  if qty>0 then count+=1 end
  cardTile(card,qty,qty==0)
 end
 notice.Text=string.format('CATÁLOGO COMPLETO: %d / %d desbloqueadas',count,#sorted)
end)
rankBtn.MouseButton1Click:Connect(function()
 if busy then return end
 busy=true
 local result=request('ranking')
 clear()
 listMode()
 if result then
  notice.Text=result.rankingAvailable and 'TOP 10 COLECIONADORES' or 'Ranking indisponível no momento (DataStore)'
  for i,item in ipairs(result.ranking or {}) do entry(string.format('#%d  %s  —  $%d/s',i,item.name,item.score)) end
  if #(result.ranking or {})==0 then entry('Nenhuma pontuação publicada ainda. Aguarde o salvamento.') end
 end
 busy=false
end)
request('state')
if state and not state.selectedCardId then
 local first=hotbarCards[1]
 if first then
  request('select:'..first.id)
 end
end
collection()
task.spawn(function()
 while gui.Parent do
  task.wait(10)
  request('state')
 end
end)
