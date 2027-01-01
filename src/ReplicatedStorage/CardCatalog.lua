local Catalog = {}
Catalog.PackPrice = 100
Catalog.StartSlots = 6
Catalog.Cards = {
 -- Fan prototype only: Gachiakuta characters require licensing before public release.
 {id='g_rudo',name='Rudo',rarity='Common',income=1,series='Gachiakuta',image=''},
 {id='g_enjin',name='Enjin',rarity='Common',income=1,series='Gachiakuta',image=''},
 {id='g_zanka',name='Zanka',rarity='Rare',income=6,series='Gachiakuta',image=''},
 {id='g_riyo',name='Riyo',rarity='Rare',income=5,series='Gachiakuta',image=''},
 {id='g_jabber',name='Jabber',rarity='Epic',income=18,series='Gachiakuta',image=''},
 {id='g_fu',name='Fu',rarity='Epic',income=22,series='Gachiakuta',image=''},
 {id='g_regto',name='Regto',rarity='Legendary',income=75,series='Gachiakuta',image=''},
 {id='g_forest',name='A Floresta do Lixo',rarity='Mythic',income=250,series='Gachiakuta',image=''},
 {id='kairos',name='Kairos, O Coletor do Abismo',rarity='Legendary',income=75,series='Anime Card Legends',image=''},
 {id='aiko',name='Aiko, Aprendiz da Aurora',rarity='Common',income=1},
 {id='ren',name='Ren, Espadachim Errante',rarity='Common',income=1},
 {id='mika',name='Mika, Guardiã da Floresta',rarity='Common',income=1},
 {id='taro',name='Taro, Punho de Pedra',rarity='Common',income=2},
 {id='yuna',name='Yuna, Voz do Oceano',rarity='Rare',income=5},
 {id='kael',name='Kael, Caçador Lunar',rarity='Rare',income=6},
 {id='sora',name='Sora, Arqueira Celeste',rarity='Rare',income=7},
 {id='noir',name='Noir, Tecelão das Sombras',rarity='Epic',income=18},
 {id='hikari',name='Hikari, Lâmina Solar',rarity='Epic',income=22},
 {id='ryujin',name='Ryujin, Dragão Ancestral',rarity='Legendary',income=75},
 {id='elyra',name='Elyra, Imperatriz Astral',rarity='Mythic',income=250},
 {id='zenith',name='Zenith, O Primeiro Eclipse',rarity='Secret',income=1200},
}
Catalog.Prices = {Common=25,Rare=150,Epic=800,Legendary=5000,Mythic=30000,Secret=200000}
for _,card in ipairs(Catalog.Cards) do card.price=Catalog.Prices[card.rarity] or 25 end
Catalog.Weights = {Common=600, Rare=250, Epic=100, Legendary=40, Mythic=9, Secret=1}
Catalog.Colors = {Common=Color3.fromRGB(170,175,185),Rare=Color3.fromRGB(65,145,255),Epic=Color3.fromRGB(175,90,255),Legendary=Color3.fromRGB(255,195,45),Mythic=Color3.fromRGB(255,80,105),Secret=Color3.fromRGB(65,240,220)}
local AssetIds = require(script.Parent:WaitForChild('AssetIds'))
for _,card in ipairs(Catalog.Cards) do
 local id = AssetIds[card.id]
 if id then card.image = 'rbxassetid://' .. tostring(id) end
end
local byId = {}
for _,card in ipairs(Catalog.Cards) do byId[card.id]=card end
function Catalog.Get(id) return byId[id] end
function Catalog.Score(collection)
 local value=0
 for id,qty in pairs(collection) do local card=byId[id];if card then value+=card.income*math.max(0,math.floor(qty)) end end
 return value
end
return Catalog
