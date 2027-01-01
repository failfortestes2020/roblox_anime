# Anime Card Legends — Protótipo 0.1

Jogo Roblox em Luau com 12 cartas originais, seis raridades, pacotes, inventário, moedas e ranking global.

## Testar no Roblox Studio sem Rojo

1. Crie um projeto Baseplate.
2. Em ReplicatedStorage, crie ModuleScript `CardCatalog` e cole `src/ReplicatedStorage/CardCatalog.lua`.
3. Em ServerScriptService, crie Script `GameServer` e cole `src/ServerScriptService/GameServer.server.lua`.
4. Em StarterPlayer > StarterPlayerScripts, crie LocalScript `GameClient` e cole `src/StarterPlayer/StarterPlayerScripts/GameClient.client.lua`.
5. Pressione F5.

## Com Rojo

Instale Rojo CLI e plugin para Roblox Studio, execute `rojo serve` na raiz, conecte o plugin no Studio e pressione F5.

## Persistência

Para testar DataStore, publique a experiência como privada e habilite o acesso do Studio a API Services nas configurações de segurança. Sem acesso a DataStore, o progresso não persiste. Ranking global pode demorar a atualizar.

## Atenção

Protótipo experimental: não possui ilustrações nem trocas; usa SetAsync, não possui controle de sessão, e falhas de leitura do DataStore podem causar perda de progresso se o jogo for publicado em produção. Não lançar publicamente sem corrigir a persistência.
