# Publicacao automatica de imagens originais

1. No GitHub, configure **Actions secret** `ROBLOX_API_KEY` (nunca cole a chave no codigo).
2. Configure **Actions variable** `ROBLOX_CREATOR_ID` com seu ID numerico de usuario Roblox (nao o Universe ID).
3. Adicione somente PNGs **originais e autorizados** a `assets/original/`.
4. Em Actions > Publicar artes originais no Roblox > Run workflow, execute manualmente.
5. A Action tenta publicar as imagens e registrar os IDs em `assets/asset_ids.json` via commit. Se o Roblox rejeitar, verifique o log.

**Importante:** as artes de Gachiakuta nao fazem parte desse fluxo. Personagens, nomes e imagens da franquia precisam de licenciamento antes de publicacao/distribuicao. A Action nao converte arquivos locais automaticamente em imagens no jogo: depois de gerar IDs, eles precisam ser associados aos cards no catalogo. Sem arquivos originais, a Action termina sem publicar nada.

A integracao com Open Cloud ainda precisa ser validada com um primeiro PNG original. O workflow nao foi executado pelo assistente.
