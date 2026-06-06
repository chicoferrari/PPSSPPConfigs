#!/usr/bin/env bash
set -euo pipefail

### ===== BASE PATHS =====
BASE="/media/GameStorage/PPSSPPConfigs"
PPSSPP_INI="$BASE/CONFIGS/ppsspp/PSP/SYSTEM/ppsspp.ini"
SHADER_MAP="$BASE/CONFIGS/shader-map.conf"
PRIME_SCRIPT="$BASE/scripts/ppsspp-prime.sh"

### ===== COLORS =====
INFO()  { echo -e "\e[1;34m[INFO]\e[0m $1"; }
WARN()  { echo -e "\e[1;33m[WARN]\e[0m $1"; }
ERROR() { echo -e "\e[1;31m[ERR ]\e[0m $1"; exit 1; }

### ===== VALIDATE ARG =====
if [[ $# -lt 1 ]]; then
    ERROR "Uso: $0 <path/to/rom.iso>"
fi

ROM="$1"
if [[ ! -f "$ROM" ]]; then
    ERROR "ROM não encontrada: $ROM"
fi

### ===== DETECT CATEGORY =====
CATEGORY=$(basename "$(dirname "$ROM")")
INFO "ROM      : $ROM"
INFO "Categoria: $CATEGORY"

### ===== LOAD SHADER MAP =====
declare -A SHADER_FSH    # ex: PSP_REMASTER.fsh
declare -A SHADER_NAME   # ex: PSP_REMASTER

if [[ -f "$SHADER_MAP" ]]; then
    while IFS='=' read -r key val; do
        [[ "$key" =~ ^#.*$ || -z "$key" ]] && continue
        key="${key// /}"
        fsh="${val%%:*}"
        name="${val##*:}"
        fsh="${fsh// /}"
        name="${name// /}"
        SHADER_FSH["$key"]="$fsh"
        SHADER_NAME["$key"]="$name"
    done < "$SHADER_MAP"
else
    WARN "shader-map.conf não encontrado, usando default"
    SHADER_FSH[default]="natural.fsh"
    SHADER_NAME[default]="NATURAL"
fi

### ===== RESOLVE SHADER =====
if [[ -n "${SHADER_FSH[$CATEGORY]:-}" ]]; then
    FSH="${SHADER_FSH[$CATEGORY]}"
    NAME="${SHADER_NAME[$CATEGORY]}"
else
    WARN "Categoria '$CATEGORY' não mapeada, usando default"
    FSH="${SHADER_FSH[default]:-natural.fsh}"
    NAME="${SHADER_NAME[default]:-NATURAL}"
fi
INFO "Shader   : $FSH ($NAME)"

### ===== APPLY SHADER TO ppsspp.ini =====
if [[ ! -f "$PPSSPP_INI" ]]; then
    ERROR "ppsspp.ini não encontrado: $PPSSPP_INI"
fi

# [Graphics] PostShader = arquivo.fsh
if grep -q "^PostShader = " "$PPSSPP_INI"; then
    sed -i "s/^PostShader = .*/PostShader = $FSH/" "$PPSSPP_INI"
else
    sed -i "/^\[Graphics\]/a PostShader = $FSH" "$PPSSPP_INI"
fi

# [PostShaderList] PostShader1 = NOME
if grep -q "^PostShader1 = " "$PPSSPP_INI"; then
    sed -i "s/^PostShader1 = .*/PostShader1 = $NAME/" "$PPSSPP_INI"
else
    sed -i "/^\[PostShaderList\]/a PostShader1 = $NAME" "$PPSSPP_INI"
fi

INFO "ppsspp.ini atualizado: PostShader=$FSH | PostShader1=$NAME"

### ===== LAUNCH =====
INFO "Iniciando PPSSPP..."
exec "$PRIME_SCRIPT" "$ROM"
