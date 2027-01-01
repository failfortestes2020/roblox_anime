local Players=game:GetService('Players')
local ReplicatedStorage=game:GetService('ReplicatedStorage')
local DataStoreService=game:GetService('DataStoreService')
local RunService=game:GetService('RunService')
local Catalog=require(ReplicatedStorage:WaitForChild('CardCatalog'))
local Map=require(script.Parent:WaitForChild('MapBuilder'))
local store, ranks
local datastoreReady = false
if game.GameId ~= 0 then
 datastoreReady = pcall(function()
  store=DataStoreService:GetDataStore('ACL_Player_v1')
  ranks=DataStoreService:GetOrderedDataStore('ACL_Ranking_v1')
 end)
end
if not datastoreReady then warn('ACL: DataStore indisponível; progresso temporário nesta sessão.') end
local rng=Random.new()
local remote=Instance.new('RemoteFunction')
remote.Name='CardGameRequest'
remote.Parent=ReplicatedStorage
local sessions={}
local lastRequest={}
local bases
local assigned={}
local function income(data)
 local total=0
 for _,id in pairs(data.slots) do local card=Catalog.Get(id);if card then total+=card.income end end
 return total
end
local function refreshBase(player)
 local index=assigned[player];local data=sessions[player]
 if not index or not data then return end
 for slot=1,6 do Map.Display(bases[index],slot,Catalog.Get(data.slots[slot])) end
end
local function assignBase(player)
 if assigned[player] then return end
 for i=1,10 do
  if bases[i].model:GetAttribute('OwnerUserId')==0 then
   assigned[player]=i;bases[i].model:SetAttribute('OwnerUserId',player.UserId)
   bases[i].title.Text=player.DisplayName..' | 6 SLOTS'
   refreshBase(player)
   return
  end
 end
end
bases=Map.Build(function(player,index,slot)
 if assigned[player]~=index then return end
 local data=sessions[player];if not data then return end
 if data.slots[slot] then return end
 local used={}
 for _,id in pairs(data.slots) do used[id]=(used[id] or 0)+1 end
 local best
 for id,qty in pairs(data.collection) do
  local card=Catalog.Get(id)
  if card and qty>(used[id] or 0) and (not best or card.income>best.income) then best=card end
 end
 if data.selectedCardId then
  local selected=Catalog.Get(data.selectedCardId)
  if selected and (data.collection[selected.id] or 0)>(used[selected.id] or 0) then best=selected else return end
 end
 if best then data.slots[slot]=best.id;refreshBase(player) end
end)
local function snapshot(data)
 return {coins=data.coins,collection=table.clone(data.collection),score=income(data),income=income(data),slots=table.clone(data.slots),base=assigned[data.player],packPrice=Catalog.PackPrice,selectedCardId=data.selectedCardId}
