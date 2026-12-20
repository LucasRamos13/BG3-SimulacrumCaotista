#!/usr/bin/env python3
"""Textos do mod (inglês, o idioma instalado no jogo). Gera Localization/English/Caotista.xml
e imprime a tabela chave -> handle. Handles são determinísticos (uuid5 da chave)."""
import uuid, sys, html, pathlib
NS = uuid.UUID("0c317d25-612b-4165-84f8-5baa4a0bf2c1")
def handle(chave): return "h" + str(uuid.uuid5(NS, chave)).replace("-", "g")

T = {
 "SUB_NOME": "Caotista",
 "SUB_DESC": "An Artificer who built their firearms around a sliver of raw wild magic. Every shot is a gamble with reality: the Caotista turns surges into weapons and learns, in time, to hold the chaos steady or let it run free.",
 "NUCLEO_NOME": "Unstable Core",
 "NUCLEO_DESC": "Each time you hit a creature with a firearm, roll a d20. On a 1, a Wild Magic Surge erupts from you, drawn from the full Wild Magic table.",
 "TIRO_NOME": "Destabilizing Shot",
 "TIRO_DESC": "When you land a Critical Hit with a firearm, the target must succeed a Constitution Saving Throw against your spell save DC or suffer a harmful Wild Magic Surge.",
 "RICO_NOME": "Ricochet",
 "RICO_DESC": "When you land a Critical Hit with a firearm, or your Unstable Core surges, the bullet ricochets to another enemy within 6m and deals your ranged weapon damage.",
 "RICO_PROJ_DESC": "The bullet ricochets to a nearby enemy.",
 "CAOS_NOME": "Controlled Chaos",
 "CAOS_DESC": "When your Unstable Core surges, two surges are rolled instead of one and appear on your hotbar as free spells. Cast the one you want; the other vanishes.",
 "CRIT_NOME": "Critically Stable Core",
 "CRIT_DESC": "Switch freely between two states, at no cost.<br><br><b>Stable</b> (off): your Unstable Core only produces beneficial surges.<br><b>Unstable</b> (on): every firearm hit triggers a surge, either a harmful one on the target or a beneficial one on you. Your core still rolls its own surge, and it may backfire.",
 "INSTAVEL_NOME": "Core: Unstable",
 "INSTAVEL_DESC": "Every firearm hit triggers a surge: harmful on the target or beneficial on you. Your own core surges may backfire.",
 "ESCOLHA_NOME": "Controlled Chaos",
 "ESCOLHA_DESC": "Two Wild Magic Surges are waiting on your hotbar. Cast the one you want; the other vanishes.",
}

if __name__ == "__main__":
    raiz = pathlib.Path(__file__).resolve().parent.parent
    linhas = ['<?xml version="1.0" encoding="utf-8"?>', '<contentList>']
    for k, v in T.items():
        linhas.append(f'  <content contentuid="{handle(k)}" version="1">{html.escape(v, quote=False)}</content>')
    linhas.append('</contentList>')
    (raiz / "Localization/English/Caotista.xml").write_text("\n".join(linhas) + "\n", encoding="utf-8")
    for k in T: print(f"{k:16} {handle(k)}")
