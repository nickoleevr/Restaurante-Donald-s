## Obby "Donald's" - Roblox Studio

Este pacote contem os scripts e o guia de montagem para um Obby Parkour linear com 25 a 30 fases, tema de restaurante fast-food ficticio "Donald's", estilo cartunesco e cores vermelho/amarelo/branco.

### Estrutura sugerida no Roblox Studio

Coloque os arquivos seguindo a hierarquia abaixo (os nomes precisam bater):

- `ReplicatedStorage`
  - `Config` (ModuleScript)
  - `Remotes` (Folder, criado automaticamente)
- `ServerScriptService`
  - `ObbyStageService` (Script)
  - `ReviveService` (Script)
  - `PlatformEffects` (Script)
- `StarterPlayer`
  - `StarterPlayerScripts`
    - `RevivePrompt` (LocalScript)
- `Workspace`
  - `Checkpoints` (Folder)
  - `KillParts` (Folder)
  - `MovingPlatforms` (Folder, opcional)
  - `DisappearingPlatforms` (Folder, opcional)
  - `Conveyors` (Folder, opcional)
  - `SlipperyParts` (Folder, opcional)

### Passo a passo rapido

1. Crie um novo lugar no Roblox Studio.
2. Copie os scripts deste repositorio para os servicos acima.
3. Em `ReplicatedStorage/Config`, configure `REVIVE_PRODUCT_ID` com o id do Developer Product (25 Robux).
4. Crie o mapa do Obby com 25-30 fases seguindo o guia em `MAP_GUIDE.md`.
5. Crie checkpoints a cada 1 ou 2 fases dentro de `Workspace/Checkpoints` com atributo `Stage` (numero).
6. Coloque partes perigosas em `Workspace/KillParts` ou tag `KillPart`.
7. Publique o jogo e habilite **Game Settings > Security > Enable Studio Access to API Services** para DataStore.

### Checkpoints e progresso

- Cada checkpoint e uma `BasePart` com atributo `Stage` (numero).
- O progresso e salvo automaticamente via DataStore.
- Ao renascer, o jogador aparece no ultimo checkpoint salvo.

### Obstaculos suportados (tags ou pastas)

Voce pode usar tags do `CollectionService` ou pastas:

- `KillPart`: mata ao tocar.
- `MovingPlatform`: plataformas moveis (use atributos `MoveOffset`, `MoveTime`, `WaitTime`).
- `DisappearPlatform`: plataformas que desaparecem (atributos `DisappearDelay`, `RespawnDelay`).
- `Conveyor`: esteiras rolantes (atributos `ConveyorSpeed`, `ConveyorDirection`).
- `Slippery`: piso escorregadio.

### Monetizacao: revive por 25 Robux

- O script `ReviveService` usa `MarketplaceService`.
- Ao morrer, o jogador ve o prompt de revive.
- Se comprar, o respawn acontece imediatamente no ultimo checkpoint.

### Publicacao

1. Configure o produto de Developer Product no painel do jogo.
2. Atualize o `REVIVE_PRODUCT_ID` no `Config`.
3. Clique em **File > Publish to Roblox**.
