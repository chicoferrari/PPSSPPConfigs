#!/usr/bin/env bash
set -euo pipefail

### ===== DRY-RUN MODE =====
DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=true
    echo -e "\e[1;35m[DRY-RUN]\e[0m Nenhum comando será executado.\n"
fi

RUN() {
    if $DRY_RUN; then
        echo -e "\e[1;35m[DRY-RUN]\e[0m $*"
    else
        eval "$@"
    fi
}

### ===== BASE PATHS =====
BASE="/media/GameStorage/PPSSPPConfigs"
ROMS="$BASE/../Roms/PSP Games"
ASSETS_SRC="$BASE/assets"
ASSETS_TARGET="/usr/share/ppsspp/assets"
PPSSPP_CONFIG_DIR="$HOME/.config/ppsspp"
GAME_CONFIG="$BASE/CONFIGS/games"
SHADER_MAP="$BASE/CONFIGS/shader-map.conf"

# Path do backup fixado no início para evitar bug de virada de meia-noite
ASSETS_BAK="${ASSETS_TARGET}.bak.$(date +%F)"

# Subpastas e arquivos a serem linkados (configurável)
LINK_DIRS=("shaders")
LINK_FILES=("shaders.ini")

### ===== COLORS =====
INFO()  { echo -e "\e[1;34m[INFO]\e[0m $1"; }
WARN()  { echo -e "\e[1;33m[WARN]\e[0m $1"; }
ERROR() { echo -e "\e[1;31m[ERR ]\e[0m $1"; }

### ===== 1. VALIDATE STRUCTURE =====
INFO "Validando estrutura base..."
for dir in action jrpg racing fighting default; do
    if [[ ! -d "$ROMS/$dir" ]]; then
        WARN "Pasta faltando: $ROMS/$dir (criando)"
        RUN mkdir -p "\"$ROMS/$dir\""
    fi
done

### ===== 2. BACKUP ASSETS (SAFETY) =====
INFO "Backup do assets do PPSSPP..."
if [[ -d "$ASSETS_BAK" ]]; then
    WARN "Backup já existe: $ASSETS_BAK (pulando)"
elif [[ -d "$ASSETS_TARGET" && ! -L "$ASSETS_TARGET" ]]; then
    RUN sudo mv "\"$ASSETS_TARGET\"" "\"$ASSETS_BAK\""
    INFO "Backup criado: $ASSETS_BAK"
else
    WARN "$ASSETS_TARGET não existe ou já é symlink (pulando backup)"
fi

### ===== 3. RECREATE ASSETS DIR E LINK SUBPASTAS =====
INFO "Recriando diretório assets e criando symlinks por subpasta..."
RUN sudo mkdir -p "\"$ASSETS_TARGET\""

# Restaura arquivos soltos do backup
if [[ -d "$ASSETS_BAK" ]]; then
    INFO "Restaurando arquivos soltos do backup..."
    if $DRY_RUN; then
        echo -e "\e[1;35m[DRY-RUN]\e[0m sudo find \"$ASSETS_BAK\" -maxdepth 1 -type f -exec cp -n {} \"$ASSETS_TARGET/\" \\;"
    else
        sudo find "$ASSETS_BAK" -maxdepth 1 -type f -exec cp -n {} "$ASSETS_TARGET/" \;
    fi
fi

# Symlinks de diretórios configuráveis
for dir in "${LINK_DIRS[@]}"; do
    target="$ASSETS_TARGET/$dir"
    source="$ASSETS_SRC/$dir"
    if [[ -L "$target" || -d "$target" ]]; then
        RUN sudo rm -rf "\"$target\""
    fi
    RUN sudo ln -s "\"$source\"" "\"$target\""
    INFO "Symlink dir : $target -> $source"
done

# Symlinks de arquivos configuráveis
for file in "${LINK_FILES[@]}"; do
    target="$ASSETS_TARGET/$file"
    source="$ASSETS_SRC/$file"
    if [[ -L "$target" || -f "$target" ]]; then
        RUN sudo rm -f "\"$target\""
    fi
    RUN sudo ln -s "\"$source\"" "\"$target\""
    INFO "Symlink file: $target -> $source"
done

### ===== 4. ENSURE CONFIG DIR =====
INFO "Garantindo diretório de configs PPSSPP..."
RUN mkdir -p "\"$PPSSPP_CONFIG_DIR\""

### ===== 5. LOAD SHADER MAP =====
declare -A SHADERS
if [[ -f "$SHADER_MAP" ]]; then
    INFO "Carregando shader-map: $SHADER_MAP"
    while IFS='=' read -r key val; do
        [[ "$key" =~ ^#.*$ || -z "$key" ]] && continue
        key="${key// /}"
        val="${val// /}"
        SHADERS["$key"]="$val"
    done < "$SHADER_MAP"
else
    WARN "shader-map.conf não encontrado, usando defaults hardcoded"
    SHADERS[action]="PSP_REMASTER.fsh"
    SHADERS[jrpg]="colorcorrection.fsh"
    SHADERS[racing]="sharpen.fsh"
    SHADERS[fighting]="crt.fsh"
    SHADERS[default]="natural.fsh"
fi

### ===== 6. GENERATE CATEGORY PROFILES =====
INFO "Gerando profiles por categoria..."
for cat in "${!SHADERS[@]}"; do
    ini="$GAME_CONFIG/${cat}.ini"
    shader="${SHADERS[$cat]}"
    if ! $DRY_RUN; then
        cat > "$ini" <<EOF
# Auto-generated profile - DO NOT EDIT MANUALLY
[General]
Category=$cat
[Graphics]
PostShader=$shader
[Emulation]
# Adicione tweaks por categoria aqui
EOF
    fi
    INFO "Profile: $ini → $shader"
done

### ===== 7. SYNC SHADERS.INI (GLOBAL INDEX) =====
INFO "Atualizando shaders.ini global..."
if ! $DRY_RUN; then
    {
        echo "# Auto-generated shader registry"
        echo "[Profiles]"
        for cat in "${!SHADERS[@]}"; do
            echo "$cat=${SHADERS[$cat]}"
        done
    } > "$ASSETS_SRC/shaders.ini"
fi

### ===== 8. FIX PERMISSIONS =====
INFO "Ajustando permissões..."
RUN chmod -R 755 "\"$ASSETS_SRC\""

### ===== 9. VALIDAÇÃO PÓS-BOOTSTRAP =====
INFO "Validando symlinks..."
ERRORS=0
for dir in "${LINK_DIRS[@]}"; do
    target="$ASSETS_TARGET/$dir"
    if $DRY_RUN; then
        INFO "[DRY-RUN] Verificaria symlink: $target"
    elif [[ -L "$target" && -d "$target" ]]; then
        INFO "OK symlink dir : $target -> $(readlink "$target")"
    else
        ERROR "Symlink inválido: $target"
        (( ERRORS++ )) || true
    fi
done
for file in "${LINK_FILES[@]}"; do
    target="$ASSETS_TARGET/$file"
    if $DRY_RUN; then
        INFO "[DRY-RUN] Verificaria symlink: $target"
    elif [[ -L "$target" && -f "$target" ]]; then
        INFO "OK symlink file: $target -> $(readlink "$target")"
    else
        ERROR "Symlink inválido: $target"
        (( ERRORS++ )) || true
    fi
done

if [[ $ERRORS -gt 0 ]]; then
    ERROR "Bootstrap concluído com $ERRORS erro(s). Verifique acima."
    exit 1
fi

### ===== 10. DONE =====
INFO "Bootstrap concluído com sucesso!"
INFO "PPSSPP pronto para uso com categorias automáticas."
