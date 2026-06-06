#!/bin/bash

BASE="/media/GameStorage/PPSSPPConfigs/assets/shaders"

# garante que custom.ini sempre existe e reflete arquivos atuais
cat > "$BASE/custom.ini" <<EOF
# Auto-generated shader registry
EOF

for f in "$BASE"/*.fsh; do
    [ -f "$f" ] || continue

    name=$(basename "$f" .fsh)

    cat >> "$BASE/custom.ini" <<EOF

[$name]
Name=$name
Fragment=$name.fsh
Vertex=fxaa.vsh
EOF

done
