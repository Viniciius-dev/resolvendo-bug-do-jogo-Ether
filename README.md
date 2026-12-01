# Ether 2050 — Correção de Crash Vulkan (`VkResult -10` / `0xC0000005`)

Correção comunitária para o fechamento repentino (**crash**) do **Ether 2050** (testado no cliente **v1.0.111**, Godot 4.7.2) em PCs Windows com **GPU integrada AMD Radeon(TM) Graphics** ou placas com pouca VRAM dedicada.

> **Resumo:** O jogo usa **Vulkan (Forward+)** por padrão no Windows. Em GPUs integradas AMD (com 768 MiB–1 GB de VRAM dedicada e limite de `4096` alocações no Vulkan), o carregamento do mundo e dos efeitos esgota o limite de objetos/memória do Vulkan (`VkResult error -10` / `VK_ERROR_TOO_MANY_OBJECTS`) e causa um crash `0xC0000005`. Esta correção adiciona um `override.cfg` simples que muda o driver gráfico do jogo para **Direct3D 12 (`d3d12`)**, mantendo o renderizador **Forward+** completo.

---

## O que foi encontrado e o que esta correção muda

- **Problema identificado:**
  - Durante o carregamento do mundo aberto e efeitos (`fx_skills_agile`, `fx_bosses`, `fx_raio`, `fx_combat_text`), o Vulkan falha centenas de alocações de textura e buffer com `VkResult error -10` (`VK_ERROR_TOO_MANY_OBJECTS`).
  - As funções de renderização do Godot passam a receber `RID()` inválidos e o processo `Ether2050.exe` fecha com **Access Violation (`0xC0000005`)** lendo `0x0`.
  - Veja todos os detalhes técnicos, logs e crash dumps no arquivo [RELATORIO_TECNICO.md](./RELATORIO_TECNICO.md).
- **O que mudamos:**
  - Não alteramos nenhum `.exe` ou `.pck` do jogo.
  - Adicionamos apenas um arquivo oficial suportado pela Godot Engine, o [`override.cfg`](./override.cfg), na pasta `game/` do Ether 2050:
    ```ini
    [rendering]

    rendering_device/driver.windows="d3d12"
    ```
  - Isso faz o `Ether2050.exe` iniciar com **`D3D12 12_0 - Forward+`** automaticamente (inclusive quando aberto pelo `EtherLauncher.exe`).

---

## Como baixar (GitHub)

### Opção A — Baixar pelo navegador (mais fácil)
1. Nesta página do repositório no GitHub, clique no botão verde **`<> Code`**.
2. Clique em **`Download ZIP`**.
3. Quando o download terminar, clique com o botão direito no arquivo `.zip` e escolha **`Extrair tudo...`** (extraia para uma pasta qualquer, por exemplo na Área de Trabalho ou Downloads).

### Opção B — Baixar via Git (terminal)
```bash
git clone https://github.com/SEU-USUARIO/SEU-REPOSITORIO.git
```
*(Substitua pela URL real do seu repositório após publicar no GitHub.)*

---

## Como instalar a correção

### Método 1 — Instalador automático (recomendado)
1. Dentro da pasta extraída, dê um **duplo clique** em **`instalar-correcao.bat`**.
2. Ele vai procurar o jogo automaticamente na pasta padrão:
   `%LOCALAPPDATA%\Programs\Ether 2050\game\`
   *(Se o seu jogo estiver instalado em outro local, o script pedirá para você colar o caminho da pasta `game` onde fica o `Ether2050.exe`.)*
3. Quando aparecer **`[OK] Correcao instalada com sucesso`**, feche a janela e abra o **Ether 2050** normalmente pelo Launcher.

> **Observação:** Na primeira vez que você abrir o jogo em Direct3D 12, o carregamento inicial pode demorar alguns segundos extras enquanto o cache de shaders é gerado.

### Método 2 — Instalação manual
1. Abra o Explorador de Arquivos e cole este caminho na barra de endereço:
   ```text
   %LOCALAPPDATA%\Programs\Ether 2050\game
   ```
2. Copie o arquivo **`override.cfg`** desta pasta para dentro da pasta `game` (ao lado do `Ether2050.exe`).
3. Abra o jogo normalmente pelo Launcher.

---

## Como confirmar se a correção está ativa

Após abrir o jogo uma vez, abra o log em:
```text
%APPDATA%\Godot\app_userdata\Ether 2050\logs\godot.log
```
Nas primeiras linhas deve aparecer algo como:
```text
D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon(TM) Graphics
```
Se aparecer `D3D12 12_0 - Forward+`, a correção está funcionando.

---

## Dicas extras para GPUs integradas (AMD / Intel)

Se mesmo em Direct3D 12 você tiver quedas de FPS ou uso alto de memória em cidades/dungeons:
1. **Atualize o driver da placa de vídeo** (ex.: AMD Software: Adrenalin Edition).
2. **Reduza opções pesadas nas configurações de vídeo do jogo** (ou no launcher/menu):
   - Desative o Anti-Aliasing (`MSAA`),
   - Use texturas em **Leves**,
   - Reduza a qualidade de efeitos (`FX` de skills, monstros e ambiente) e a escala de renderização (`scale`).
3. **Aumente a VRAM dedicada na BIOS (opcional):** em notebooks/PCs com GPU integrada AMD Ryzen e 16 GB+ de RAM, aumentar o **UMA Frame Buffer Size** na BIOS de `1 GB` para `2 GB` ou `4 GB` dá mais folga para texturas e malhas 3D.
4. **Se uma atualização do Launcher apagar o `override.cfg`:** basta rodar o `instalar-correcao.bat` novamente.

---

## Como remover a correção (voltar ao Vulkan)

- Dê um duplo clique em **`remover-correcao.bat`**, **ou**
- Apague manualmente o arquivo `override.cfg` de `%LOCALAPPDATA%\Programs\Ether 2050\game\`.
