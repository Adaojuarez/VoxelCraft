# VoxelCraft

Jogo voxel estilo Minecraft, feito do zero em **Godot 4.3+** com GDScript.
Fase 0 do roadmap: mundo procedural com chunks, greedy meshing, streaming ao
redor do jogador e controlador em primeira pessoa.

## Como rodar

1. Instale o [Godot 4.3+](https://godotengine.org/download)
2. Abra o Godot e use **Import** na pasta deste projeto (o `project.godot`)
3. Aperte **F5** para rodar

## Controles

| Tecla | Ação |
|---|---|
| `W A S D` / setas | Mover |
| Mouse | Olhar (clique para capturar o cursor) |
| `Espaço` | Pular |
| `Esc` | Soltar o cursor |

## Estrutura

```
project.godot          -> configuração, input map
scenes/main.tscn       -> cena principal
scripts/main.gd        -> monta céu, luz, mundo e player
scripts/world.gd       -> streaming de chunks + geração de terreno (FastNoiseLite)
scripts/chunk.gd       -> dados de voxels 16x16x64 + greedy meshing + colisão
scripts/player.gd      -> controlador FPS (CharacterBody3D)
```

## Roadmap

- [x] **Fase 0** — chunks + greedy meshing + player FPS (offline)
- [ ] **Fase 1** — quebrar/colocar blocos, inventário, save/load
- [ ] **Fase 2** — servidor autoritativo + singleplayer via loopback + LAN
- [ ] **Fase 3** — loader de mods em Lua (sandbox) + API de registro
- [ ] **Fase 4** — identidade própria: texturas, biomas, mecânicas exclusivas
- [ ] **Fase 5** — workshop de mods + marketing

## Detalhes técnicos da Fase 0

- Chunks de **16×16×64** gerados por heightmap com `FastNoiseLite`
- **Greedy meshing** por eixo: faces coplanares do mesmo bloco viram um quad só
- Faces na fronteira entre chunks consultam o vizinho via `world.get_block_global`,
  e a "propriedade" da face evita faces duplicadas/z-fighting na emenda
- Ao gerar um chunk novo, os 4 vizinhos já carregados são re-meshados
- Máximo de 2 chunks gerados por frame para evitar travadas
- Colisão via `create_trimesh_shape` sobre a malha gerada
- Nuvem de blocos: 1 = grama, 2 = terra, 3 = pedra (cores por vértice;
  texturas próprias entram na Fase 4)
