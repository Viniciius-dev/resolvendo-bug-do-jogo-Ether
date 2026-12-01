# Relatório Técnico: Análise de Crashes do Ether 2050 e Correção via Direct3D 12

**Cliente analisado:** Ether 2050 v1.0.111 (instalado via `Ether2050-Setup-1.0.8 (2).exe`, Launcher v1.0.10)  
**Motor gráfico:** `Godot Engine v4.7.2.stable.custom_build.ed1daf0bf (2026-08-17 01:18:38 UTC)` + `Terrain3D 1.1.0` (`libterrain.windows.release.x86_64.dll`)  
**Ambiente analisado:**
- **SO:** Microsoft Windows 11 Pro (`10.0.26300`, Build `26300`)
- **RAM:** 16 GB (`15.885.770.752` bytes físicos)
- **GPU:** `AMD Radeon(TM) Graphics` (GPU integrada, `vendorID = 0x1002`, `deviceID = 0x1638`)
- **Driver de vídeo:** AMD `31.0.21921.1000` (`driverInfo = 24.9.1`, `18/08/2024`)

---

## 1. Sintomas e Evidências Coletadas

### 1.1. Visualizador de Eventos do Windows & Crash Dumps
Foram analisados **10 crash dumps** em `%LOCALAPPDATA%\CrashDumps\Ether2050.exe.*.dmp` e os registros do `Application Error` (Event ID `1000`) no Visualizador de Eventos do Windows:

| Sintoma | Ocorrências | Código de Exceção | Deslocamento / Endereço |
| --- | --- | --- | --- |
| Access Violation (`0x0`) | 8 de 10 dumps | `0xC0000005` | `+0x0262A089` (leitura de `0x0`) |
| Access Violation (`0x78`) | 1 de 10 dumps (`8064.dmp`) | `0xC0000005` | `+0x0255EE27` (leitura de `0x78`) |
| Access Violation (`0x18`) | 1 de 10 dumps (`23220.dmp`) | `0xC0000005` | `+0x0423D6AB` (leitura de `0x18`) |

Inspeção dos endereços em `Ether2050.exe`:
- `+0x0262A089` está localizado em **`servers/rendering/rendering_server.cpp`** (criação/manipulação de arrays/superfícies de malha).
- `+0x0255EE27` está localizado em **`servers/rendering/rendering_device.cpp`** (`index_array_create` / `_texture_make_mutable`).

### 1.2. Logs da Godot (`%APPDATA%\Godot\app_userdata\Ether 2050\logs\`)
Todos os **5 logs preservados** apresentaram exatamente a mesma falha em cadeia:

| Arquivo de Log | Erros `VkResult error -10` | Último estágio antes do crash |
| --- | --- | --- |
| `godot.log` | **578** | `fx.fx_combat_text` -> `buffer_get_data` |
| `godot2026-12-01T13.38.37.log` | **573** | `fx.fx_combat_text` -> `buffer_get_data` |
| `godot2026-12-01T13.39.34.log` | **561** | `fx.fx_combat_text` -> `buffer_get_data` |
| `godot2026-12-01T14.14.16.log` | **537** | `fx.fx_combat_text` -> `buffer_get_data` |
| `godot2026-12-01T15.28.42.log` | **531** | `fx.fx_combat_text` -> `buffer_get_data` |

Trechos representativos observados nos logs:

```text
Godot Engine v4.7.2.stable.custom_build.ed1daf0bf (2026-08-17 01:18:38 UTC) - https://godotengine.org
Vulkan 1.3.260 - Forward+ - Using Device #0: AMD - AMD Radeon(TM) Graphics

[video] guarda de vídeo integrado ligada: texturas leves, sem MSAA/SSAO/névoa, sombras <= médias
[tex_half] pacote ausente: ../build/massinha_half/assets_massinha_half.pck
...
[graficos] mundo montado e desenhado (perfil personalizada): 33547 ms desde o início do processo, RAM 0 MB, vídeo 731 MB
```

Logo após montar o terreno (`100` regiões Terrain3D), cidade (`Aurin ampliada` + `city v2`), NPCs, vegetação e iniciar o carregamento dos efeitos (`fx.fx_skills_agile`, `fx.fx_bosses`, `fx.fx_raio`, `fx.fx_combat_text`), começam os erros fatais:

```text
ERROR: Couldn't create Vulkan image in memory for use with extra GPU memory tracking (VkResult error -10).
   at: texture_create (drivers/vulkan/rendering_device_driver_vulkan.cpp:2371)
ERROR: Condition "!texture.driver_id" is true. Returning: RID()
   at: texture_create (servers/rendering/rendering_device.cpp:1704)
...
ERROR: Can't create buffer of size: 1728 (VkResult error -10).
   at: buffer_create (drivers/vulkan/rendering_device_driver_vulkan.cpp:2019)
ERROR: Condition "!index_buffer.driver_id" is true. Returning: RID()
   at: index_buffer_create (servers/rendering/rendering_device.cpp:4064)
...
ERROR: Buffer is either invalid or this type of buffer can't be retrieved.
   at: buffer_get_data (servers/rendering/rendering_device.cpp:1293)
```

---

## 2. Causa Raiz (Análise via `vulkaninfo`)

A consulta ao dispositivo Vulkan (`vulkaninfo`) revelou os limites do hardware/driver nesta configuração:

