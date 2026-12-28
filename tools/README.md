# Ferramentas do jogo

Tudo o que é visual é massinha gerada por código, e todo som é sintetizado. Dá para ajustar uma forma, cor ou som e gerar de novo.

| O que | Comando (a partir da raiz) |
| --- | --- |
| Modelos 3D (`game/models/*.glb`) | `python3 tools/clay/models.py [nome ...]` |
| Relevo da massa (digitais, dedadas) | `python3 tools/clay/textures.py` |
| Fotos em 3D para cartões, ícones e pistas | `cd game && godot --path . -s ../tools/clay/shoot_cards.gd [--only=icon,clue_1]` |
| Botões, textos, diálogos, cartões e ícones | `python3 tools/clay/gui.py [buttons labels others cards icons collection casebook lens guess notices wall]` |
| Logo (`textures/gui/others/GameLogo.png`) | passos descritos no começo de `tools/clay/logo.py` |
| Sons e músicas | `python3 tools/clay/sounds.py [nomes]` (precisa do ffmpeg) |
| Fotos das telas, para conferir | `cd game && godot --path . -s ../tools/clay/shoot_screens.gd [--stage=2] [--only=splash,level_2]` |
| Teste das fases | `cd game && godot_headless --path . -s ../tools/tests/solve_levels.gd [--stage=1]` |
| Teste das telas de um mundo, da abertura ao final | `cd game && godot_headless --path . -s ../tools/tests/walk_screens.gd [--stage=2]` |
| Teste da lupa, no armário e na foto da pista | `cd game && godot_headless --path . -s ../tools/tests/magnifier.gd` |

Dependências do Python: `numpy scipy pillow scikit-image fast-simplification`. Godot 3.5.3.
A fonte Titan One (`tools/clay/fonts`) usa a licença OFL.

## O que está pronto

`LevelService.READY` diz quantas fases de cada mundo dá para jogar. O resto aparece trancado, com a placa "Em breve".
Os quatro mundos estão prontos. Os modelos do jogo base que nenhum mundo usa ficam fora do APK pelo `exclude_filter`
de `game/export_presets.cfg`. Ao usar um deles, tire-o dessa lista.

## Gerar o APK

1. `cd game && godot_headless --path . --export "Android (APK)" /tmp/detetive.apk` gera o arquivo sem assinatura.
2. `zipalign -f -p 4 /tmp/detetive.apk /tmp/alinhado.apk`
3. `apksigner sign --ks <chave> --ks-key-alias detetivejulia --min-sdk-version 19 --out DetetiveJulia.apk /tmp/alinhado.apk`

A chave e a senha nunca entram no repositório. Aumente `version/code` a cada versão.

## Como a fase 3D funciona

As fases 2D em `scenes/levels` são a fonte da verdade: `LevelScreen.gd` aplica as regras sobre elas, invisíveis, e
`scripts/clay/Level3D.gd` monta e sincroniza a maquete 3D. Para mudar uma fase, edite a cena 2D normalmente.

- `ClayKit.gd` guarda o visual e os climas de cada mundo (`STAGES`, `NIGHT`, `SEASIDE`, `SHOWTIME`).
- `Scenery.gd` sorteia onde cada enfeite fica (`PLACE_SETS`). O sorteio é fixo por fase e recusa lugares que esconderiam o tabuleiro.
  Enfeite não pode parecer obstáculo: os blocos de montar são obstáculos, então não aparecem como enfeite.
- `Ambience.gd` cuida do que está no ar, como o pó de sono.
- `tools/clay/room.py` modela o quarto e os objetos da história, `props.py` as peças de fase e `julia.py` a Júlia.
  As medidas da Júlia vêm da folha de modelo do desenho. O contorno escuro é o `clay_outline.shader` (`ClayKit.inked_material`).

## História, pistas e armário

