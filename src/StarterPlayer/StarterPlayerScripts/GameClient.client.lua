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
local background=create('Frame',gui,{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(14,17,30),BorderSizePixel=0})
local panel=create('Frame',background,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(.9,0,.86,0),BackgroundColor3=Color3.fromRGB(25,29,48),BorderSizePixel=0})
create('UICorner',panel,{CornerRadius=UDim.new(0,18)})
create('UISizeConstraint',panel,{MaxSize=Vector2.new(850,650),MinSize=Vector2.new(300,340)})
create('TextLabel',panel,{Position=UDim2.new(.04,0,.03,0),Size=UDim2.new(.92,0,.08,0),BackgroundTransparency=1,Text='ANIME CARD LEGENDS',TextColor3=Color3.fromRGB(238,240,255),Font=Enum.Font.GothamBold,TextScaled=true,TextXAlignment=Enum.TextXAlignment.Left})
local stats=create('TextLabel',panel,{Position=UDim2.new(.04,0,.13,0),Size=UDim2.new(.92,0,.07,0),BackgroundTransparency=1,Text='Carregando...',TextColor3=Color3.fromRGB(255,207,100),Font=Enum.Font.GothamMedium,TextScaled=true,TextXAlignment=Enum.TextXAlignment.Left})
local function button(text,x,width)
 local b=create('TextButton',panel,{Position=UDim2.new(x,0,.23,0),Size=UDim2.new(width,0,.1,0),BackgroundColor3=Color3.fromRGB(66,77,130),Text=text,TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextScaled=true,BorderSizePixel=0})
 create('UICorner',b,{CornerRadius=UDim.new(0,10)})
 return b
end
local openBtn=button('ABRIR PACOTE (100)',.04,.42)
local collectionBtn=button('COLEÇÃO',.48,.23)
local rankBtn=button('RANKING',.73,.23)
local notice=create('TextLabel',panel,{Position=UDim2.new(.04,0,.35,0),Size=UDim2.new(.92,0,.09,0),BackgroundTransparency=1,Text='Abra um pacote para começar!',TextColor3=Color3.fromRGB(222,225,242),Font=Enum.Font.GothamMedium,TextScaled=true,TextWrapped=true})
local scroller=create('ScrollingFrame',panel,{Position=UDim2.new(.04,0,.46,0),Size=UDim2.new(.92,0,.5,0),BackgroundColor3=Color3.fromRGB(19,22,38),BorderSizePixel=0,ScrollBarThickness=6,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.fromOffset(0,0)})
create('UICorner',scroller,{CornerRadius=UDim.new(0,10)})
create('UIListLayout',scroller,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
create('UIPadding',scroller,{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
local state=nil
local busy=false
local function request(action)
 local ok,response=pcall(function() return remote:InvokeServer(action) end)
 if not ok then notice.Text='Erro de conexão. Tente novamente.';return nil end
 if response.error then notice.Text=response.error end
 if response.state then state=response.state end
 if state then stats.Text=string.format('MOEDAS: %d     PONTOS: %d',state.coins,state.score) end
 return response
end
local function clear()
 for _,child in ipairs(scroller:GetChildren()) do if child:IsA('TextLabel') or child:IsA('Frame') then child:Destroy() end end
end
local function entry(text,color)
 local label=create('TextLabel',scroller,{Size=UDim2.new(1,-10,0,48),BackgroundColor3=Color3.fromRGB(32,37,59),BorderSizePixel=0,Text='  '..text,TextColor3=color or Color3.new(1,1,1),TextSize=15,Font=Enum.Font.GothamMedium,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true})
 create('UICorner',label,{CornerRadius=UDim.new(0,8)})
end
local function collection()
 clear()
 if not state then return end
 local owned={}
 for id,qty in pairs(state.collection) do local card=Catalog.Get(id);if card then table.insert(owned,{card=card,qty=qty}) end end
 table.sort(owned,function(a,b) return a.card.power>b.card.power end)
 notice.Text=string.format('Sua coleção: %d / %d cartas únicas',#owned,#Catalog.Cards)
 if #owned==0 then entry('Você ainda não tem cartas.') end
 for _,item in ipairs(owned) do entry(string.format('%s  x%d  |  %s  |  %d pontos',item.card.name,item.qty,item.card.rarity,item.card.power),Catalog.Colors[item.card.rarity]) end
end
openBtn.MouseButton1Click:Connect(function()
 if busy then return end
 busy=true
 local result=request('open')
 if result and result.cardId then
  local card=Catalog.Get(result.cardId)
  notice.Text='VOCÊ ENCONTROU: '..card.name..' ['..card.rarity..']!'
  clear()
  entry('★ '..card.name..'  |  '..card.power..' pontos',Catalog.Colors[card.rarity])
 end
 task.wait(.3)
 busy=false
end)
collectionBtn.MouseButton1Click:Connect(collection)
rankBtn.MouseButton1Click:Connect(function()
 if busy then return end
 busy=true
 local result=request('ranking')
 clear()
 if result then
  notice.Text=result.rankingAvailable and 'TOP 10 COLECIONADORES' or 'Ranking indisponível no momento (DataStore)'
  for i,item in ipairs(result.ranking or {}) do entry(string.format('#%d  %s  —  %d pontos',i,item.name,item.score)) end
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
