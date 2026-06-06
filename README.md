# PPSSPPConfigs

Configuração completa do PPSSPP para CachyOS com Hyprland, otimizada para upscale 6x com shaders remaster por categoria de jogo.

## Estrutura

```
PPSSPPConfigs/
├── assets/
│   ├── shaders/          ← shaders .fsh customizados + custom.ini
│   └── shaders.ini       ← índice global de shaders
├── CONFIGS/
│   ├── games/            ← profiles por categoria (action, jrpg, racing, fighting, default)
│   ├── ppsspp/
│   │   └── PSP/
│   │       └── SYSTEM/
│   │           ├── ppsspp.ini     ← configuração principal
│   │           └── controls.ini   ← mapeamento do 8BitDo Ultimate 2
│   └── shader-map.conf   ← mapeamento categoria → shader
├── SAVES/
│   └── PSP/              ← save states e saves
├── SCRATCH/
│   ├── cache/            ← shader cache por jogo
│   └── shaders/          ← shaders compilados
├── TEXTURES/             ← texture packs por game ID
└── scripts/
    ├── ppsspp-bootstrap.sh   ← setup inicial e validação
    ├── ppsspp-launch.sh      ← wrapper de lançamento (aplica shader por categoria)
    ├── ppsspp-prime.sh       ← lançador com NVIDIA PRIME offload
    └── sync-shaders.sh       ← sincroniza custom.ini com .fsh disponíveis
```

## ROMs

As ROMs ficam em path separado: `/media/GameStorage/Roms/PSP Games/`

Organizadas por categoria:
```
PSP Games/
├── action/
├── fighting/
├── jrpg/
├── racing/
└── default/
```

## Shaders

Shaders customizados com pipeline remaster: **FXAA + Sharpen + Filmic Tonemap (Uncharted 2) + Vignette**

| Shader | Categoria | Características |
|--------|-----------|-----------------|
| `ACTION.fsh` | action | Sharpen agressivo + contrast boost |
| `JRPG.fsh` | jrpg | Color grade quente + saturação controlada |
| `RACING.fsh` | racing | Sharpen forte + bloom reduction + cool tone |
| `FIGHTING.fsh` | fighting | Edge pop + alta saturação |
| `DEFAULT.fsh` | default | Sharpen leve + correção neutra |

Todos otimizados para resolução interna **6x (4K)** com backend **Vulkan**.

## Scripts

### `ppsspp-bootstrap.sh`

Setup inicial. Deve ser executado após clonar ou em nova máquina.

```bash
# Dry-run (sem executar)
./scripts/ppsspp-bootstrap.sh --dry-run

# Execução real
./scripts/ppsspp-bootstrap.sh
```

O que faz:
- Valida estrutura de diretórios
- Cria symlinks de `assets/shaders/` e `assets/shaders.ini` em `/usr/share/ppsspp/assets/`
- Gera profiles de categoria em `CONFIGS/games/`
- Atualiza `shaders.ini` global
- Valida symlinks pós-execução

### `ppsspp-launch.sh`

Wrapper de lançamento. Detecta a categoria pela pasta da ROM e aplica o shader correto no `ppsspp.ini` antes de iniciar.

```bash
./scripts/ppsspp-launch.sh "/media/GameStorage/Roms/PSP Games/action/God of War.iso"
```

### `ppsspp-prime.sh`

Lançador com NVIDIA PRIME offload para sistemas com GPU híbrida (Intel/AMD + NVIDIA).

### `sync-shaders.sh`

Sincroniza o `custom.ini` com os arquivos `.fsh` presentes em `assets/shaders/`.

## Hardware

| Componente | Valor |
|------------|-------|
| GPU primária | AMD Radeon 680M |
| GPU dedicada | NVIDIA RTX 3070 Ti Laptop |
| Backend | Vulkan (PRIME offload para NVIDIA) |
| Resolução interna | 6x (4K) |
| Texture Scaling | xBRZ 5x |

## Controle

**8BitDo Ultimate 2 Wireless** via Bluetooth.

| Botão | Ação |
|-------|------|
| Home | Abre menu PPSSPP |
| R3 | Fast Forward |
| L3 | Slow Motion |

## Requisitos

- PPSSPP instalado em `/usr/share/ppsspp/`
- Driver NVIDIA com suporte a PRIME offload
- Permissão de escrita em `/usr/share/ppsspp/assets/` (sudo)

## Setup em nova máquina

```bash
git clone git@github.com:SEU_USER/PPSSPPConfigs.git /media/GameStorage/PPSSPPConfigs
cd /media/GameStorage/PPSSPPConfigs
chmod +x scripts/*.sh
./scripts/ppsspp-bootstrap.sh
```
