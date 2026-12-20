#!/usr/bin/env bash
# Monta, converte e empacota o mod SimulacrumCaotista (raça Simulacrum + subclasse Caotista).
# Uso: build/empacotar.sh [--instalar]. Requer o comando `divine` (LSLib via Wine).
set -euo pipefail
cd "$(dirname "$0")/.."
MOD=SimulacrumCaotista
STAGE=build/staging/$MOD
OUT=build/out/$MOD.pak
MODS_DIR="$HOME/.local/share/Steam/steamapps/compatdata/1086940/pfx/drive_c/users/steamuser/AppData/Local/Larian Studios/Baldur's Gate 3/Mods"

w() { winepath -w "$1"; }
dv() { divine -g bg3 "$@" 2>&1 | grep -avE 'pci id for fd|MESA-EGL' || true; }

# Arquivos gerados do Caotista (textos e tabelas de surto) sempre atualizados
python3 build/textos.py >/dev/null
python3 build/tabelas.py

rm -rf build/staging build/out; mkdir -p "$STAGE" build/out
cp -r Mods Public Localization "$STAGE/"
find "$STAGE" -type d -empty -delete

# LSX -> LSF nos lugares onde o jogo espera binário (só a parte da raça; o resto é lido em .lsx)
conv() { # origem.lsx destino.lsf
  dv -a convert-resource -s "$(w "$1")" -d "$(w "$2")"
  [[ -f "$2" ]] || { echo "ERRO: falha ao converter $1"; exit 1; }
  rm -f "$1"
}
P="$STAGE/Public/$MOD"
conv "$P/RootTemplates/Simulacrum.lsx" "$P/RootTemplates/_merged.lsf"
conv "$P/Content/[PAK]_CharacterVisuals/Simulacrum.lsx" "$P/Content/[PAK]_CharacterVisuals/_merged.lsf"
for t in "$P"/Tags/*.lsx; do conv "$t" "${t%.lsx}.lsf"; done

# Localização XML -> .loca
for x in "$STAGE"/Localization/*/*.xml; do
  dv -a convert-loca -s "$(w "$x")" -d "$(w "${x%.xml}.loca")"
  [[ -f "${x%.xml}.loca" ]] || { echo "ERRO: falha na localização $x"; exit 1; }
  rm -f "$x"
done

dv -a create-package -s "$(w "$STAGE")" -d "$(w "$OUT")" -c lz4
[[ -f "$OUT" ]] || { echo "ERRO: .pak não criado"; exit 1; }
echo "Pacote: $OUT ($(stat -c %s "$OUT") bytes)"
( cd "$STAGE" && find . -type f | sort )

if [[ "${1:-}" == "--instalar" ]]; then
  cp -v "$OUT" "$MODS_DIR/$MOD.pak"
  for antigo in Simulacrum Caotista; do
    [[ -f "$MODS_DIR/$antigo.pak" ]] && echo "AVISO: $antigo.pak (versão separada) ainda está instalado; desative/remova para não duplicar conteúdo."
  done
fi
