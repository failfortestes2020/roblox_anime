local Players=game:GetService('Players')
local ReplicatedStorage=game:GetService('ReplicatedStorage')
local player=Players.LocalPlayer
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
local inventory=create('Frame',gui,{AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-16),Size=UDim2.new(.8,0,0,88),BackgroundColor3=Color3.fromRGB(20,24,39),BackgroundTransparency=.12,BorderSizePixel=0})
create('UICorner',inventory,{CornerRadius=UDim.new(0,12)})
create('UISizeConstraint',inventory,{MaxSize=Vector2.new(780,88)})
local inventoryTitle=create('TextLabel',inventory,{Size=UDim2.new(1,0,0,21),BackgroundTransparency=1,Text='INVENTÁRIO | Selecione uma carta para colocar na base',TextColor3=Color3.fromRGB(235,240,255),TextSize=12,Font=Enum.Font.GothamBold})
local inventoryScroll=create('ScrollingFrame',inventory,{Position=UDim2.fromOffset(8,25),Size=UDim2.new(1,-16,0,56),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollingDirection=Enum.ScrollingDirection.X,CanvasSize=UDim2.fromOffset(0,0)})
local inventoryLayout=create('UIListLayout',inventoryScroll,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
local updateInventory
local state=nil
local busy=false
local function request(action)
 local ok,response=pcall(function() return remote:InvokeServer(action) end)
 if not ok then notice.Text='Erro de conexão. Tente novamente.';return nil end
 if response.error then notice.Text=response.error end
 if response.state then state=response.state end
 if state then stats.Text=string.format('MOEDAS: %d     RENDA: $%d/s',state.coins,state.score);if updateInventory then updateInventory() end end
 return response
end
updateInventory=function()
 for _,child in ipairs(inventoryScroll:GetChildren()) do if child:IsA('TextButton') then child:Destroy() end end
 if not state then return end
 local items={}
 for id,qty in pairs(state.collection or {}) do
  local card=Catalog.Get(id)
  if card and qty>0 then table.insert(items,{card=card,qty=qty}) end
 end
 table.sort(items,function(a,b) return a.card.income>b.card.income end)
 for i,item in ipairs(items) do
  local card=item.card
  local selected=state.selectedCardId==card.id
  local b=create('TextButton',inventoryScroll,{LayoutOrder=i,Size=UDim2.fromOffset(110,52),BackgroundColor3=selected and Color3.fromRGB(72,115,88) or Color3.fromRGB(46,53,75),Text=card.name..' x'..item.qty..'\\n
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
 table.sort(owned,function(a,b) return a.card.power>b.card.power end)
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
collection()
task.spawn(function()
 while gui.Parent do
  task.wait(10)
  request('state')
 end
end)
..card.income..'/s',TextWrapped=true,TextScaled=true,TextColor3=Catalog.Colors[card.rarity] or Color3.new(1,1,1),Font=Enum.Font.GothamBold,BorderSizePixel=0})
  create('UICorner',b,{CornerRadius=UDim.new(0,7)})
  b.MouseButton1Click:Connect(function()
   local result=request('select:'..card.id)
   if result and not result.error then notice.Text='Selecionada: '..card.name..'. Pressione E em um slot vazio.' end
  end)
 end
 inventoryScroll.CanvasSize=UDim2.fromOffset(#items*116,0)
 inventoryTitle.Text='INVENTÁRIO | '..#items..' tipos de cartas | Clique para selecionar'
end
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
 table.sort(owned,function(a,b) return a.card.power>b.card.power end)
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
collection()
task.spawn(function()
 while gui.Parent do
  task.wait(10)
  request('state')
 end
end)