end
local function draw()
 local roll=rng:NextInteger(1,1000)
 local total=0
 local rarity='Common'
 for _,name in ipairs({'Secret','Mythic','Legendary','Epic','Rare','Common'}) do
  total+=Catalog.Weights[name]
  if roll<=total then rarity=name;break end
 end
 local choices={}
 for _,card in ipairs(Catalog.Cards) do if card.rarity==rarity then table.insert(choices,card) end end
 return choices[rng:NextInteger(1,#choices)]
end
local activeRail=0
local MAX_RAIL=8
local function spawnRailCard()
 if activeRail>=MAX_RAIL then return end
 local card=draw()
 local model,holder,prompt=Map.RailCard(card)
 if not model then return end
 activeRail+=1
 local claimed=false
 prompt.Triggered:Connect(function(player)
  if claimed then return end
  local data=sessions[player]
  if not data then return end
  claimed=true
  data.collection[card.id]=(data.collection[card.id] or 0)+1
  model:Destroy()
 end)
 local startZ=-194
 local endZ=194
 local duration=75
 local started=os.clock()
 local connection
 connection=RunService.Heartbeat:Connect(function()
  if not model.Parent or not holder.Parent then
   if connection then connection:Disconnect() end
   return
  end
  local progress=math.clamp((os.clock()-started)/duration,0,1)
  local z=startZ+(endZ-startZ)*progress
  local rotation=(os.clock()-started)*math.rad(18)
  holder.CFrame=CFrame.new(0,7,z)*CFrame.Angles(0,rotation,0)
  if progress>=1 then
   connection:Disconnect()
   model:Destroy()
  end
 end)
 model.Destroying:Connect(function() activeRail-=1 end)
end
task.spawn(function()
 while true do
  task.wait(6)
  spawnRailCard()
 end
end)
local function save(player)
 local data=sessions[player]
 if not data then return end
 local payload={coins=data.coins,collection=table.clone(data.collection),slots=table.clone(data.slots)}
 if not datastoreReady then return end
 local ok,err=pcall(function() store:SetAsync('p_'..player.UserId,payload) end)
 if not ok then warn('ACL save failed:',player.UserId,err) end
 local rankOk,rankErr=pcall(function() ranks:SetAsync(tostring(player.UserId),income(data)) end)
 if not rankOk then warn('ACL rank failed:',rankErr) end
end
Players.PlayerAdded:Connect(function(player)
 local data={coins=500,collection={},slots={},player=player}
 local ok,result=false,nil
 if datastoreReady then ok,result=pcall(function() return store:GetAsync('p_'..player.UserId) end) end
 if ok and type(result)=='table' then
  if type(result.coins)=='number' then data.coins=math.max(0,math.floor(result.coins)) end
  if type(result.slots)=='table' then
   for i=1,6 do if type(result.slots[i])=='string' and Catalog.Get(result.slots[i]) then data.slots[i]=result.slots[i] end end
  end
  if type(result.collection)=='table' then
   for id,qty in pairs(result.collection) do
    if Catalog.Get(id) and type(qty)=='number' then data.collection[id]=math.clamp(math.floor(qty),0,1000000) end
   end
  end
 elseif datastoreReady and not ok then warn('ACL load failed:',player.UserId,result) end
 local used={}
 for i=1,6 do
  local id=data.slots[i]
  if id then used[id]=(used[id] or 0)+1;if used[id]>(data.collection[id] or 0) then data.slots[i]=nil end end
 end
 sessions[player]=data
 assignBase(player)
 player.CharacterAdded:Connect(function(character)
  local root=character:WaitForChild('HumanoidRootPart',10)
  local index=assigned[player]
  if root and index then root.CFrame=CFrame.new(bases[index].spawn) end
 end)
 task.spawn(function()
  while player.Parent and sessions[player]==data do
   task.wait(30)
   if player.Parent and sessions[player]==data then data.coins+=income(data)*30 end
  end
 end)
end)
Players.PlayerRemoving:Connect(function(player)
 save(player)
 local index=assigned[player]
 if index then
  bases[index].model:SetAttribute('OwnerUserId',0)
  bases[index].title.Text='BASE '..index..' | LIVRE'
  for slot=1,6 do Map.Display(bases[index],slot,nil) end
 end
 assigned[player]=nil;sessions[player]=nil;lastRequest[player]=nil
end)
game:BindToClose(function()
 local pending=0
 for player in pairs(sessions) do
  pending+=1
  task.spawn(function() save(player);pending-=1 end)
 end
 local deadline=os.clock()+25
 while pending>0 and os.clock()<deadline do task.wait(.1) end
end)
remote.OnServerInvoke=function(player,action)
 if type(action)~='string' then return {error='Pedido inválido'} end
 local data=sessions[player]
 if not data then return {error='Dados ainda carregando'} end
 local now=os.clock()
 local key=action:match('^select:') and 'select' or 'general'
 local times=lastRequest[player] or {}
 lastRequest[player]=times
 if times[key] and now-times[key]<(key=='select' and .05 or .2) then return {error='Aguarde um instante'} end
 times[key]=now
 if action=='state' then return {state=snapshot(data)} end
 if action=='open' then
  if data.coins<Catalog.PackPrice then return {error='Moedas insuficientes',state=snapshot(data)} end
  data.coins-=Catalog.PackPrice
  local card=draw()
  data.collection[card.id]=(data.collection[card.id] or 0)+1
  return {cardId=card.id,state=snapshot(data)}
 end
 if action=='remove' then
  return {error='Use a acao remove:numero do slot',state=snapshot(data)}
 end
 local slotNumber=action:match('^remove:(%d+)')
 if slotNumber then
  local slot=tonumber(slotNumber)
  if slot and slot>=1 and slot<=6 then
   data.slots[slot]=nil
   refreshBase(player)
   return {state=snapshot(data)}
  end
 end
 local selectId=action:match('^select:(.+)')
 if selectId then
  if not Catalog.Get(selectId) or (data.collection[selectId] or 0)<1 then return {error='Carta indisponivel',state=snapshot(data)} end
  data.selectedCardId=selectId
  return {state=snapshot(data)}
 end
 if action=='ranking' then
  local entries={}
  local ok,pages=false,nil
  if datastoreReady then ok,pages=pcall(function() return ranks:GetSortedAsync(false,10) end) end
  if ok then
   for _,entry in ipairs(pages:GetCurrentPage()) do
    local userId=tonumber(entry.key)
    local name='Jogador '..entry.key
    if userId then
     local nameOk,username=pcall(function() return Players:GetNameFromUserIdAsync(userId) end)
     if nameOk then name=username end
    end
    table.insert(entries,{name=name,score=entry.value})
   end
  end
  return {ranking=entries,rankingAvailable=ok}
 end
 return {error='Ação desconhecida'}
end
task.spawn(function()
 while true do
  task.wait(90)
  for player in pairs(sessions) do task.spawn(save,player) end
 end
end)