- `Casebook.gd` lista, por mundo, as cenas (`SCENES`, na ordem: abertura, antes das fases 7, 13 e 19, e final) e as pistas (`CLUES`: fase e casa de cada uma).
- `StoryScreen.gd` toca as cenas, sem texto. Um toque pula. Cada cena é um script de `game/scripts/story`, que usa `StoryScene.gd`; as do Mundo 2 usam `BeachScene.gd` as do 3, `CircusScene.gd`, e as do 4, `MuseumScene.gd`.
- `GuessScreen.gd` é o palpite antes do flagrante. Não há resposta errada.
- O Mundo 1 tem quatro lugares, um a cada seis fases: quarto da Júlia, casa da Didi, casa da Gaia e ruas. Cores e obstáculos ficam em `ClayKit.PLACES`, os enfeites em `Scenery.PLACE_SETS` e os palcos das cenas em `Room.PLACES`. Obstáculo de um lugar nunca é enfeite nele.
- O Mundo 2 (O Mistério da Bota) segue o mesmo modelo: deque, pedras, calçadão e praia. Os palcos ficam em `Beach.BEACH_PLACES`, o chão de água, lajotas e areia molhada em `clay_terrain.shader`, e os modelos em `tools/clay/beach.py`.
- O Mundo 3 (O Nariz que Sumiu) também: picadeiro, bastidores, pátio de neve e lago congelado. Palcos em `Circus.CIRCUS_PLACES`, gelo riscado no `clay_terrain.shader` (`ice`), modelos em `tools/clay/circus.py`. Os túneis são as cartolas da mágica. O boneco de neve (`Snowman3D.gd`) só aparece no final: como enfeite, entregaria a solução.
- O Mundo 4 (As Estátuas que Andam) fecha o jogo: salão das estátuas, Egito, dinossauros e espaço. Palcos em `Museum.gd`, piso xadrez e céu estrelado no `clay_terrain.shader` (`checker`, `galaxy`), modelos em `tools/clay/museum.py`. Os ventos são ventiladores. A única estátua nas fases é o bloco de empurrar: como enfeite, estátua ou pedestal confundiria.
- `Robot3D.gd` é o robô de limpeza, com as mesmas poses de `Dog3D.gd`; no espaço ele espera na chegada com o espanador e foge.
- `Rabbit3D.gd` é o coelho, com as mesmas poses de `Dog3D.gd`; no lago ele espera na chegada com a cenoura e foge.
- `Dog3D.gd` é o cachorro. Na praia (fases 19 a 24) ele faz o papel do bandido: espera na chegada com a bota e foge.
- Um mundo abre com as medalhas de ouro pedidas em `DataService` ou com o caso anterior resolvido.
- Os outros personagens (`Julia3D.CAST`) usam o corpo da Júlia. Cabeças e roupas: `tools/clay/friends.py`. Móveis, casas e objetos: `tools/clay/places.py`.
- Para fotografar um instante de uma cena: `shoot_screens.gd --only=scene_2@7.5`.
- `CasebookScreen.gd` é o caderno: uma página para cada caso, com as pistas e as cenas para rever.
- `ClueViewer.gd` mostra a foto grande de uma pista, no caderno e na vitória da fase dela. A lupa passeia pela foto e para em `detail` (`Casebook.CLUES`), com o vidro desenhado por `lens.shader`.
- A lupa que a Júlia leva (`hand_magnifier`) tem um lugar só dela no armário, `glass`: com ela em uma mão, a lanterna vai na outra. Nas fases e nos menus, `Julia3D.glass_view` mantém o vidro de frente para a câmera; as cenas usam as próprias poses.
- `Room.gd` monta o quarto em 3D usado na tela inicial, no armário, nos cartões e nas cenas.
- `Wardrobe.gd` lista as roupas e os objetos (`ITEMS`), ganhos por medalha de ouro ou achados numa fase.

## Limite de passos e coisas escondidas

- `LevelService.step_limit()`: o dobro do ouro, ou prata + 3 onde o dobro ficaria curto. O último passo ainda pode vencer.
- A pista some da fase ao ser tocada, mas só entra no save quando a fase é vencida.
- Ao mudar uma fase ou a casa de uma pista, rode `solve_levels.gd`: ele confere que ela fica fora do caminho do ouro e que
  dá para pegá-la e vencer com pelo menos 2 passos de sobra.

## Botões e sons

O jogo não depende do botão voltar do celular: toda tela tem o seu botão. `ScreenFrame.corner()` encosta um botão no canto de
cima em qualquer proporção. `Sound.gd` toca tudo e dá som sozinho a todo `TouchScreenButton`; `LevelSound.gd` escolhe os sons da fase.
