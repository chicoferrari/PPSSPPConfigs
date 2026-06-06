#!/bin/bash

set -e

BASE="/media/GameStorage/PPSSPPConfigs"

echo "[1/4] Criando links do PPSSPP..."

sudo rm -rf /usr/share/ppsspp/assets/shaders.bak 2>/dev/null || true

if [ -d /usr/share/ppsspp/assets/shaders ] && [ ! -L /usr/share/ppsspp/assets/shaders ]; then
    sudo mv /usr/share/ppsspp/assets/shaders /usr/share/ppsspp/assets/shaders.bak
fi

sudo ln -sfn "$BASE/assets/shaders" /usr/share/ppsspp/assets/shaders

echo "[2/4] Garantindo permissões..."
chmod -R u+rwX "$BASE"

echo "[3/4] Criando scripts executáveis..."
chmod +x "$BASE/scripts/"*.sh

echo "[4/4] OK - PPSSPP environment pronto"
