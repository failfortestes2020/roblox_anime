local Players=game:GetService('Players')
local ReplicatedStorage=game:GetService('ReplicatedStorage')
local DataStoreService=game:GetService('DataStoreService')
local Catalog=require(ReplicatedStorage:WaitForChild('CardCatalog'))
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
local function snapshot(data)
 return {coins=data.coins,collection=table.clone(data.collection),score=Catalog.Score(data.collection),packPrice=Catalog.PackPrice}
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
local function save(player)
 local data=sessions[player]
 if not data then return end
 local payload={coins=data.coins,collection=table.clone(data.collection)}
 if not datastoreReady then return end
 local ok,err=pcall(function() store:SetAsync('p_'..player.UserId,payload) end)
 if not ok then warn('ACL save failed:',player.UserId,err) end
 local rankOk,rankErr=pcall(function() ranks:SetAsync(tostring(player.UserId),Catalog.Score(data.collection)) end)
 if not rankOk then warn('ACL rank failed:',rankErr) end
end
Players.PlayerAdded:Connect(function(player)
 local data={coins=500,collection={}}
 local ok,result=false,nil
 if datastoreReady then ok,result=pcall(function() return store:GetAsync('p_'..player.UserId) end) end
 if ok and type(result)=='table' then
  if type(result.coins)=='number' then data.coins=math.max(0,math.floor(result.coins)) end
  if type(result.collection)=='table' then
   for id,qty in pairs(result.collection) do
    if Catalog.Get(id) and type(qty)=='number' then data.collection[id]=math.clamp(math.floor(qty),0,1000000) end
   end
  end
 elseif datastoreReady and not ok then warn('ACL load failed:',player.UserId,result) end
 sessions[player]=data
 task.spawn(function()
  while player.Parent and sessions[player]==data do
   task.wait(30)
   if player.Parent and sessions[player]==data then data.coins+=50 end
  end
 end)
end)
Players.PlayerRemoving:Connect(function(player) save(player);sessions[player]=nil;lastRequest[player]=nil end)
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
 if now-(lastRequest[player] or 0)<0.2 then return {error='Aguarde um instante'} end
 lastRequest[player]=now
 if action=='state' then return {state=snapshot(data)} end
 if action=='open' then
  if data.coins<Catalog.PackPrice then return {error='Moedas insuficientes',state=snapshot(data)} end
  data.coins-=Catalog.PackPrice
  local card=draw()
  data.collection[card.id]=(data.collection[card.id] or 0)+1
  return {cardId=card.id,state=snapshot(data)}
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
