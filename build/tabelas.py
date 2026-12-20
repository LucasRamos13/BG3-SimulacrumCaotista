#!/usr/bin/env python3
"""Tabelas de surto do Caotista. Gera Public/SimulacrumCaotista/RandomCasts/Outcomes.lsx e o módulo Lua
com as mesmas listas (o Caos Controlado sorteia a partir delas).
Feitiços Shout_WildMagic_* sem 'D100' vêm do jogo base; os demais do mod Wild Magic D100."""
import uuid, pathlib
NS = uuid.UUID("0c317d25-612b-4165-84f8-5baa4a0bf2c1")

# Bons para quem lança (lançados pelo próprio Caotista).
POSITIVO = [
    # jogo base
    "Shout_WildMagic_Heal", "Shout_WildMagic_Shield", "Shout_WildMagic_Fly",
    "Shout_WildMagic_ActionSurge", "Shout_WildMagic_Teleport",
    # Wild Magic D100
    "Shout_WildMagic_ArmorUp", "Shout_WildMagic_DependableHealing", "Shout_WildMagic_Heal2d10",
    "Shout_WildMagic_InvisibilitySelf", "Shout_WildMagic_MirrorImage", "Shout_WildMagic_PhysicalResistance",
    "Shout_WildMagic_StaticShock", "Shout_WildMagic_PushBack", "Shout_WildMagic_Hearty",
    "Shout_WildMagic_MassBlink", "Shout_WildMagic_StatIncrease_Base", "Shout_WildMagic_SummonFriendlySpectator",
    "Shout_WildMagic_JamSession", "Shout_WildMagic_MassCharmPerson", "Shout_WildMagic_MassHelp",
    "Shout_WildMagic_HeroesFeast", "Shout_WildMagic_MindSanctuary",
]
# Ruins para quem lança (lançados PELO INIMIGO atingido, centrados nele).
NEGATIVO = [
    # jogo base
    "Shout_WildMagic_Entangle", "Shout_WildMagic_SpikeGrowth",
    # Wild Magic D100
    "Shout_WildMagic_Banished", "Shout_WildMagic_ConfuseSelf", "Shout_WildMagic_FrightenedSelf",
    "Shout_WildMagic_Incapacitated", "Shout_WildMagic_PetrifySelf", "Shout_WildMagic_PolymorphCheese",
    "Shout_WildMagic_PolymorphSelfSheep", "Shout_WildMagic_StatDecrease_Base", "Shout_WildMagicD100_FireballSelf",
    "Shout_WildMagic_Grease", "Shout_WildMagic_Charmed",
]
# Tabela completa do grupo WildMagic (jogo base + D100), para o Caos Controlado no estado normal/instável.
# Lida de RandomCasts/Outcomes.lsx de Shared.pak e do WildMagicD100.pak.
COMPLETA_ARQ = pathlib.Path(__file__).with_name("tabela_wildmagic.txt")

def outcomes(grupo, feiticos):
    for s in feiticos:
        u = uuid.uuid5(NS, f"{grupo}:{s}")
        yield f'''                <node id="Outcome">
                    <attribute id="GroupName" type="FixedString" value="{grupo}"/>
                    <attribute id="Spell" type="FixedString" value="{s}"/>
                    <attribute id="UUID" type="guid" value="{u}"/>
                </node>'''

def lua_lista(nome, itens):
    corpo = ",\n".join(f'    "{s}"' for s in itens)
    return f"Caotista.{nome} = {{\n{corpo},\n}}\n"

if __name__ == "__main__":
    raiz = pathlib.Path(__file__).resolve().parent.parent
    nos = list(outcomes("Caotista_Positivo", POSITIVO)) + list(outcomes("Caotista_Negativo", NEGATIVO))
    (raiz / "Public/SimulacrumCaotista/RandomCasts/Outcomes.lsx").write_text(
        '<?xml version="1.0" encoding="UTF-8"?>\n<save>\n    <version major="4" minor="0" revision="9" build="319"/>\n'
        '    <region id="Outcomes">\n        <node id="root">\n            <children>\n'
        + "\n".join(nos) + "\n            </children>\n        </node>\n    </region>\n</save>\n", encoding="utf-8")
    completa = [l.strip() for l in COMPLETA_ARQ.read_text().splitlines() if l.strip()]
    (raiz / "Mods/SimulacrumCaotista/ScriptExtender/Lua/Tabelas.lua").write_text(
        "-- GERADO por build/tabelas.py; não editar à mão.\n"
        + lua_lista("POSITIVO", POSITIVO) + lua_lista("COMPLETA", completa), encoding="utf-8")
    print(len(POSITIVO), "positivos,", len(NEGATIVO), "negativos,", len(completa), "na tabela completa")
