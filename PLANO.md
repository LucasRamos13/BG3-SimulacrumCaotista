# BG3 — SimulacrumCaotista (raça Simulacrum + subclasse Caotista)

Mod único `SimulacrumCaotista` (UUID 085f82ea-47e4-4496-b05e-876c83c013bc), formado pela junção dos projetos
`BG3-RacaRobo` (Simulacrum) e `BG3-Caotista`. Pasta do mod: `Mods/SimulacrumCaotista`, `Public/SimulacrumCaotista`.

- Gerar: `build/empacotar.sh` → `build/out/SimulacrumCaotista.pak`; `--instalar` copia para a pasta Mods do Proton.
- Substitui os pacotes antigos `Simulacrum.pak` e `Caotista.pak`: não usar os três juntos.
- A raça funciona sozinha; a subclasse requer Artificer, Wild Magic D100 e Script Extender (o Lua só avisa no log
  se o Artificer faltar).
- Arquivos que existiam nos dois mods foram juntados: `Progressions/Progressions.lsx` (raça + subclasse) e
  `Stats/Generated/Data/{Passive,Status_BOOST,Spell_Projectile}.txt` (seção do Caotista no fim).
- `ModTable` do Script Extender: `SimulacrumCaotista`. UUIDs de raça/subclasse/progressões e handles de texto
  mantidos (lista em `build/uuids.txt`).

---

## Parte 1 — BG3 — Simulacrum (raça de constructos estilo warforged)

Antes era o mod separado `Simulacrum` (UUID 0125994d-b4db-4b85-8d86-4f89514b723a, aposentado). Visual fixo: Animated Armor
(equipamento não aparece).

### Estado

