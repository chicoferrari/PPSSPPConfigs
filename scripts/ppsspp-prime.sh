#!/bin/bash

BASE="/media/GameStorage/PPSSPPConfigs"

export PPSSPP_ASSETS_DIR="$BASE/assets"

# NVIDIA offload (mantido)
export __NV_PRIME_RENDER_OFFLOAD=1
export __GLX_VENDOR_LIBRARY_NAME=nvidia
export __VK_LAYER_NV_optimus=NVIDIA_only

# garante shaders sincronizados
"$BASE/scripts/sync-shaders.sh" >/dev/null 2>&1

exec PPSSPPSDL "$@"