- **`maxMemoryAllocationCount = 4096`**
- **`memoryHeaps[0]` (`MEMORY_HEAP_DEVICE_LOCAL_BIT`):**
  - Tamanho total: **`768.00 MiB`** (`805.306.368` bytes)
  - Orçamento reportado (`budget`): **`729.60 MiB`** (`765.041.024` bytes)
- **`memoryHeaps[2]` (`MEMORY_HEAP_DEVICE_LOCAL_BIT` host-visible):** `256.00 MiB` (`budget = 243.20 MiB`)
- **`memoryHeaps[1]` (memória compartilhada do sistema):** `7.15 GiB`

**Por que o jogo fecha:**
1. O código de erro **`VkResult -10`** na API Vulkan significa **`VK_ERROR_TOO_MANY_OBJECTS`** (limite de objetos/alocações de memória do driver atingido).
2. Antes mesmo de finalizar o streaming do mundo aberto e dos VFX, o cliente já atinge **692–731 MB** de uso de vídeo — praticamente no teto do orçamento do heap local (`729.60 MiB`). Além disso, o pacote de texturas reduzidas (`../build/massinha_half/assets_massinha_half.pck`) não está presente no build distribuído (`[tex_half] pacote ausente`).
3. Ao continuar criando buffers de vértice/índice (mesmo buffers pequenos de ~600–3900 bytes) e texturas durante `fx_skills_agile` / `fx_bosses` / `fx_raio` / `fx_combat_text`, o driver Vulkan da AMD (`24.9.1`) recusa todas as novas alocações com `-10` (`VK_ERROR_TOO_MANY_OBJECTS`).
4. O `RenderingDevice` retorna `RID()` vazio para texturas e buffers de malha; logo em seguida o `RenderingServer` tenta acessar esses buffers inválidos e ocorre o crash `0xC0000005` por ponteiro nulo.

*(Observação adicional para os desenvolvedores do jogo: o `settings.cfg` também continha `preset="personalizada"`, `aa="msaa2"`, `tex="normais"`, `fx_skill="completos"` com `perfil_escolhido_pelo_jogador=true`, enquanto a guarda de vídeo integrado registrava `texturas leves, sem MSAA/SSAO/névoa`. Mesmo com a guarda ativa, o volume de alocações no Vulkan excedeu o limite do driver integrado AMD.)*

---

## 3. O Que Mudamos e Melhoramos

### Mudança aplicada (não invasiva)
Criamos o arquivo **`override.cfg`** na pasta `game/` (`%LOCALAPPDATA%\Programs\Ether 2050\game\override.cfg`):

```ini
[rendering]

rendering_device/driver.windows="d3d12"
```

### Por que Direct3D 12 resolve esse problema
1. **Sem limite de `4096` alocações Vulkan (`VK_ERROR_TOO_MANY_OBJECTS`):** o modelo WDDM do Direct3D 12 no Windows não possui essa restrição fixa de `VkDeviceMemory` por objeto e gerencia residência/paginação entre VRAM dedicada (1 GB UMA) e RAM compartilhada (7.15 GiB) de forma transparente.
2. **Mantém o pipeline Forward+:** diferentemente de `--rendering-driver opengl3` (modo Compatibility, que gera avisos como `FSR1 3D scaling is only available when using the Forward+ renderer` e `Screen-space AA is only available when using the Forward+ or Mobile renderer`), o `d3d12` preserva o **Forward+** nativo do jogo.
3. **Sem dependências externas faltantes:** `Ether2050.exe` já embute o suporte necessário ao backend D3D12 (não exige `dxil.dll`/`dxcompiler.dll` avulsas na pasta do jogo).
4. **Compatível com o Launcher:** como `EtherLauncher.exe` executa `Ether2050.exe` diretamente sem sobrescrever `override.cfg` durante inicialização normal, o arquivo entra em vigor automaticamente sem modificar executáveis, `.pck` ou `version.json`.

### O que foi verificado
- Executado `Ether2050.console.exe --quit` sem argumentos de linha de comando (simulando o lançamento padrão pelo Launcher) com o `override.cfg` instalado e usando o diretório `user://` real do usuário.
- Confirmado no console:
  - `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon(TM) Graphics`
  - Guarda de vídeo integrado aplicada sem erros de alocação de GPU na inicialização.
- **Limitação do teste automatizado:** a verificação foi feita até a abertura da janela gráfica com `--quit` (sem login em servidor/sessão de gameplay prolongada), cabendo ao jogador validar em sessão real de jogo.

---

## 4. Sugestões de Melhoria para os Desenvolvedores (Upstream)

Caso a equipe do **Ether 2050** leia este relatório:
1. **Fallback ou opção de Direct3D 12 no Launcher/Configurações** para Windows (especialmente ao detectar GPUs integradas AMD/Intel ou após detectar `VkResult -10` / crash anterior).
2. **Incluir `assets_massinha_half.pck`** (atualmente ausente na build `1.0.111`) ou reduzir a criação simultânea de buffers pequenos / combinar malhas e pools de VFX para não atingir `maxMemoryAllocationCount = 4096` no Vulkan.
3. **Tratar falhas de criação de buffer/textura** antes de chamar `buffer_get_data` / criação de superfícies de malha no `RenderingServer` para evitar `0xC0000005` quando o `RID` retornar inválido.