- [x] Fase 1 escrita e empacotada: raça, tag, visual (Animated Armor no esqueleto HUM_M), template herdando de Humans_Male_Player,
  1 preset (masculino), 1 "cabeça" (elmo), progressão nível 1 com 4 passivas (Integrated Protection, Constructed Resilience,
  Sentry's Rest, Specialised Design + escolha de 1 perícia)
- [x] Habilidades de defesa/armas de fogo escritas e empacotadas:
  - Nv1 Ballistic Training (proficiência bestas/armas de fogo do Artificer + RollBonus à distância +1)
  - Nv1 Forearm Cannon (passiva que libera `Interrupt_Simulacrum_ForearmCannon`: reação quando um inimigo sai do alcance
    corpo a corpo, dispara `Projectile_Simulacrum_ForearmCannon`, base Eldritch Blast, 2d6/3d6/4d6 Força nos nv 1/5/11,
    ataque com arma à distância, sem limite por descanso)
  - Nv3 Deflecting Plates (passiva: reduz dano cortante/perfurante/contundente pelo bônus de proficiência, 2 a 6,
    escada por nível com `CharacterLevelGreaterThan`, sem limite por descanso)
  - Nv5 Bastion Mode (passiva alternável -> status SIMULACRUM_BASTION: CA+2, vantagem à distância e Atletismo, imune a Prone, sem movimento)
- [ ] Testar tudo no jogo (criador de personagem, nv1, nv3, nv5); em especial o interrupt do canhão disparando e a
  redução das placas aparecendo no registro de combate
- [ ] (Opcional) Protocolo Titã: transformação em Steel Watcher

### Estrutura

```
Mods/SimulacrumCaotista/meta.lsx                                identidade do mod (compartilhado com o Caotista)
Public/SimulacrumCaotista/Races/Races.lsx                       entrada da raça
Public/SimulacrumCaotista/Tags/<uuid>.lsx                       tag da raça (diálogos, ficha) -> .lsf
Public/SimulacrumCaotista/Progressions/Progressions.lsx         progressões nv1/3/5 da raça (+ as do Caotista)
Public/SimulacrumCaotista/Stats/Generated/Data/*.txt            passivas, interrupt, status e projétil (seção do Caotista no fim)
Public/SimulacrumCaotista/RootTemplates/Simulacrum.lsx          1 template de jogador (masculino) -> _merged.lsf
Public/SimulacrumCaotista/Content/[PAK]_CharacterVisuals/Simulacrum.lsx  CharacterVisualBank (corpo/elmo) -> _merged.lsf
Public/SimulacrumCaotista/CharacterCreation/                    visual de aparência do criador de personagem
Public/SimulacrumCaotista/CharacterCreationPresets/             1 preset do criador de personagem (masculino)
Public/Game/GUI/Assets/CC/icons_races/Simulacrum.DDS            ícone da raça (196x196, DXT5)
Localization/English/Simulacrum.xml                             textos -> .loca
```

IDs já gerados: `build/uuids.txt`.

### Achados nos arquivos do jogo (Patch 8 HF11)

Robôs/constructos humanoides existentes e quantas animações o esqueleto tem:

| Inimigo | Template | Esqueleto | Animações | Jogável? |
|---|---|---|---|---|
| **Animated Armor** | `AnimatedArmor` (2facfc7e-5fe9-4a8d-9fec-dcb5ce6c5ebf) | `SKEL_HUM_M_Base` -> skeleton **044ab023-7076-77e6-73c2-d0f26fca0776 = mesmo do HUM_M_Base** | ~7200 (humano) + 566 próprias | **Sim — escolhido** |
| Steel Watcher (bípede A/B/C) | `SteelWatcher_Biped_*` | WATCHER_Bipedal (próprio) | ~370 | Não como corpo (sem magias/arcos/diálogo); possível como *transformação* (Wild Shape) |
| Automaton | `Automaton_A` | AUTOMN_M (próprio) | ~129 | Não |
| Golem de adamantina | — | GOLEM_Adamantine | ~54 | Não |

- Visual do Animated Armor: `032132d4-4bbb-bfa4-9205-e99a59661a9b` (BaseVisual 6ca6e292-c451-71eb-530f-7ac2a87c22da,
  slots Headwear/Body×3/Gloves/Footwear). Só existe corpo masculino regular.
- Templates herdam de `BASE_Bipedal_Construct` (79d7d583-dead-45c0-9862-770fe5fb7d60).
- Arquivos vanilla convertidos para consulta: `referencia/vanilla/` (fora do git).

### Ferramentas instaladas

- `divine` (em `~/.local/bin`): LSLib 1.20.4 via Wine + .NET 8.0.34 portátil (prefixo em `~/.cache/bg3-tools/wineprefix`).
  Caminhos via `winepath -w`. Ex.: `divine -g bg3 -a create-package -s "$(winepath -w build/staging/SimulacrumCaotista)" -d "$(winepath -w build/out/SimulacrumCaotista.pak)"`

### Fases

1. **Raça "de papel".** Raça nova que reaproveita corpo e cabeças de uma raça do jogo
   (ex.: humano/anão), com tag, nome, descrição e habilidades raciais (passivas). Sem arte nova.
   Objetivo: aparecer no criador de personagem e funcionar em jogo.
2. **Aparência de constructo sem modelagem.** Cores de pele metálicas e materiais
   (MaterialPresets/skin colors), olhos brilhantes, sem cabelo. Ainda usa as malhas do jogo.
3. **Sub-raças** (ex.: no estilo envoy/juggernaut/skirmisher) e progressão por nível.
4. **(Opcional, difícil) Modelos 3D próprios.** Blender + exportação GR2 (LSLib/granny2, só no
   Windows/Wine), materiais, encaixe de equipamentos por tipo de corpo. Muito mais trabalho.

### Ferramentas no Linux

| Ferramenta | Função | Situação no Linux |
|---|---|---|
| LSLib / ExportTool (Divine) | extrair .pak, LSX<->LSF, XML->.loca, criar .pak | depende de `LSLibNative.dll` (Windows): via Wine/Bottles + .NET 8 |
| BG3 Modder's Multitool | indexar arquivos do jogo, gerar handles/UUIDs, empacotar | via Wine/Bottles |
| MacLarian / bg3rustpaklib (Rust) | listar/extrair/criar .pak | nativo, suporte a Linux não confirmado (não instalado) |
| Larian BG3 Toolkit | editor oficial | relatos de que não funciona no Proton |
| VS Code + "BG3 Text Support" | editar LSX / stats | nativo |
| `uuidgen` | gerar UUIDs | nativo |

### Pendências técnicas

- [x] Extrair `Shared.pak`/`Gustav.pak` (só arquivos de raça/tags/presets/visuais) para `referencia/vanilla/`
- [x] Copiar valores atuais das dependências Shared/Gustav para o `meta.lsx`
- [x] Confirmar os UUIDs de raça/templates/EquipmentRace a partir dos arquivos do jogo (as fontes divergem)
- [x] Sem dependência de Community Library/ImpUI (o ícone da raça vai direto em `Public/Game/GUI/Assets/CC/icons_races/`)

### Referências

- Community Library — Building a Race Mod: https://github.com/BG3-Community-Library-Team/BG3-Community-Library/wiki/Building-a-Race-Mod
- bg3.wiki — Modding:Race, Meta.lsx, Dependencies, Race UUID, Packaging mods: https://bg3.wiki/wiki/Modding:Race
- Template de raça (Nexus 4515): https://www.nexusmods.com/baldursgate3/mods/4515
- Mod de referência Warforged (Nexus 5665): https://nexusmods.com/baldursgate3/mods/5665

### Ajustes após o 1º teste visual
- Ícone da raça: `Public/Game/GUI/Assets/CC/icons_races/Simulacrum.DDS` (o jogo busca `<Name da raça>.DDS`; vanilla é BC7 196×196, silhueta branca; o nosso é DXT5 gerado de `arte/icone_raca.svg`).
- Roupas da classe apareciam por cima: o template herdava `EquipmentRace` de humano. Agora usa uma `EquipmentRace` própria (a17d5a75-…), sem visuais em nenhum item → só a armadura animada aparece. A testar.

### Histórico: fim dos limites por descanso
- Forearm Cannon e Deflecting Plates eram usos de 1×/descanso curto (magia e reação, respectivamente). Viraram passivas
  sem limite, como descrito em [Estado](#estado).

---

## Parte 2 — Caotista: subclasse de Artífice (magia selvagem + armas de fogo)

Requer: Artificer (mod), Wild Magic D100 (mod), Script Extender. 5e Spells é opcional (Rajada do Caos e Saraivada Conjurada).
Empacotar e instalar: `build/empacotar.sh --instalar` (gera textos e tabelas antes).

### Recursos
| Nv | Recurso | Implementação |
|---|---|---|
| 3 | Núcleo Instável: todo acerto com arma de fogo rola d20; no 1, surto da tabela completa | passiva marca o alvo com `CAOTISTA_GATILHO`; `Servidor.lua` rola e aplica `CAOTISTA_SURTO_SELVAGEM` (TriggerRandomCast WildMagic) |
| 3 | Tiro Desestabilizador: crítico → teste de CON ou surto negativo no alvo | passiva, `CAOTISTA_SURTO_NEG` (grupo `Caotista_Negativo`, lançado pelo alvo nele mesmo) |
| 5 | Ataque Extra + Ricochete (crítico ou surto do núcleo) | `SpawnExtraProjectiles` (mecanismo do Relâmpago em Cadeia), raio 6 m |
| 9 | Caos Controlado: 2 surtos viram magias grátis temporárias; lançar uma remove a outra | `Servidor.lua` (AddSpell/RemoveSpell, `PersistentVars`) |
| 15 | Núcleo Criticamente Estável: alterna Estável (desligado: núcleo só surta positivo) / Instável (ligado: todo acerto surta, 50% negativo no alvo / 50% positivo em você; o d20 do núcleo continua podendo sair pela culatra) | passiva alternável + `CAOTISTA_INSTAVEL` |

Magias sempre preparadas: 3 Escudo, Rajada do Caos · 5 Imagem Espelhada, Raio Ardente · 9 Velocidade, Piscar · 13 Escudo de Fogo, Confusão · 17 Cone de Frio, Saraivada Conjurada.

A subclasse entra no Artífice via Lua (`Compartilhado.lua`, evento StatsLoaded), sem sobrescrever o mod do Artífice.
Tabelas de surto em `build/tabelas.py` (positivo/negativo escolhidos à mão; completa = grupo WildMagic do jogo + D100).

### Testes
- [x] Lógica do Lua testada fora do jogo com funções simuladas (taxa 1/20, ricochete junto do surto, escolha com 2 feitiços distintos e remoção, estável só positivos, instável ~50/50).
- [ ] No jogo: subclasse aparece no nv3 do Artífice; ícone; log `[Caotista] Subclasse adicionada`.
- [ ] Surtos disparando com arma de fogo (log do SE mostra `Tabela ...` e `Caos Controlado: ...`).
- [ ] `SpawnExtraProjectiles` funcionando fora de feitiço (passiva e status) — maior incerteza.
- [ ] `TriggerRandomCast` lançado pelo inimigo (surto negativo) — incerteza média.

### Riscos conhecidos
- Se o atirador vier vazio no evento StatusApplied, nada surta (verificar no log).
- O mod Wild Magic D100 é de 2023; o formato das tabelas não mudou, mas efeitos individuais podem ter quebrado com patches.
