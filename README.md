# SimulacrumCaotista: mod de Baldur's Gate 3

Um mod com duas partes independentes:

- **Simulacrum**: raça jogável de constructo, com o visual da Armadura Animada do jogo, voltada para combate à distância.
- **Caotista**: subclasse do Artífice que junta armas de fogo e magia selvagem.

> **Estado:** em desenvolvimento. O mod empacota sem erros, mas ainda **não foi testado no jogo**. Os textos do jogo
> estão em inglês.

## Requisitos

| Parte | Precisa de |
|---|---|
| Simulacrum (raça) | nada além do jogo (Patch 8) |
| Caotista (subclasse) | [Script Extender](https://github.com/Norbyte/bg3se), mod **Artificer**, mod **Wild Magic D100**; **5e Spells** é opcional (Chaos Bolt e Conjure Barrage) |

A raça funciona sem os mods da subclasse. Sem o Artificer, o Script Extender só registra um aviso no log.

## Instalação

1. Baixe ou gere o `SimulacrumCaotista.pak` (veja [Como gerar](#como-gerar)).
2. Coloque-o na pasta `Mods` do jogo:
   - Windows: `%LOCALAPPDATA%\Larian Studios\Baldur's Gate 3\Mods`
   - Linux (Proton): `~/.local/share/Steam/steamapps/compatdata/1086940/pfx/drive_c/users/steamuser/AppData/Local/Larian Studios/Baldur's Gate 3/Mods`
3. Ative o mod no gerenciador de mods, **depois** do Artificer e do Wild Magic D100.

## Simulacrum (raça)

Armaduras encantadas que ganharam vontade própria. O visual é fixo (a armadura do jogo): o equipamento vestido não aparece.

| Nível | Habilidade | Efeito |
|---|---|---|
| 1 | Integrated Protection | +1 na Classe de Armadura |
| 1 | Constructed Resilience | vantagem contra envenenamento, resistência a dano de veneno, imune a doenças e a sono mágico |
| 1 | Sentry's Rest | não dorme e não fica Exausto |
| 1 | Specialised Design | proficiência em uma perícia à escolha |
| 1 | Ballistic Training | proficiência com bestas e armas de fogo, +1 nas jogadas de ataque à distância |
| 1 | Forearm Cannon | reação quando um inimigo sai do alcance corpo a corpo: 2d6 de dano de Força (3d6 no nv5, 4d6 no nv11) |
| 3 | Deflecting Plates | reduz dano cortante, perfurante e contundente pelo bônus de proficiência |
| 5 | Bastion Mode | modo alternável: +2 CA, vantagem em ataques à distância e Atletismo, não pode ser derrubado, não se move |

## Caotista (subclasse do Artífice)

Um Artífice que montou suas armas de fogo em volta de um fragmento de magia selvagem.

| Nível | Recurso | Efeito |
|---|---|---|
| 3 | Unstable Core | todo acerto com arma de fogo rola um d20; no 1, sai um Surto de Magia Selvagem da tabela completa |
| 3 | Destabilizing Shot | acerto crítico com arma de fogo: o alvo faz teste de Constituição ou sofre um surto prejudicial |
| 5 | Extra Attack + Ricochet | em crítico ou surto do núcleo, a bala ricocheteia em outro inimigo a até 6 m |
| 9 | Controlled Chaos | quando o núcleo surta, dois surtos viram magias grátis na barra; ao lançar uma, a outra some |
| 15 | Critically Stable Core | alterna entre Estável (só surtos benéficos) e Instável (todo acerto surta: prejudicial no alvo ou benéfico em você) |

**Magias sempre preparadas:** nv3 Shield, Chaos Bolt · nv5 Mirror Image, Scorching Ray · nv9 Haste, Blink ·
nv13 Fire Shield, Confusion · nv17 Cone of Cold, Conjure Barrage.

A subclasse é adicionada ao Artífice por Lua (Script Extender), sem sobrescrever os arquivos do mod do Artífice.

## Como gerar

Requer `python3` e o `divine` ([LSLib](https://github.com/Norbyte/lslib); no Linux, via Wine).

```sh
build/empacotar.sh             # gera build/out/SimulacrumCaotista.pak
build/empacotar.sh --instalar  # gera e copia para a pasta Mods do Proton
```

O script gera os textos e as tabelas de surto do Caotista (`build/textos.py`, `build/tabelas.py`), converte os arquivos
da raça para `.lsf` e os textos para `.loca`, e monta o pacote.

## Estrutura

```
Mods/SimulacrumCaotista/meta.lsx            identidade do mod (UUID, versão, dependências)
Mods/SimulacrumCaotista/ScriptExtender/     Lua do Caotista (injeção da subclasse, lógica dos surtos)
Public/SimulacrumCaotista/                  raça, tag, visuais, presets, classe, progressões, listas, stats
Public/Game/GUI/Assets/                     ícones da raça e da subclasse
Localization/English/                       textos (XML → .loca no build)
build/                                      scripts de build e geradores
arte/                                       fontes dos ícones (SVG/PNG)
```

Notas de desenvolvimento e pendências: [PLANO.md](PLANO.md).

## Licença

Código e arquivos deste repositório: [MIT](LICENSE). Baldur's Gate 3 e seus recursos pertencem à Larian Studios.
Os mods exigidos pela subclasse (Artificer, Wild Magic D100, 5e Spells, Script Extender) são dos seus autores e
não fazem parte deste repositório.
