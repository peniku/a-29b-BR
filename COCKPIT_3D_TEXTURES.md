# A-29B Super Tucano by Pipo (DCS) — Plano de Melhorias 3D e Texturas do Cockpit

> **Projeto:** **A-29B Super Tucano by Pipo** (`peniku/a-29b-BR`), fork evolutivo baseado no projeto original iniciado por **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).

> [!IMPORTANT]
> **LEITURA OBRIGATÓRIA PARA QUALQUER IA QUE MEXER EM 3D OU TEXTURAS NESTE PROJETO:**
> 1. Leia este documento inteiro antes de editar qualquer `.EDM` ou textura.
> 2. **Documente aqui TUDO o que for levantado, pesquisado, alterado ou testado** no 3D e nas texturas.
> 3. **SEMPRE faça backup** do `Cockpit/Shape/Cockpit_A-29B.EDM` e de qualquer textura/zip antes de sobrescrever.
> 4. Para assuntos de Flight Model (EFM/Lua), consulte [`FM_INVESTIGATION.md`](./FM_INVESTIGATION.md).

---

## 1. Inventário de Arquivos 3D e Texturas do Cockpit

- **Modelo 3D compilado do cockpit:** `Cockpit/Shape/Cockpit_A-29B.EDM` (~6,6 MB, não criptografado; ~108 mil triângulos no total; sem `.blend`/`.max` fonte no repositório).
- **Ferramenta local disponível:** Blender 4.2 instalado na máquina.
- **Texturas do cockpit:**
  - `Cockpit/Textures/`: `A29_frontal_panel*.png`, `A29_CMFD*.png`, `A29_UFCP*.png`, `A29_instruments*.png`, `A29_alarms*.png` (diffuse, `_nml`, `_RoughMet`, `_lm`).
  - `Textures/A-29B.zip`: `a29b_Cockpit1.dds`, `a29b_consoleinstruments.dds` (`_RoughMet`, `_nml`, `_lm`), `a29b_frontinstruments.dds`, `a29b_panels.bmp`, `a29b_glass.dds`, `a29b_mirrors.dds`, `a29b_throttle.png`.

---

## 2. Lista de Itens Levantados (Backlog 3D & Texturas — Sincronizado com GitHub Issues)

> **Modo atual:** Todos os itens abaixo também estão registrados como Issues em `peniku/a-29b-BR`:
> - **Issue #2:** Item #1 — Arco do Canopy, Moldura do Para-Brisa e Vidro (3D + PBR)
> - **Issue #3:** Item #2 — Console Direito, Painel de Disjuntores (CBs), Piso e Assento Mk.10LCX
> - **Issue #4:** Item #3 — Alavanca do Trem de Pouso (Gear UP/DOWN) + Luzes do Trem (Lua)
> - **Issue #5:** Item #4 — Alavanca do Flap dessincronizada Cockpit ↔ HOTAS (Lua)
> - **Issue #6:** Item #5 — Painel Frontal (1ª Versão A-29B FAB), Botão SALVO e VSI
> - **Issue #7:** Calibração fina em voo da `A29B_EFM.dll` (ver `FM_INVESTIGATION.md`)

### Item #1 — Arco do Canopy, Moldura do Para-Brisa e Vidro (3D + PBR)
- **Problema observado:** O arco superior do canopy tem aspecto "quadriculado"/facetado com segmentos retos visíveis.
- **Causa raiz:** Baixa contagem de polígonos na malha original (`Cockpit_A-29B.EDM` — a moldura inteira do canopy tem apenas **1.098 triângulos**).
- **Plano aprovado:**
  - **3D (cirúrgico):** Suavizar **apenas** a moldura do canopy, moldura do para-brisa e vidro no Blender 4.2 com mais segmentos na curva, gravando essas peças numa cópia do `Cockpit_A-29B.EDM` **sem mexer** em botões clicáveis (`PNT_*`), telas/connectors (HUD/CMFD/UFCP/BFI) nem animações.
  - **Cuidados obrigatórios:**
    1. Preservar a separação hierárquica entre arco fixo (para-brisa) e arco móvel (animação de abrir/fechar canopy).
    2. Proteger/checar o encaixe dos dois espelhos (`mirror_material.fx`) e da caixa/sensor no topo do arco para não flutuarem nem enterrarem.
    3. Preservar UVs e recalcular normais suaves + tangentes.
  - **Textura/PBR complementar:** Ajustar cor e `RoughMet` do arco para acabamento fosco antirreflexo (fiel ao A-29B real) em vez do cinza claro brilhante atual.
- **Status:** `CONCLUÍDO E VALIDADO NO DCS (Issue #2 fechada)`

### Item #2 — Console Direito, Parede Lateral, Piso e Assento Ejetável (Texturas + PBR)
- **Problema observado (print do console direito):**
  1. **Painéis do Console Direito** (`MDP 1/2`, `AVIONICS MASTER`, `SMS`, `V/UHF`, `ECS`, `ELECTRIC`, `ICE PROT`, `PITOT/STAT`, `INTL LT`):
     - Legendas borradas / baixa resolução;
     - Switches e knobs brancos estourados/chapados sem textura metálica, serrilhado ou sombreamento;
     - Guardas vermelhos (painel `ELECTRIC`) com aparência de plástico liso sem relevo/desgaste.
  2. **Estrutura cinza do console direito e parede lateral/trilho do canopy:** cor cinza chapada totalmente lisa (sem grão de pintura aeronáutica, sem rebites, sem desgaste de uso, sem `RoughMet` realista).
  3. **Grade/suporte cinza abaixo do painel `FUEL`:** cinza liso sem textura/profundidade.
  4. **Piso metálico do cockpit (canto inferior esquerdo):** textura muito borrada / baixa resolução.
  5. **Lateral do assento ejetável (Martin-Baker Mk.10LCX, centro inferior):** textura extremamente pixelada/borrada na lateral escura e na faixa de advertência amarelo/preto.
- **Arquivos alvo prováveis:** `Textures/A-29B.zip` (`a29b_Cockpit1.dds`, `a29b_consoleinstruments.dds` + `_nml`/`_RoughMet`/`_lm`, `a29b_panels.bmp`).
- **Plano aprovado:**
  - Buscar **fotos de referência reais** do cockpit do Embraer A-29B Super Tucano (FAB / USAF / Sierra Nevada — console direito, painéis ECS/ELECTRIC/ICE PROT/INTL LT, piso e assento Martin-Baker Mk.10LCX).
  - Refazer/upscalar as texturas (2K/4K) com tipografia nítida, pintura aeronáutica fosca com leve desgaste operacional, rebites/parafusos, e mapas `_nml` (normal) e `_RoughMet` (PBR) coerentes.
- **Status:** `PENDENTE (Issue #3)`

### Item #3 — Alavanca do Trem de Pouso (Gear UP/DOWN) sem Animação + Luzes do Trem (Lua + Textura)
- **Problema observado (print do painel LANDING GEAR):** A alavanca do trem de pouso (`PNT_821`, arg `821`) nunca se move entre UP e DOWN — fica sempre travada na mesma posição.
- **Causa raiz já identificada no código Lua (não precisa mexer no `.EDM`!):**
  - Em `Cockpit/Scripts/clickabledata.lua` (linhas 109–113), `PNT_821` (Landing Gear Up/Down, `arg 821`), `PNT_822`, `PNT_823` e `PNT_851` estão ligados a `devices.GEAR`.
  - Porém, em `Cockpit/Scripts/device_init.lua` (linha 29), **`creators[devices.GEAR]` está comentado** (`-- creators[devices.GEAR] = ...`), então nenhum script Lua anima o `arg 821` nem controla as 4 luzes de indicação do trem (`GEAR_NOSE_LIGHT`, `GEAR_LEFT_LIGHT`, `GEAR_RIGHT_LIGHT`, `GEAR_HANDLE_LIGHT`, args `209–212`).
- **Plano aprovado:**
  - Reativar `devices.GEAR` em `Cockpit/Scripts/device_init.lua` apontando para `Systems/gear.lua` corrigido.
  - Sincronizar a animação da alavanca (`arg 821`) tanto por clique no cockpit quanto por atalho de teclado/HOTAS (`G` / `Gear Up` / `Gear Down`), refletindo o estado real do trem na `A29B_EFM.dll`.
  - Ativar as 4 luzes do trem de pouso (3 verdes travado embaixo + luz vermelha na alavanca em trânsito).
  - *Visual/Textura:* aproveitar o pacote de texturas para melhorar também o acabamento da roda branca da alavanca e do painel `LANDING GEAR` / `EXT LT` ao lado.
- **Status:** `CONCLUÍDO E VALIDADO NO DCS (Issues #4, #13 e #14 fechadas)`

### Item #4 — Alavanca do Flap no Quadrante da Manete dessincronizada nos dois sentidos (Lua)
- **Problema confirmado pelo usuário no DCS:**
  - **Clicando no cockpit (`PNT_912`, arg `912`):** a alavanca 3D se move, mas **não baixa/sobe os flaps nas asas** (não aciona o EFM).
  - **Usando comando de joystick/HOTAS (`PlaneFlaps`/`On`/`Off`):** **baixa/sobe os flaps nas asas**, mas **não movimenta a alavanca 3D no cockpit**.
- **Causa raiz já identificada no código Lua:**
  - Em `Cockpit/Scripts/Systems/flaps.lua` (linhas 19–20), a função `SetCommand(command, value)` está **completamente vazia** (`function SetCommand(command,value) end`).
  - Por isso, os comandos de HOTAS/teclado (`72`, `145`, `146`) chegam na `A29B_EFM.dll` e movimentam os flaps nas asas (`arg 9/10`), mas ninguém atualiza a alavanca do cockpit (`device_commands.flaps` / arg `912`) — e clicar no cockpit também não despacha o comando para o EFM.
- **Plano aprovado:**
  - Implementar `SetCommand` e sincronização em `Cockpit/Scripts/Systems/flaps.lua` nos dois sentidos:
    - HOTAS/teclado (`PlaneFlaps`, `PlaneFlapsOn`, `PlaneFlapsOff`) → move a alavanca do cockpit (`dev:performClickableAction(device_commands.flaps, ...)`).
    - Clique no cockpit (`device_commands.flaps`) → despacha `PlaneFlapsOn` (`145`) / `PlaneFlapsOff` (`146`) para o EFM (com guarda contra loop recursivo).
- **Status:** `CONCLUÍDO E VALIDADO NO DCS (Issues #5 e #14 fechadas)`

### Item #5 — Painel Frontal (1ª Versão A-29B FAB: 2 CMFDs + BFI + ASI/VSI Standby + UFCP)
- **Especificação confirmada pelo usuário:** Manter fiel à **primeira versão do cockpit do A-29B da FAB** (2 CMFDs + BFI central + ASI/VSI analógicos abaixo do BFI + UFCP + HUD + placa `FAB-5935`; **não** alterar para layout modernizado de 3 telas/WAD).
- **Melhorias visuais anotadas pelo print frontal:**
  1. **Chapa do painel frontal (`A29_frontal_panel.png` / `_RoughMet` / `_nml`):** substituir o cinza liso atual por `FS 36231` (Dark Gull Gray) com micro-textura de pintura aeronáutica, AO sutil ao redor dos CMFDs/BFI/UFCP e leve desgaste operacional nas bordas.
  2. **Botão `SALVO` (canto inferior esquerdo):** melhorar nitidez e contraste das faixas amarelo/preto e da legenda `SALVO`.
  3. **Mostrador VSI (ao lado do ASI, abaixo do BFI):** melhorar contraste/legibilidade diurna das marcações brancas.
  4. **Barras/molduras laterais do glare shield e arco do canopy:** harmonizar o PBR fosco antirreflexo (`FS 37038` / `FS 36231`) com o painel frontal.
- **Status:** `IMPLEMENTADO — AGUARDANDO TESTE NO DCS (Issue #6)`

---

## 3. Guia de Referência Real (Embraer A-29B FAB 1ª Versão — Ref. Fotográfica `FAB-5906`)

Baseado diretamente na foto real do cockpit do **A-29B da FAB (1ª versão, `FAB-5906`)** enviada pelo usuário (prevalece sobre especificações genéricas de outras forças aéreas):

| Área do Cockpit | Referência Real (`FAB-5906`) | Cor Base Alvo (Hex aprox.) | Acabamento PBR (`RoughMet`: R=AO, G=Roughness, B=Metallic) | O que corrigir no Mod |
| :--- | :--- | :--- | :--- | :--- |
| **Arco do Para-Brisa / Canopy (interior)** | **Cinza claro aeronáutico acetinado** com rebites/parafusos sextavados e junta de borracha cinza-escuro nas bordas | `#B4BAC0` (estrutura), `#3A3E42` (borracha) | Acetinado suave (`Roughness 0.50–0.62`, `Metallic 0.15`), rebites e costuras no `_nml` | Suavizar a malha 3D low-poly (Item #1) + adicionar textura com rebites/borracha de vedação |
| **Glare Shield (topo do painel)** | Grafite/preto acetinado com textura fina + saídas de ar redondas laterais | `#2B2E32` | `Roughness 0.58–0.68`, `Metallic 0.08` | Harmonizar tom grafite acetinado com o painel |
| **Painel Frontal e Estrutura dos Consoles** | **Cinza azulado médio (`FS 36231`)** com parafusos Dzus e sombras reais | `#6F7A86` | Semi-fosco (`Roughness 0.62–0.72`, `Metallic 0.12`), micro-textura + AO ao redor dos painéis | Substituir o cinza claro chapado/liso atual por `FS 36231` azulado com grão, parafusos e AO |
| **Parede Lateral Direita (Painel de Disjuntores / CBs)** | **Painel completo de Circuit Breakers:** fileira superior marrom/cobre (`#7A4A24`) + 3 fileiras inferiores preto fosco com disjuntores metálicos redondos e legendas brancas | `#7A4A24` / `#1A1C1E` + CBs `#B8BEC4` | Painel fosco (`Roughness 0.72`) + pinos metálicos (`Metallic 0.75`, `Roughness 0.35`) | No mod atual essa área é um **buraco preto vazio** — adicionar textura/normal/RoughMet detalhada de CBs! |
| **Painéis do Console Direito (`MDP/ECS`, `ELECTRIC`, `ICE PROT`, `INTL LT`)** | Preto fosco anodizado + serigrafia branca nítida + parafusos metálicos | `#1A1C1E` + texto `#E8ECEF` | `Roughness 0.72–0.80`, `Metallic 0.05` | Aumentar resolução, nitidez das legendas, parafusos e textura de superfície |
| **Switches Metálicos e Guardas Vermelhos** | Alavancas em **aço/cromado brilhante**; guardas em **vermelho-escuro tático** | Switch `#C2C8CE`, Guarda `#9E1B1B` | Switch: `Roughness 0.25–0.32`, `Metallic 0.88`; Guarda: `Roughness 0.50`, `Metallic 0.10` | Switches hoje estão cinza fosco; guardas estão vermelho vivo flat |
| **Knobs Rotativos (`ECS TEMP`, `PNL/CSL/CHART BRT`)** | Cinza-claro/off-white com **serrilhado lateral bem marcado e risco preto indicador** | `#C8CDD2` + risco `#181A1C` | `Roughness 0.58–0.68`, `Metallic 0.05`, `_nml` com ranhuras | Knobs hoje estão branco estourado (`#FFFFFF`) sem sombra nem serrilhado |
| **VSI (abaixo do BFI, à direita do ASI)** | Fundo preto fosco com escala e números brancos bem legíveis | `#141618` + marcações `#ECEFF2` | Vidro com leve reflexo | Melhorar contraste/legibilidade diurna |
| **Piso e Assento Martin-Baker Mk.10LCX** | Piso cinza azulado com desgaste metálico; assento preto fosco com faixas amarelo/preto nítidas | Piso `#5A636D`, Assento `#1C1E20` / `#DDA818` | Piso com riscos metálicos; assento fosco + tecido | Remover aspecto borrado/pixelado de baixa resolução |

---

## 4. Diário de Execução 3D e Texturas

### Execução #1 — Suavização Cirúrgica do Arco do Canopy, Para-Brisa e Vidro (Issue #2)
- **Data:** 2026-12-18
- **Status:** `TESTADO, FALHOU E REVERTIDO`
- **Backup criado:** `Cockpit/Shape/Cockpit_A-29B.EDM.bak` (original intocado de `6.649.790 bytes`).
- **Malhas suavizadas via Blender 4.5 headless (Catmull-Clark nível 2 + *smart edge crease* em quinas estruturais > 48° + *Edge Split* em 42° + recálculo de normais suaves e tangentes/binormais MikkTSpace):**
  - `[38] Front glass` (`9f`, vidro do para-brisa): `44 V / 42 T` → **`514 V / 848 T`** (`itype 0 → 1`)
  - `[39] External` (`15f`, moldura do para-brisa + borda do cockpit): `665 V / 646 T` → **`9.123 V / 11.328 T`**
  - `[41] BX_LOD_100` (`15f`, moldura móvel do canopy / arco superior): `1.125 V / 1.098 T` → **`14.631 V / 19.040 T`**
  - `[42] BY_LOD_100` (`9f`, vidro do canopy): `486 V / 596 T` → **`5.837 V / 10.320 T`**
- **Verificações de integridade do `Cockpit/Shape/Cockpit_A-29B.EDM` (`8.412.236 bytes`):**
  - `59/59` RenderNodes lidos até o EOF exato (`diff = 0`, total `147.250` triângulos).
  - Prefixo (`0..266.434 bytes`: RootNode, materiais, hierarquia, connectors, animações, nós `0..37`) e cauda (`6.242.096 bytes`: nós `43..58`, todo o painel/botões/CMFDs/UFCP/assento) **100% idênticos bit-a-bit ao original**.
  - `0 NaNs` em todos os vértices; bounding boxes preservadas dentro de ~1–3 mm (garantindo alinhamento dos espelhos e vedação).
- **Resultado observado no DCS (2026-12-18 19:43–19:47):**
  - Tentativa 1 (`19:43`): Crash `ACCESS_VIOLATION` em `CockpitBase.dll` (`ccIndicatorPage::load` / `ceStringPoly::setValue`).
  - Tentativa 2 (`19:47`): Travou em `Spawn Objects` logo após `22:47:10.166` (sem crash dump).
  - **Teste de isolamento aplicado:** Salva a versão suavizada em `Cockpit_A-29B.EDM.smoothed` e restaurado temporariamente `Cockpit_A-29B.EDM.bak` → `Cockpit_A-29B.EDM` (mantendo `bin/A29B_EFM.dll` da `649e826` ativa).
- **Resultado do isolamento (2026-12-18 21:06):**
  - **CONFIRMADO:** Com `Cockpit_A-29B.EDM` original restaurado + `bin/A29B_EFM.dll` (`649e826`), o DCS **abriu o cockpit em ~0,4 segundos sem travar nem crashar!**
  - **Suspeita não confirmada (não isolada):** O patch binário mudou duas variáveis juntas (troca de `Front glass` `itype 0 -> 1` e expansão para `19.040` tris), e os mesmos sintomas de travamento/crash em `Spawn Objects` voltaram a ocorrer de forma intermitente depois (ver Execução #4 e Issue #15). A restrição de não alterar `itype` é mantida apenas por precaução.
  - **Regra permanente registrada em `AGENTS.md`:** Nunca publicar `.EDM` editado binariamente sem validar antes no `ModelViewer2.exe` e testar em voo no DCS.
  - **Decisão:** Mantido `Cockpit_A-29B.EDM` original estável; atualizada a Release `v0.8.2-efm` no GitHub sem o `.EDM` bugado.

### Execução #2 — Suavização Controlada Nível 1 (Sem Alterar `itype`, Validada no `ModelViewer2`) — Issue #2
- **Data:** 2026-12-18
- **Status:** `APROVADO EM VOO NO DCS (Issue #2 concluída)`
- **O que mudou em relação à Execução #1:**
  - `[38] Front glass` mantido **100% intocado** (`itype = 0` preservado — sem conversão `uint8 -> uint16`).
  - Aplicado **Catmull-Clark Nível 1** (4x mais suave, mantendo `itype = 1` inalterado em todas as 3 malhas):
    - `[39] External`: `646` → **`2.832` triângulos** (`3.163 V`)
    - `[41] BX_LOD_100` (arco do canopy): `1.098` → **`4.760` triângulos** (`4.924 V`)
    - `[42] BY_LOD_100` (vidro do canopy): `596` → **`2.580` triângulos** (`1.642 V`)
  - Tamanho final: `7.116.218 bytes` (`59/59` RenderNodes até EOF exato, prefixo `0..node38` e cauda `43..58` 100% idênticos bit-a-bit).
- **Pré-validação no `ModelViewer2.exe`:** Carregou limpo (15s ativo, zero crash, zero erros de `NGModel`/`EDM` em `model_viewer2.log`).
- **Resultado no DCS (2026-12-18 21:23):** **FUNCIONOU!** Carregou liso no DCS 2.9 sem travar em `Spawn Objects` (mantendo `Front glass` intocado e Nível 1 por precaução; a hipótese de `itype` como causa isolada segue não confirmada — ver Issue #17 e #15).

### Execução #3 — Correção das Animações e Sincronização de Gear (Issue #4) e Flap (Issue #5)
- **Data:** 2026-12-18
- **Status:** `VALIDADO NO DCS (Issues #4 e #5 fechadas; sincronia EFM concluída na #14)`
- **Issue #4 (Trem de Pouso — `Cockpit/Scripts/device_init.lua` + `Cockpit/Scripts/Systems/gear.lua`):**
  - Reativado `creators[devices.GEAR]` em `device_init.lua` (linha 29) apontando para `Systems/gear.lua`.
  - Implementada sincronização bidirecional (com guarda `syncing` anti-loop) entre clique na alavanca 3D (`PNT_821`, arg `821`), atalhos de teclado/HOTAS (`G`, `PlaneGearUp`, `PlaneGearDown`), alavanca de emergência (`LndGearEmer`) e o EFM (`A29B_EFM.dll`).
  - Ativadas as 4 luzes do painel do trem (`GEAR_NOSE_LIGHT`, `GEAR_LEFT_LIGHT`, `GEAR_RIGHT_LIGHT` verdes quando travado embaixo `> 0.95`; `GEAR_HANDLE_LIGHT` vermelha em trânsito `0.05..0.95`), respeitando barra elétrica (`get_elec_main_bar_ok()`) e `PANEL_ALARM_TEST`.
- **Issue #5 (Flaps — `Cockpit/Scripts/Systems/flaps.lua`):**
  - Implementado `SetCommand` com sincronização bidirecional (com guarda `syncing` anti-loop):
    - Clique na alavanca 3D (`PNT_912`, arg `912`) → despacha `PlaneFlapsOn` (`145`) / `PlaneFlapsOff` (`146`) para o EFM (baixa/sobe os flaps nas asas).
    - Comando HOTAS/teclado (`PlaneFlaps`, `PlaneFlapsOn`, `PlaneFlapsOff`, `Hotas`) → movimenta a alavanca 3D no cockpit (`device_commands.flaps`).
- **Resultado no DCS:** Aprovado pelo usuário (alavancas de Gear e Flaps + 4 luzes do Gear funcionando perfeitamente; Issues #4 e #5 fechadas).

### Execução #4 — Eliminação dos 1.123 Erros `COCKPITBASE` (`ceStringSLine` vs `ceTexPolyFont`) — Issue #9
- **Data:** 2026-12-18
- **Status:** `VALIDADO NO DCS (Issue #9 fechada; travamento intermitente em Spawn Objects segue em investigação na #15)`
- **Problema encontrado via `dcs.log`:**
  - Em `Cockpit/Scripts/Indicator/Indicator_defs.lua:142` e `Cockpit/Scripts/HUD/symbology_defs.lua:240`, a função `addStrokeText` criava elementos `CreateElement "ceStringSLine"` mesmo quando a fonte era `ceTexPolyFont` (`font_CMFD`, `a29b_font_hud`, `font_Arial`), e não `ceSLineFont` (apenas `font_stroke_HUD` / `font_stroke_HUD_R` são `ceSLineFont`).
  - Isso gerava **1.123 erros consecutivos `ERROR COCKPITBASE: ceStringSLine element ... unexpected font type`** em 4 threads paralelas do DCS 2.9 MT.
- **Correção aplicada:**
  - `Indicator_defs.lua` e `HUD/symbology_defs.lua` agora usam `"ceStringSLine"` somente quando a fonte contém `"stroke"` (`font_stroke_HUD*`) e `"ceStringPoly"` para todas as fontes `ceTexPolyFont`, eliminando todos os 1.123 erros no log.
- **Resultado no DCS:** Validado no DCS 2.9 — `dcs.log` caiu de 1.123 para **0 erros `ceStringSLine`**. O travamento intermitente em `Spawn Objects` voltou a ocorrer mesmo com 0 erros de fonte, portanto segue em investigação separada na **Issue #15**.

### Execução #5 — Correção das Luzes Externas (`Cockpit/Scripts/Systems/extlights.lua` + `Shapes/a-29b.EDM` — Issue #10)
- **Data:** 2026-12-18
- **Status:** `PARCIALMENTE VALIDADO NO DCS (Issue #10 aberta — Beacon/Strobe/Formation OK; Landing/Taxi/Nav ainda escuros de dia)`
- **Problemas reportados:**
  1. Inicialmente apenas o `BEACON` funcionava; após a 1ª correção em `extlights.lua` (commit `41f7350`), os fachos de luz passaram a aparecer no chão, porém **as lâmpadas no modelo 3D da aeronave continuavam apagadas** (apenas o Beacon acendia).
- **Causa raiz real descoberta via inspeção binária de `Shapes/a-29b.EDM`:**
  1. **Mapeamento exato dos 8 materiais emissivos (`selfIlluminationValue`) e 11 `LIGHT_NODES` em `Shapes/a-29b.EDM`:**
     - `arg 49` = **Navigation** (`Object130` verde dir., `Object129` vermelha esq., `navlightL`/`Spot006`/`Spot007`/`navlightL001`)
     - `arg 51` = **Landing** (`Object126` branca, `Spot001`/`Spot002`)
     - `arg 83` = **Strobe** (`Object128` branca) — **bug anterior:** `extlights.lua` enviava Strobe para `arg 192` e Formation para `arg 83`, desconectando o Strobe!
     - `arg 88` = **Formation** (`AB_LOD_001` faixas verdes)
     - `arg 200` = **Beacon** (`Sphere001` vermelha, `Spot008`/`Spot009`)
     - `arg 208` = **Taxi** (`AZ_LOD_001` branca no trem, `Spot003`/`Spot004`)
     - `arg 209` = **Search** (`Object127` branca, `Spot005`)
  2. **Por que apenas o Beacon parecia aceso no 3D durante o dia:** todos os 8 materiais `self_illum_material` / `additive_self_illum_material` tinham `selfIlluminationValue` limitado a **`1.0`**. No renderizador HDR/PBR do DCS 2.9 sob luz solar direta, emissivo `1.0` fica mais escuro que a fuselagem iluminada pelo sol (sem bloom/brilho visível). Apenas o Beacon parecia aceso porque `Spot008`/`Spot009` (`Dist=2.13`) iluminam a fuselagem em vermelho ao redor da lâmpada.
- **Correções aplicadas:**
  1. `Cockpit/Scripts/Systems/extlights.lua`: alinhado 100% aos 7 argumentos reais do `Shapes/a-29b.EDM` (`49` Nav, `51` Landing, **`83` Strobe**, **`88` Formation**, `200` Beacon, `208` Taxi com `AUTO` no solo `WOW > 0`, `209` Search).
  2. `Shapes/a-29b.EDM` (backup preservado em `Shapes/a-29b.EDM.bak`, tamanho idêntico `5.549.673` bytes — patch in-place apenas nos 8 floats `selfIlluminationValue` de pico): elevado o pico emissivo HDR para visibilidade diurna no DCS 2.9 (`Nav 49 -> 12.0`, `Strobe 83 -> 25.0`, `Beacon 200 -> 6.0`, `Search 209 -> 25.0`, `Landing 51 -> 25.0`, `Taxi 208 -> 20.0`, `Formation 88 -> 8.0`). Validado no `ModelViewer2.exe` com 0 erros de EDM.
- **Resultado no DCS:** **Beacon, Strobe e Formation** agora acendem visivelmente no modelo 3D. **Landing, Taxi e Nav** iluminam o chão, mas as lâmpadas 3D ainda aparecem escuras de dia (Issue #10 mantida aberta para correção).

### Pendência Registrada — Pedais do Cockpit sem Animação 3D (Issue #18)
- **Data:** 2026-12-18
- **Status:** `CONCLUÍDO E VALIDADO NO DCS (Issues #18 e #19 fechadas no commit bd22eb5 / v0.8.4)`
- **Problema:** Os pedais de leme (rudder) e freios no cockpit 3D (`Cockpit_A-29B.EDM`, nó `Pedals`) não se movimentam quando acionados.
- **Pistas iniciais:** `mainpanel_init.lua` usa `arg 4` (`base_gauge_RudderPosition`, `input = {-100, 100}`), `arg 5` (`LEFT_BRAKE_PEDAL`) e `arg 6` (`RIGHT_BRAKE_PEDAL`). Pendente investigar os argumentos exatos de animação do nó `Pedals` em `Cockpit_A-29B.EDM` e a alimentação pela `A29B_EFM.dll`/Lua.

### Execução — Texturas internas do cockpit, pacote v1 (Issue #3)
- **Data:** 2026-12-18
- **Status:** `APROVADO NO DCS PELO USUÁRIO (2026-12-18)` (para desfazer: `Dev/cockpit_texturas_v1/reverter.ps1`, com o DCS fechado; originais em `backup/`, conferidos contra o git)
- **Onde está:** `Dev/cockpit_texturas_v1/` (pasta ignorada pelo git): `novo/`, `instalar.ps1`, `reverter.ps1`, `fontes/` (scripts que geram tudo) e `antes_depois.png`.
- **Descoberta:** banco, cintos, piso, paredes, tampos dos consoles, trilho e `SALVO` usam **um único atlas**, `Textures/a29b_02.dds` (origem: mod de FSX de 2008). A moldura interna do canopy usa uma área própria de `Textures/a29b_01.dds`.
- **O que muda:**
  - `a29b_02.dds`: repintado em 8192x8192 DXT1. O alfa foi descartado porque todos os materiais que usam essa textura têm `BLENDING = 0`.
  - `a29b_02_RoughMet.dds`: novo. O material não o referencia; espera-se que o DCS o carregue pelo nome, como nas demais texturas do mod. **Não confirmado.**
  - `a29b_01.dds`: só a moldura interna do canopy; a pintura externa não foi tocada.
  - `Cockpit_A-29B.EDM`: 96 bytes, só as coordenadas UV de 12 vértices (nó 56 da leitura, triângulos 345 a 348). O "buraco preto" da parede direita agora mostra o painel de disjuntores. Tamanho, `itype` e contagens idênticos.
- **Validação:** prévia no Blender e EDM aberto 14 s no `ModelViewer2.exe` sem erro de modelo. **Ainda não testado no DCS.**
- **Limites:** as legendas dos disjuntores são ilustrativas, não copiadas do avião real. Banco e cintos continuam com a malha original. Painéis pretos, botões, guardas vermelhas, manche e manete não foram alterados.
- **Também afeta:** o cockpit visto de fora e o assento traseiro, que usam o mesmo atlas.

### Execução — Moldura do canopy v2: rebites 3D e juntas finas (Issue #3)
- **Data:** 2026-12-18
- **Status:** `APROVADO NO DCS PELO USUÁRIO (2026-12-18): carregou; rebites 3D "ficou ótimo", pede um pouco mais de relevo` (para desfazer: `voltar_para_v1.ps1`, com o DCS fechado)
- **Resultado da v1 no DCS (usuário):** carregou e "melhorou muito". Pontos negativos: rebites pintados estranhos e linhas pretas com "cara de desenho animado".
- **Causas:** o UV da moldura é esticado, então rebite pintado vira losango. A borracha foi pintada larga em toda borda da ilha de UV, inclusive na linha de simetria (x=0), onde não há junta: daí a mancha preta no topo do arco.
- **Onde está:** `Dev/cockpit_texturas_v2/` (ignorada pelo git): `instalar.ps1` (exige a v1 instalada), `voltar_para_v1.ps1`, `novo/`, `fontes/`, `previa.png`.
- **O que muda:**
  - `Textures/a29b_01.dds`: sem rebites pintados; junta fina só nas bordas reais; faixa clara da espessura da moldura repintada. Alteração restrita a x 822-3102, y 93-743.
  - `Cockpit_A-29B.EDM`: 301 rebites em geometria (40 tris cada, cerca de 11 mm com o rebaixo), só da altura do piloto para a frente (y > -0,5). Malha 40 `External`: 2.832 → 7.352 tris; malha 42 `BX_LOD_100`: 4.760 → 12.280 tris. `itype = 1` mantido, demais malhas idênticas byte a byte. Arquivo: 7.116.218 → 7.784.438 bytes.
- **Validação:** `ModelViewer2.exe` carregou e ficou 21 s ativo, sem erro de modelo; instalar e voltar testados em cópia. **Não testado no DCS.** Atenção a `Spawn Objects`: a malha 42 fica abaixo dos 19.040 tris da Execução #1, mas acima da #2.

### Execução — Cockpit v3: disjuntores 3D, aba do glareshield, peças arredondadas (Issue #3)
- **Data:** 2026-12-19
- **Status:** `APROVADO SÓ NO VISUAL, PELA PRÉVIA DO BLENDER (2026-12-19): "ficou ótimo os circuit breakers"`. **Correção:** a v3 nunca foi carregada sozinha no DCS; o último carregamento anterior foi com a v2 (23:44 a 23:53) (para desfazer: `Dev/cockpit_texturas_v3/voltar_para_v2.ps1`, com o DCS fechado; a v2 aprovada é o commit `9b07dd8`)
- **Pedido do usuário:** painel de disjuntores em 3D, rebites com mais relevo, aba preta até o pino como no avião real e peças menos quadradas.
- **O que muda:**
  - **Painel de disjuntores (malha 56):** 4 réguas, 42 disjuntores (11+11+12+8) com porca, bucha e botão numerado, e 6 tampas cegas, sobre chapa inclinada com a parede. O "rasgo preto" era um triângulo que faltava na malha original. Legendas e amperagens são ilustrativas.
  - **Aba do glareshield direito (malha 55, pai 3):** extensão curva até o pino, com parafuso. No lado esquerdo não foi feita: taparia o botão `SALVO`, e a foto não mostra essa aba lá.
  - **Saída de ar direita:** refeita redonda, com aletas.
  - **85 partes** das malhas 56 e 59 com quinas chanfradas e lados suavizados. As da região traseira (y < -0,15) ficaram como estavam.
  - **Rebites da moldura (malhas 40 e 42):** 12 lados, 3,6 mm de altura (antes 2,2 mm).
  - `a29b_02.dds` e `a29b_02_RoughMet.dds`: réguas, tampas e amostras de material no bloco livre x 1516-1984, y 1159-1480 (escala 2048).
- **Triângulos:** 40: 7.352 → 9.612; 42: 12.280 → 16.040; 55: 6.589 → 8.637; 56: 4.772 → 30.886; 59: 3.040 → 11.278. Todas abaixo de 65.535 vértices, `itype = 1` mantido, demais malhas idênticas. EDM: 7.784.438 → 9.094.958 bytes.
- **Descobertas sobre o EDM:**
  - Os nós (962) são lidos por `fontes/nodes.py` e posicionados por `fontes/world.py`; `cockpit_v3.blend` traz o cockpit completo, só para visualização.
  - O 4º float do vértice é o índice do pai na lista do RenderNode. Um triângulo nunca mistura pais: arredondar por peça **e por pai**.
  - `CHART _LIGHT_L` (malha 56, pai 0) é espelhado (determinante -1): as normais precisam ser opostas ao sentido dos triângulos.
- **Validação:** 0 normais invertidas novas, 0 triângulos degenerados; `ModelViewer2.exe` carregou e ficou 24 s ativo sem erro de modelo; instalar e voltar testados em cópia. **Não testado no DCS** (observar `Spawn Objects` e FPS).
- **Pendente:** paredes e consoles grandes ainda têm quinas retas; laterais do banco só foram chanfradas, com a textura antiga.

### Execution — Cockpit v4: metal switches, worn plates, glareshield tabs and compact HUD (Issues #3 and #11)
- **Date:** 2026-12-19
- **Status:** `v4.1 APPROVED BY THE USER IN DCS, RELEASED IN v0.8.3 — INTERMITTENT FREEZE STILL OPEN (Issue #15)` (local rollback: `Dev/cockpit_texturas_v4/voltar_para_v3.ps1`, with DCS closed)
- **User request:** metal switches and bases keeping their sizes, worn black plates, screws like the reference photo, better red guards, left tab held by a screw, one-piece right tab and a more compact HUD.
- **What changed:**
  - **Switches (mesh 44):** 39 chrome levers in two sizes, with washer, hex nut and threaded collar. Pivot, tilt and animated node of each one were kept.
  - **White knobs (meshes 48, 49 and 56):** fluted, with skirt and black mark.
  - **Guards (mesh 45) and black parts (mesh 47):** guards bevelled in Blender. Meshes 44, 45 and 47 now use the `a29b_02` material (vertex stride from 7 to 9 floats, with UV).
  - **Screws (mostly mesh 59):** 31 Phillips screws replace the originals, plus illustrative recessed black screws on free plate areas.
  - **Tabs (mesh 55, parent 3):** the cover rim was cut and the tab grows from the cut, with no joint. The left one is new and ends on top of the `SALVO` box without covering the button. This corrects the v3 note saying it did not exist.
  - **Plates:** new 4096 px textures, loose in `Textures/`: `a29b_console_instrum_v4` and `a29b_front_instrum_v4`, plus `_RoughMet`. The names have the same length as the old ones and were replaced in the EDM string table; `_nml` and `_lm` still come from the zip.
  - **HUD (`HUD_GRID.lua`):** tapes, side texts and roll scale at 80% (`HUD_K = 0.8`); long horizon line from 70 to 56. FPM, pitch ladder spacing, CCIP/CCRP and pipers stay 1:1.
- **Triangles (v4.1):** total 170,393 → 205,652; largest mesh (56) 31,806. `itype` unchanged, the other 51 meshes are byte-identical. EDM: 9,094,958 → 10,338,872 bytes.
- **Finding:** the white and red gear pins looked like spikes only in the Blender preview, because `world.py` was missing `R(q2)^T` after the scale. The in-game model was always right.
- **Validation:** normals, degenerate triangles and parents checked; loads in `ModelViewer2.exe`; HUD simulated offline with no Lua errors, from -122/+114 to -90/+91 mrad. FPS was not measured.
- **Pending:** throttle (waiting for a reference photo).
- **Resolved in `v0.8.6` (commit `880095c`, confirmed by the user in DCS, Issue #20). Original report, 2026-12-19:** the `PROP` switch (ICE PROT panel) still looks like the old flat grey plastic. It has the new shape, but it stayed in mesh 46 (`chrome_material`, no texture, stride 7; nodes `Base032` and `Chave 2 Posições019`), while the other 38 switches use the textured `a29b_02` material in mesh 44. Do not list its nodes in both meshes.
- **Pending (reported by the user in DCS, 2026-12-19, Issue #21):** the HUD symbology is not centered in the glass (about 4 mrad to the right and too high) and the heading box is cut in half at the top. Its center is at +66 mrad in `HUD_GRID.lua`; it needs to go down at least 6 mrad. Check the default view first, and keep conformal symbols untouched.

### Execution — `Spawn Objects` freeze during the v4 tests (Issue #15)
- **Date:** 2026-12-19
- **Status:** `INTERMITTENT FREEZE — CAUSE STILL UNKNOWN`
- **Timeline:** v4.0 froze at 00:44:28. v4.1 froze at 00:51:14 and **loaded at 00:54:36 with the very same files** (compared byte by byte). The user then loaded it again at 00:56.
- **Where it stops:** between the `Base ILS localizer receiver` log line and the clickable points (`Wrong connector name PNT_861`), a window of about 0.2 s. No crash dump.
- **Compared with the previous cases:**
  - No `ceStringSLine ... unexpected font type` errors in `dcs.log`. The fix from Execution #4 still holds, but it did **not** eliminate the freeze.
  - Windows recorded the same signature (`AppHangB1`, P4 = `e05f`) as the freezes of 2026-12-18 at 19:45, 19:48 and 21:28. This suggests a similar stop point; it does not prove the same cause.
- **Hypotheses that do not explain it on their own:**
  1. Six animated nodes listed in two meshes at once (v4.0 only). Removed in v4.1, which still froze. Keep avoiding it: the original has none.
  2. Heavy meshes (v4.0: 55,026 triangles in mesh 44). Reduced in v4.1, which still froze.
  3. Compact HUD: it only changes numbers in the same 418 elements, and it has loaded fine.
- **Not known:** whether v3/v4 made the freeze more frequent. v3 was never loaded on its own in DCS; there are too few samples.
- **Next step:** a local watcher (`Dev/cockpit_texturas_v4/fontes/vigia2.py`, read-only) saves the stack of every thread if DCS stops at that point. When it freezes, keep DCS open for about 40 s.

---

### Execution — Pylon 3 / FLIR Mutual Exclusion & External Lights PBR Upgrade (Issues #8, #10)
- **Date:** 2026-12-19
- **Files modified:** `A-29B.lua`
- **Changes:**
  1. **Pylon 3 vs. FLIR Mutual Exclusion (#8):** Applied official DCS `forbidden` tables symmetrically between `pylon(3)` (all bombs + `{A-29B TANK}`) and `pylon(6)` (`{FLIR-STAR-SAFIRE}`). Equipping FLIR prevents centerline stores on Pylon 3 and vice-versa, eliminating 3D clipping in the Mission Editor and Rearm/Refuel UI.
  2. **External 3D Light Bulbs in Daylight (#10):** Upgraded `lights_data` in `A-29B.lua` with DCS 2.9 `spotlight` and `omnilight` entries using `lamp_prototypes.*` bound to the existing `Shapes/a-29b.EDM` connectors:
     - `WOLALIGHT_LANDING_LIGHTS` (`arg 51`): `LeftLandingLinght`, `RightLandingLinght` (`LFS_P_27_450`)
     - `WOLALIGHT_TAXI_LIGHTS` (`arg 208`): `MAIN_SPOT_PTR_01`, `MAIN_SPOT_PTR_02` (`LFS_R_27_250`, `movable = true`)
     - `WOLALIGHT_NAVLIGHTS` (`arg 49`): `RED_NAV_L` (`ANO_3_Kr`), `GREEN_NAV_R` (`ANO_3_Zl`), `luznavegacao brancaL` / `luznavegacaobrancaR` (`ANO_3_Bl`)
     - `WOLALIGHT_AUX_LIGHTS` (`arg 209`): `searchlight` (`LFS_P_27_450`)
- **Status:** Ready for in-sim verification in DCS 2.9.

---

### Execution — Missing Clickable Connectors, HUD Heading Box Clipping, and Daylight Headlamp HDR Boost (Issues #16, #21, #11, #10, #17)
- **Date:** 2026-12-19
- **Files modified:**
  - `AGENTS.md`, `COCKPIT_3D_TEXTURES.md` (#17)
  - `Cockpit/Scripts/clickabledata.lua`, `Input/A-29B/keyboard/default.lua`, `Input/A-29B/joystick/default.lua` (#16)
  - `Cockpit/Scripts/HUD/Indicator/HUD_GRID.lua` (#21, #11)
  - `Shapes/a-29b.EDM` (#10)
- **Changes:**
  1. **Docs & `itype` Rule Cleanup (#17):** Updated outdated statuses in `COCKPIT_3D_TEXTURES.md` (Executions #1–#5 and backlog items #3/#4) and marked the `itype` `uint8 -> uint16` rule in `AGENTS.md` as an unconfirmed precaution.
  2. **Missing Connectors `PNT_851` & `PNT_861` (#16):** Confirmed neither connector exists in `Cockpit_A-29B.EDM`. Commented out both broken clickable elements in `clickabledata.lua` (eliminating both `ERROR COCKPITBASE` lines in `dcs.log`) and added a working **Landing Gear Emergency Down** binding (`LCtrl + LShift + G` on keyboard + bindable on HOTAS/joystick) wired to `devices.GEAR` / `device_commands.LndGearEmer`.
  3. **HUD Heading Box & Scale Clipping (#21, #11):** Lowered `HUD_Hdg_origin` from `{0, 95}` to `{0, 78}` (heading box center moves from `+66 mrad` right on the top glass cut line down to `+52.4 mrad`, ~9 mrad clean margin below the top edge), lowered `HUD_HdgScale_origin` from `{0, 97}` to `{0, 72}`, and shortened `HUD_HeadingScaleIndex` from `10` to `7`. All conformal symbols (FPM, pitch ladder, CCIP/CCRP, target designators) remain 1:1 untouched.
  4. **Daylight 3D Headlamp & Nav Bulb Visibility (#10):** Diagnosed why Landing (`arg 51`) and Taxi (`arg 208`) bulbs stayed dark while Strobe (`arg 83`) glowed: their UV region on `a29b_01.dds` is mid-grey (`RGB ~142`, linear `0.27`), and Landing sits behind `a29b_glass`, so `selfIlluminationValue = 20–25` stayed below DCS 2.9 daylight HDR luminance. Patched 5 `selfIlluminationValue` peak floats in-place in `Shapes/a-29b.EDM` (exact same file size `5,549,673` bytes): Landing `25 -> 180`, Taxi `20 -> 160`, Search `25 -> 160`, Nav Green `12 -> 45`, Nav Red `12 -> 40`. Validated in `ModelViewer2.exe` (10s clean, 0 errors).
- **Status:** Verified in DCS 2.9: **#11, #16, #17, #21 closed**. For **#10**, close-up screenshots confirmed the Landing bulb turns on at `180.0` but still lacked daytime HDR bloom (Nav and Strobe were also dim). Applied a second in-place HDR boost to `Shapes/a-29b.EDM` (exact same size `5,549,673` bytes): Landing/Taxi/Search `-> 1200.0`, Strobe `25 -> 600.0`, Nav Green/Red `-> 250.0`. Validated in `ModelViewer2.exe` (8s, 0 errors); awaiting DCS verification.

---

### Execution — Front Panel FS 36231 Paint, Glareshield PBR & High-Contrast VSI Dial (Issue #6)
- **Date:** 2026-12-19
- **Files modified:**
  - `Cockpit/Textures/A29_frontal_panel.png` & `Cockpit/Textures/A29_frontal_panel_RoughMet.png`
  - `Cockpit/Textures/A29_instruments.png` & `Cockpit/Textures/A29_instruments_RoughMet.png`
- **Changes (1st-version FAB A-29B `FAB-5906` / `FAB-5935` faithful):**
  1. Replaced the washed-out pale grey front panel paint with authentic **FAB `FS 36231` Dark Gull Gray (`#6F7A86`)**, preserving baked AO gradients and the `FAB-5935` plaque, adding subtle multi-scale aeronautical stipple grain and semi-matte PBR `RoughMet` (`Roughness ~0.66`, `Metallic ~0.12`).
  2. Harmonized the dark glareshield to satin anti-glare graphite (`#2B2E32`, `Roughness ~0.64`, `Metallic ~0.08`).
  3. Upgraded the **VSI dial** (`A29_instruments.png`, center `2243, 1600`) to deep anti-glare matte black (`#141618`, `RoughMet` `Roughness ~0.83`, `Metallic 0.0`) with sharpened, high-contrast crisp white tick marks and digits (`#F4F7FA`) for clear daytime legibility.
- **Status:** Committed and pushed; awaiting in-sim DCS 2.9 verification.

---

### Execution — Root Cause & Definitive Fix for Intermittent `Spawn Objects` Freeze (Issue #15)
- **Date:** 2026-12-19
- **Root cause proven by live 128-thread stack capture (`PID 7568`, two snapshots 1s apart):**
  - **Main thread (`TID 39440`)** blocked forever on `MSVCP140.dll!Cnd_wait` inside `CockpitBase.dll!cockpit::ccIndicator::initPages+0x7c3` (called from `avSimplest.dll` during `create_indicator`).
  - **Worker thread (`TID 24884`)** spinning forever at 100% CPU inside `CockpitBase.dll!cockpit::fictional_value::operator=+0x5ab / +0x5ed` ← `readVectorArray` ← `triggers::compare_parameters` ← `ceSimple::setValue` ← `ccIndicatorPage::load+0x90`.
  - **Mechanism:** In DCS 2.9 MT, `ccIndicator::initPages` loads all `page_subsets` of an indicator **concurrently across worker threads**. `CMFD_init_COMMON.lua` declared **19 parallel `page_subsets`** (all belonging to one `pages[PAGE_ID]`), causing concurrent unsynchronized writes to the shared parameter/trigger container inside `CockpitBase.dll` / `avSimplest.dll` — intermittently corrupting a node pointer into an infinite loop (hang) or crashing with `ACCESS_VIOLATION`.
- **Fix applied (100% Lua, zero C++/EDM risk):**
  - Serialized all indicators into **1 single `page_subset`** each so `ccIndicator::initPages` runs sequentially with 0 parallel worker threads:
    - `CMFD`: `CMFD/Indicator/CMFD_ALL.lua` + `CMFD/CMFD_init_COMMON.lua` (with unique `screen_name = create_guid_string()` in `CMFD_defs.lua` and `osb_txt_m2_` in `CMFD_Menu2.lua` to avoid element name collisions).
    - `HUD`: `HUD/Indicator/HUD_ALL.lua` + `HUD/Indicator/HUD_page_init.lua`.
    - `UFCP`: `UFCP/Indicator/UFCP_ALL.lua` + `UFCP/UFCP_page_init.lua`.
    - `BFI`: `BFI/BFI_ALL.lua` + `BFI/init.lua`.
- **Status:** Ready for repeated-load validation in DCS 2.9 (Issue #15).

---

### Test — Landing/Taxi Lamp Emissive Clamp Bypass (Issue #10)
- **Date:** 2026-12-19
- **Objective:** make the 3D Landing and Taxi lamps look lit in daylight (the beams already light the ground well).
- **Finding (DCS shader sources, `Bazar/shaders`):** all external lamp materials in `Shapes/a-29b.EDM` are opaque (`BLENDING = 0`), so their emissive goes through the G-buffer, where `deferred/GBuffer.hlsl` clamps it to `emissiveValueMax = 0.1`. Raising `selfIlluminationValue` beyond that clamp (as in the `1200.0` patch) adds nothing. The emissive formula (`model/functions/matParams.hlsl`) uses `selfIlluminationColor` and texture alpha (255 here), not texture RGB, so the earlier "mid-grey UV patch" explanation does not hold.
- **Change (in place, same size `5,549,673` bytes, two materials only):**

  | Lamp | Material | `BLENDING` (offset) | `selfIlluminationValue` (offset) |
  |---|---|---|---|
  | Landing (`arg 51`) | `Material #60840` | `0 -> 1` (`0xDC2`) | `1200 -> 50` (`0xF92`) |
  | Taxi (`arg 208`) | `Material #60839` | `0 -> 1` (`0x157E`) | `1200 -> 50` (`0x174E`) |

- **Backup:** `Shapes/a-29b.EDM.pre-blending.bak` (local only, ignored by git).
- **Validation:** loads in `ModelViewer2.exe` with no model or shader errors. Lamp brightness was not checked there.
- **Status:** approved by the user in DCS (Landing and Taxi lamps look good). Keep. Next: same change for Nav, Strobe and Search.

### Test — Same Emissive Fix for Nav, Strobe and Search (Issue #10)
- **Date:** 2026-12-19
- **Objective:** extend the approved Landing/Taxi fix to the other exterior lamps. Beacon and Formation are unchanged.
- **Change (`Shapes/a-29b.EDM`, in place, same size):** `BLENDING 0 -> 1` and `selfIlluminationValue -> 50` on:

  | Lamp | Material | Previous value | Offsets (`BLENDING` / value) |
  |---|---|---|---|
  | Nav green (`arg 49`) | `Material #60845` | `250` | `0x58A` / `0x6FE` |
  | Nav red (`arg 49`) | `Material #60844` | `250` | `0x70A` / `0x87E` |
  | Strobe (`arg 83`) | `Material #60843` | `600` | `0x88A` / `0xA5A` |
  | Search (`arg 209`) | `Material #60841` | `1200` | `0xBE6` / `0xDB6` |

- **Backup:** `Shapes/a-29b.EDM.pre-nav-strobe-search.bak` (local only; holds the approved Landing/Taxi version).
- **Status:** released in `v0.8.6` after the user tested the build in DCS and asked for it to be published. No separate per-lamp feedback was recorded. Next: Beacon and Formation.

---

### Execution — Cockpit v5: recessed floor plates, stick module and boot, pedals (Issue #3)
- **Date:** 2026-12-19
- **Status:** `APPROVED BY THE USER IN DCS` on 2026-12-19 (local rollback: `Dev/cockpit_texturas_v5/voltar_para_v4.ps1`, with DCS closed)
- **User request:** the floor was flat; match the reference photo (stick module, perforated plates set into the floor) and redo the pedals.
- **What changes:**
  - **Floor (mesh 56):** the 8 flat floor triangles forward of y = 0.53 were replaced by a dark sub-floor 19 mm lower, with separate plates on top. Each side plate has 41 real 9.4 mm holes and 10 screws.
  - **Stick module (mesh 56):** raised central box with ribs, screwed frame and a black leather boot.
  - **Stick:** slim light-grey tube with a collar. The moving part of the boot is a dome centred on the stick pivot, so it stays closed at full deflection (20 deg pitch, 15 deg roll).
  - **Pedals (mesh 46):** painted plates with four recessed windows and a worn foot pad. Same animated nodes and arguments (4, 5, 6).
  - **`a29b_02.dds` / `_RoughMet`:** only the unused block x 5824-6848, y 6016-8192 (8192 scale) was repainted; the colour texture is unchanged outside it.
- **EDM structure:** node `STICK` moved from mesh 50 to mesh 46, and mesh 46 went from `chrome_material` (stride 7) to the `a29b_02` material (stride 9). This also gives the `PROP` switch the same metal as the others (pending item from v4). No node is listed in two meshes; `itype` unchanged; the other 57 meshes are identical.
- **Triangles:** 205,652 -> 234,702; mesh 56: 31,806 -> 54,988 (48,717 vertices, limit 65,535).
- **Validation:** normals, winding and node lists checked; stick and brake extremes previewed in Blender with no gaps or contact with the plates; loads in `ModelViewer2.exe` with no model errors; install and rollback scripts tested on a copy.
- **To check in DCS:** `Spawn Objects`, FPS, boot and pedal movement, `PROP` switch, gear pins.

---

### Execution — CMFD screens v6: real glass, LCD backlight, softer symbols (Issue #6)
- **Date:** 2026-12-19
- **Status:** `APPROVED BY THE USER IN DCS, RELEASED IN v0.8.6` (local rollback: `Dev/cockpit_telas_v6/voltar_para_v5.ps1`, with DCS closed)
- **User request:** the CMFDs look flat compared with the C-130J displays.
- **Findings:**
  - The cockpit already has a glass plane about 5 mm in front of each CMFD (meshes 22 and 23), but it used `A29_front_glass`: fully transparent texture, `reflectionValue` 0 and no `_RoughMet`. That material is shared with the HUD, UFCP, standby instruments and clock glass.
  - The page background was pure black. In the user's screenshots the C-130J background reads about 25/255 and ours 2 to 10.
  - The CMFD font already has 88x144 px glyphs and mipmaps; the hard look comes from hard glyph edges.
- **What changes:**
  - **`Cockpit_A-29B.EDM`:** unused material 12 (`Black`) was replaced by `A29_CMFD_glass` (`glass_material`, `specFactor` 0.1, `reflectionValue` 1). Only meshes 22 and 23 use it, with UVs remapped to 0-1. Everything else, including `itype`, is byte-identical.
  - **`Textures/a29b_cmfd_glass.png` and `_RoughMet.png`:** faint grey tint, light smudges, dark seal at the edges, roughness about 0.2.
  - **`FULL_BASE.lua`:** new `cmfd_tex_lcd` background (`a29b_cmfd_lcd.png`) with a bezel shadow. It is a child of `page_root` (off with the display) and follows the brightness knob.
  - **`a29b_font_CMFD.dds`, `a29b_cmfd.png`:** softer edges and a faint halo.
  - **`CMFD/materials.lua`:** less saturated green, red, yellow, cyan, magenta, sky and ground.
  - **`CMFD_defs.lua`, `Indicator_defs.lua`:** CMFD strokes 15% thicker and 30% softer, and 1 px `lines` drawn as thin quads. HUD and UFCP keep their values.
- **Issue #15 rule kept:** still one sequential `page_subset`; no `ceStringSLine` added.
- **Validation:** all CMFD pages run offline in the DCS `lua.dll` with no errors, and an element-by-element diff shows only the intended changes; the EDM loads in `ModelViewer2.exe`; install and rollback scripts tested on a copy.
- **To check in DCS:** `Spawn Objects`, legibility in direct sun and at night, brightness knob, display off, FLIR page, stroke width.


### Execution — Cockpit v7: new stick grip, pedal linkage and open pedal windows (Issue #3)

- **Goal:** replace the old low-poly grip and give the pedals visible machinery. Everything in v7 was modelled from scratch **by Pipo**. The v7 grip was later replaced, see v8.
- **References:** real cockpit photos supplied by the user for the grip. No photo of the area behind the pedals is available, so the linkage is plausible, not an exact copy.
- **Grip (`Cockpit_A-29B.EDM`, nodes 52-89):** asymmetric head with a raised hood on the left and top, recessed face, neck on the right side, twisted and leaning handle with finger grooves, thumb shelf, side paddle and metal base ring. The 4-way hat, red button, ribbed oblong button, ringed trim hat, stepped thumb button, trigger and front buttons stay on their original animated nodes, so arguments and `PNT_*` click points are unchanged.
- **Pedals (nodes 38-41 and `Cockpit Base`):** the four windows of each pedal are now real openings. Behind them: carriage on floor rails, axle, side arms, brake cylinder with hoses, and a rudder rod sliding in a fixed guide tube. Only the existing rudder (args 4) and brake (args 5, 6) animations are used. The brake rod is an arc centred on the pedal pivot, so it stays inside the cylinder over the full 20 degrees (max 2.5 mm off axis).
- **Meshes:** mesh 46 `7,032 -> 59,125` verts, mesh 56 `48,717 -> 57,861`, mesh 50 `17,245 -> 10,649` (grip moved to material `a29b_02.bmp`). Limit is 65,535 per mesh; `itype` untouched.
- **Textures:** colour, edge wear and AO baked into three free areas of `a29b_02.dds` / `a29b_02_RoughMet.dds` (px 6792,4024 1368x568; 6864,5960 720x680; 4832,5752 552x1688). Only those DXT1 blocks changed.
- **Finding (atlas use):** `a29b_02` is shared with `Shapes/a-29b.EDM` and `A-29B CANOPY.EDM`. Before painting, check the UVs of all three files **and** that `a29b_02_lm` is dark there, otherwise parts glow with the panel lights. The v5 floor area was re-checked: no external use.
- **Checks:** node list unchanged, untouched meshes identical, stick, rudder and brake extremes previewed without gaps, EDM opens in `ModelViewer2.exe`, install and rollback rehearsed on a copy.
- **Rollback:** `Dev/cockpit_stick_pedais_v7/voltar_para_v6.ps1` (local, git-ignored).
- **Result in DCS:** pedals, linkage and open windows **approved**; grip **rejected** by the user.

### Execution — Cockpit v8: supplied stick grip (Issue #3)

- **Goal:** replace the rejected v7 grip with the one from the reference model supplied by the user. Approved pedals and linkage are unchanged.
- **Source and credit:** grip body and buttons come from `f5m.blend` (parts `RenderNode_46.026`, `34.009`-`34.012`, `66.005`-`66.009`), supplied to the user by a person who states it is their own work. **The author prefers to stay anonymous and authorized its distribution in this mod (both confirmed by the user on 2026-12-19).** Nothing else from that file was used. Its stick base and pedals point to DCS JF-17 module textures; the supplier states that the pedals were modelled by their own team. Our pedals and linkage (v7) were modelled from scratch by Pipo. *Correction (2026-12-19): an earlier version of this note also listed the stick boot as using JF-17 textures; it does not.*
- **Adaptation by Pipo:** placed on our tube (node 51), vertices welded, black neck and metal ring added, colours and wear baked into our atlas. The source textures were not supplied.
- **Button colours (from real cockpit photos):** light grey 4-way hat, ribbed button and front buttons; red button; off-white thumb button; black trim hat. The trigger is red and is not visible in the photos.
- **Animations:** pivots and axes of nodes 53, 59, 62, 64, 67, 70, 73 and 83 moved to the new button positions; arguments unchanged. Nodes 52, 56, 57, 58, 63, 76, 77, 82, 86, 88 and 89 remain in the file without geometry, so the small side paddle is no longer shown.
- **Meshes:** mesh 46 `59,125 -> 47,021` verts (limit 65,535); `itype` untouched.
- **Checks:** button travel 1-4 mm, stick corners previewed without gaps, EDM opened in `ModelViewer2.exe`, install and rollback rehearsed on a copy.
- **Rollback:** `Dev/cockpit_stick_ref_v8/voltar_para_v7.ps1` (local, git-ignored).
- **Result in DCS:** approved by the user, released in `v0.8.7`.

### Execution — Pitch-black shaded side on liveries (a29b_01 RoughMet)
- **Date:** 2026-12-19
- **Status:** `APPROVED IN DCS BY THE USER (2026-12-19)` on the EDA livery, external and cockpit views. The other liveries were not reported.
- **Problem:** with the sun from the side, every shaded surface using material `a29b_01.bmp` (fuselage, fin, inner canopy frame) went fully black, even its white and yellow paint.
- **Change (made with Gemini):** `Liveries/A-29B/EDA/a29b_01_Roughmet.dds`, `Liveries/A-29B/USAFAFSOC/a29b_RoughMet.dds` and `Textures/a29b_01_RoughMet.dds` re-encoded as 2048 px DXT5. EDA mean values: AO (R) 248 -> 255, roughness (G) 50 -> 129, metallic (B) 14 -> 8.
- **Cause (not isolated):** the EDA AO was already high, so low AO does not explain it. The original EDA file was uncompressed 32-bit without an alpha mask; DCS may misread that format. The roughness change is the other candidate.
- **Ruled out:** normals and tangents of the main meshes using this material are valid in both EDMs. `a29b_01_nrm.dds` was suspected but was not changed, and the problem is gone.
- **Pending:** the three new files have no mipmaps (possible shimmer at distance).
- **Blue inner canopy frame:** solved in v9, below.

### Execution — Cockpit v9: livery-proof inner canopy frame
- **Date:** 2026-12-19
- **Status:** `APPROVED IN DCS BY THE USER (2026-12-19): "ficou perfeito"`. Package in `Dev/cockpit_moldura_v9/` (git-ignored): `instalar.ps1`, `voltar_para_v8.ps1`, `novo/`, `v8/`, `fontes/`.
- **User request:** no livery should ever recolour the inner canopy frame.
- **Cause:** meshes 40 and 42 used material `a29b_01.bmp`, the name liveries override for the exterior paint. No other cockpit mesh uses it.
- **Change:**
  - `Cockpit_A-29B.EDM`: material 7 renamed to `A29B_frame_int`, diffuse now `a29b_frame_int`; two strings appended to the string table (+30 bytes). Meshes, nodes and `itype` are byte-identical.
  - `Textures/a29b_frame_int.dds` (4096 px DXT1, mipmaps): copy of the default `a29b_01.dds`.
  - `Textures/a29b_frame_int_RoughMet.dds` (2048 px DXT1, mipmaps): from the RoughMet approved the same day. It is loaded by name, not referenced by the EDM.
- **Limits:** the outer faces of these two meshes also stop following the livery; they face away from the pilot. `Shapes/a-29b.EDM` (external view) is unchanged.
- **Validation:** `ModelViewer2.exe` opened it in cockpit view and was still running after 25 s; install and rollback tested on a copy.

### Execution — Cockpit v10: translucent gear handle, gear lights, LDG switch cap, rounded plates
- **Date:** 2026-12-19
- **Status:** `APPROVED IN DCS BY THE USER (2026-12-19)`. Package in `Dev/cockpit_trem_v10/` (git-ignored): `instalar.ps1`, `voltar_para_v9.ps1`, `novo/`, `v9/`, `fontes/`, `previa.png`.
- **User request (real cockpit photos):** translucent gear handle with an amber core that glows at night, larger domed gear lights, black T cap on the LDG switch, rounded plate corners and screws instead of a flat look.
- **Gear handle (node 706):** wheel-shaped smoky plastic shell (mesh 28), amber core (mesh 30) lit by panel backlight `arg 201`, red lamp and ring (mesh 3) on the existing `arg 212`.
- **Gear lights (meshes 1, 2, 4):** domes 8.7 mm wide, was 5.5 mm; same args 209/210/211. Emission raised to 1.6.
- **LDG switch (node 843):** black T cap, moves with `arg 938`.
- **Plates (meshes 48, 49):** 7 base plates rebuilt with 3.6 mm corners and their 7 black panels with 2.4 mm corners, both sides. Lettering UVs are exact (fit error 0.0000). The gear plate was already rounded.
- **Consoles (mesh 56):** flat 6 mm chamfer replaced by a smooth quarter round, both sides. **Screws (mesh 59):** 12 added to the left grey skin; positions are approximate.
- **EDM structure:** no mesh, node or material added. Materials 9 and 10 were unused and became the plastic and the core; materials 0-3 now use `a29b_gear_knob`. Meshes 28 and 30 (two instrument glasses) were merged into mesh 27 to free their slots.
- **`itype`:** small rebuilt meshes (1, 2, 4, 28, 30) went from `uint8` to `uint16` because they now exceed 255 vertices. This is the unconfirmed `Spawn Objects` precaution: check it first.
- **Validation:** 0 reversed normals, untouched meshes identical, glasses in place, `ModelViewer2.exe` still running after 25 s, install and rollback tested on a copy.

### Execution — Cockpit v11: real sheet-metal plates, milky gear handle, painted black lines removed (Issue #3)
- **Date:** 2026-12-19
- **Status:** `APPROVED IN DCS BY THE USER (2026-12-19) — released in v0.9.1`. Package in `Dev/cockpit_chapas_v11/` (git-ignored): `instalar.ps1`, `voltar_para_v10.ps1`, `novo/`, `v10/`, `fontes/`, `antes_depois.png`.
- **User request:** gear handle too transparent and cartoonish (the real one is almost white); black lines in the textures look fake and should be gaps in the 3D; separate bolted, recessed plates beside the legs, slightly misfitted as in the real photos (`Referencias/Imagens`, mainly `embraer-super-tucano-007.jpg` and `Cockpit-1-ST-scaled.jpg`).
- **Finding:** each leg wall was about 4 to 10 flat triangles; recesses, rivets and joints were only painted in `a29b_02.dds`.
- **Plates (all by Pipo, modelled from scratch, positions illustrative because the photos show several versions):**
  - Leg walls: front and rear sheets per side, pressed recesses 8 to 9.5 mm deep, strap over the left joint, frame around the right slot, foot angle with rivets.
  - Console tops: separate skins with rolled edge and real 2 mm gaps; new ramp and front skins; right console lid.
  - Side walls: 5 bolted covers, 3 with pressed ribs. Centre pedestal: two plates with an oval opening. Seat: side plates over the blurred photo texture.
  - Each plate is rotated/tilted a fraction of a degree, gaps vary, and normals are slightly wavy.
  - 213 Phillips screws and 108 rivets added to mesh 59.
- **Gear handle (meshes 3, 28, 30, node 706):** egg shape, off-white shell with alpha 200 to 212 of 255 (was 84 to 166), milky core, small red lamp. Same args (201, 212); emission gains raised (201: 0.55 -> 1.3, 212: 1 -> 5) because the shell is now denser.
- **Textures:** new `a29b_plates_v11` (4096 px, baked colour, wear and AO) plus `_RoughMet` and `_lm` (black, so plates do not glow). Painted lines and rivets faded in the wall and console areas of `a29b_02.dds` and in the frame area of `a29b_frame_int.dds` (only those DXT1 blocks). Pedestal line removed from `A29_frontal_panel.png`.
- **Also affects:** `a29b_02.dds` is shared with the external model and the rear cockpit, so their painted wall lines are fainter too.
- **EDM structure:** no mesh, node or material added. Mesh 51 (`Branco`, two white parts) was merged into mesh 47 and its slot, with material 16 renamed `A29B_plates`, now holds the plates. Stretched dark patch at the canopy joint (meshes 40/42) remapped to plain paint; a bracket poking through the left frame was pulled back 9 mm.
- **Triangles:** 292,789 -> 365,811. Largest mesh 56 at about 57,700 vertices (limit 65,535). EDM 13,627,263 -> 16,035,718 bytes.
- **`itype`:** mesh 51 went from `uint8` to `uint16` (more than 255 vertices), as in v10. Check `Spawn Objects` first.
- **Validation:** 0 reversed normals, untouched meshes identical, `ModelViewer2.exe` opened it and was responding after 25 s (geometry only, its texture paths are not mounted), install and rollback tested on a copy.
- **To check in DCS:** `Spawn Objects`, FPS, handle opacity by day, handle glow and red lamp at night, plate colour against the old paint.
- **Pending:** throttle quadrant body is still the old low-poly part.

#### v11.1 fix: cockpit screws moved with the canopy (Issue #3)
- **Date:** 2026-12-20
- **Reported by user in DCS:** opening the canopy made every screw move with it.
- **Cause:** new screws and rivets in mesh 59 were bound to node 7 (`BU_LOD_100`), a child of node 4 `Canopy` (rotation, arg 26). This included the 321 parts added in v11 and the console panel screws from earlier versions (224 mesh pieces, also wrong in v10).
- **Fix (`fontes/write11.py`):** node 33 (static, the one the plates use) added as a fourth node of mesh 59, and those parts bound to it. Real canopy parts stay on nodes 7, 9 and 12. Triangles, positions with the canopy closed, and textures are unchanged.
- **Validation:** `fontes/chk_open.py` evaluates the model at arg 26 = 0 and 1. Before, 42,370 of 42,370 vertices below z = 0.45 moved; after, 0. Closed-canopy position difference under 0.001 mm. Blender render with the canopy open in `Dev/cockpit_chapas_v11/canopy_aberto.png`.
- **Lesson:** never bind fixed cockpit parts to nodes 4 to 9 or 12. Check with `chk_open.py` after adding parts to a multi-node mesh.
- **Status:** `RELEASED IN v0.9.1-hotfix1 (2026-12-20)`.

### 2026-12-20 — External model split for damage & EDA livery markings (`v1.0.0`)
- **`Shapes/a-29b.EDM`:** split into breakable parts for the damage model. Cells, draw arguments and EDM v10 format notes are in `FM_INVESTIGATION.md` (*Full Damage Model v1*). Material assignments and UVs of the original surfaces are unchanged, so existing liveries keep working.
- **`Liveries/A-29B/EDA/a29b_01.dds` (4096 px, same size and format):** updated codes (`FAB 5944`, `A-29B`, `A-07`), stars inside the national roundels and refreshed colors.
- **Status:** `RELEASED IN v1.0.0 (2026-12-20)`.

---

### Execution — Cockpit v12: Ground-up 3-step canopy bow, symmetric mirrors, functional 360° magnetic compass, Embraer wire harness & breaker grip (Issue #28)
- **Date:** 2026-12-20
- **Status:** `INSTALLED LOCALLY & COMMITTED (NOT PUSHED) — AWAITING USER TEST IN DCS`
- **Backup & Rollback:** `Dev/canopy_v12/v11_1_backup/` + instant rollback script `Dev/canopy_v12/voltar_para_v11_1.ps1` (git-ignored).
- **1-Click Future Edit & Rebuild Pipeline (documented in `Dev/canopy_v12/README_EDITING.md`):**
  1. Source Blender scene & generator: `Dev/canopy_v12/build_canopy_v12_iter13.py` -> outputs `Dev/canopy_v12/canopy_v12_patch.blend` (and live-reloads into `canopy_v12_work.blend` via `live_watcher.py`).
  2. Texture atlas generator: `Dev/canopy_v12/build_v12_textures.py` -> writes 2048 px lossless PNGs (`Textures/a29b_canopy_v12.png`, `Textures/a29b_canopy_v12_RoughMet.png`, `Textures/a29b_canopy_v12_lm.png`).
  3. Mesh exporter: `Dev/canopy_v12/export_v12_meshes.py` -> exports triangulated meshes + exact EDM `M58` mirror UVs into `Dev/canopy_v12/v12_export.npz`.
  4. Binary EDM v10 patcher: `Dev/canopy_v12/patch_edm_v12.py` -> patches `Cockpit/Shape/Cockpit_A-29B.EDM` cleanly from `v11_1_backup` and runs automated canopy-open + node/material verification.
  5. Run everything in 1 command after any edit: `.\Dev\canopy_v12\rebuild_v12.ps1`.
- **What was modelled from scratch (13 Blender iterations visually verified against 10 real A-29B photos from Issue #28):**
  1. **True 3-step canopy bow (`V12_Canopy_Arch_3Step`):** slim ~15 mm rounded protruding outer fin projecting `-46 mm` aft toward the pilot's head (Step 1) -> intermediate riveted flange plate (Step 2) -> recessed inner structural arch stepped `+9 mm` forward toward the windshield (Step 3), with a subtle hair-thin 12:00 vertical seam groove (no hard center bar) and authentic non-uniform painted-gray fasteners (`V12_Arch_Real_Fasteners`).
  2. **Symmetric curved-arc rearview mirrors (`V12_Mirror_Left/Right_*`):** straight top & bottom ends with tight corner radii following the canopy curvature, ultra-thin ~2.2 mm black rubber bezel, chamfered 2-screw matte-black side mounting brackets, and reflective glass in `M58` (`Mat 23: a29b_mirror`, `mirror_material`) preserving the exact original `M58` DCS UV projection so both mirrors remain 100% functional (and toggle via `arg 183` / `PNT_MIRROR_LEFT`/`RIGHT`).
  3. **2-part functional 360° standby magnetic compass (`V12_Compass_*`):**
     - Complete 360° inner rotating compass ball (`V12_Compass_Inner_Ball`, textured with real reverse-ordered aviation whisky-compass markings `3 N 33 30...` and warm night backlight in `_lm.png`) bound to **new `Node 962` (`V12_Compass_Card_Rot`, `arg 757`)** driven by `controllers.base_gauge_MagneticHeading` in `Cockpit/Scripts/mainpanel_init.lua`.
     - Outer matte-black housing with crisp hard-edged machined window cutout, recessed spherical front glass lens in `M41` (`Mat 8: glass_instrumental_material`) tucked cleanly inside the plastic wall, fixed white vertical lubber line, asymmetric lower compensator block with 2 calibration screws, downturned curved glare visor, and a compact diagonal-cut metal L-bracket bolted flush inside the Step-2 flange with 2 visible screws.
  4. **Embraer right-side wire harness & printed heat-shrink ID sleeves:** twin parallel tapered blue heat-shrink splice sleeves bound by 2 form-fitting flat off-white zip-ties between the compass and right mirror; organic Bézier-curved black wires emerging axially from inside both sleeves, wrapped with printed yellow-cream Embraer MIL-SPEC wire-marker sleeves (`W001-0875-22`, `SP1P25`, `SP1P26`), running behind the right mirror and through a cream-white C-shaped P-clip at ~4:00 (+84°) down to the right console. Bound to **new `Node 963` (`V12_Cable_G_Motion`, `arg 758`)** driven by `controllers.base_gauge_VerticalAcceleration` for subtle G-load flex.
  5. **High-detail lower-left canopy breaker grip + left groove cable:** curved sheet-metal L-bracket bolted flush into the solid arch with 2 visible screws, ribbed matte-black cylinder, upper collar, flared conical lower skirt + articulated clevis fork, tapered tan lock pin, primary large split steel pull-ring + secondary right-side spring clip loop (clear of Step-1 outer fin), plus thin black wire (`V12_Left_Groove_Cable`) tucked in the Step-2/Step-3 valley up to the left mirror.
- **EDM v10 Binary Patch Summary (`Cockpit/Shape/Cockpit_A-29B.EDM`):**
  - **Material 11** (`Alumínio`, previously unused / 0 meshes) replaced by `A29B_canopy_v12` (`def_material`, diffuse `a29b_canopy_v12`, lightmap `a29b_canopy_v12_lm`, auto-loaded PBR `a29b_canopy_v12_RoughMet.png`).
  - **Nodes:** `962 -> 964` (appended `Node 962: V12_Compass_Card_Rot` on `arg 757` and `Node 963: V12_Cable_G_Motion` on `arg 758`, both parented to fixed `Node 33: Cockpit Base`; zero existing node indices shifted).
  - **Meshes patched:**
    - `M57`: `Mat 22 -> Mat 11`, `stride 7 -> 9`, `1,600 -> 13,922` verts (`21,284` tris) — keeps rear pilot mirrors on movable canopy nodes `29/27/28` + adds all v12 opaque geometry on fixed `Node 33` / `962` / `963`.
    - `M58`: `Mat 23` (`a29b_mirror`), `64 -> 92` verts (`88` tris) on fixed `Node 33` with exact DCS mirror UVs.
    - `M41`: `Mat 8` (`mat01`), `8 -> 325` verts (`576` tris) on fixed `Node 33` (recessed spherical compass lens).
    - `M40`, `M42`, `M59`: removed only legacy overlapping front-arch bow triangles (`3,387` in M40, `3,220` in M42) and legacy square compass box (`676` in M59); external nose, movable rear canopy, and all v11 plates/screws untouched.
- **Validation:**
  - `patch_edm_v12.py` self-check passed 100%: `M41`, `M58`, and `M57` v12 slots move `0.000 mm` when canopy opens (`arg 26 = 1`), while rear pilot mirrors move `1,279.6 mm` with the movable canopy (matching real A-29B fixed windshield bow in `ref_07.png`).
  - Opened cleanly in `Y:\DCS World\bin\ModelViewer2.exe` (alive after 8s, zero crash).
  - Round-trip Blender render directly from the patched binary EDM (`Dev/canopy_v12/verify_edm_front.png` & `verify_edm_macro.png`) confirmed spotless UVs, normals, compass orientation (`3 N 33`), and wire marker readability (`W001-0875-22`, `SP1P25`, `SP1P26`).


#### v12 rework — Iteration 21: exterior bow fixes (Issue #28, Blender only, EDM not patched yet)
- **Context:** the first v12 test (`3ce4ef7`, never pushed) bound the bow to fixed `Node 33` and broke the mirrors (see Issue #28). The Blender-side rework (iterations 14–20, by Gemini) got the interior approved by the user but left 3 exterior faults. Iteration 21 (`Dev/canopy_v12/build_canopy_v12_iter21.py`) fixes them **without touching any interior vertex of the 3-step profile** (profile idx 1–7 unchanged, accessories bit-identical).
- **Method — original outer skin model:** the outer skin of fixed `M40` + original movable `M42` was sampled and fitted, for every 2° of bow angle (0° = 12 o'clock, 90° = side, centre `X=0, Z=0.58`), as `r = R0 + B*(y-YPK) + Q*(y-YPK)^2` forward of the skin crest `YPK` (max residual < 1.1 mm). Also tabulated: `YM40`, the rear edge of the `M40` frame per angle. Tables: `_SK_*` in the script.
- **Fault 3 — "bulb" on top:** the bow outer skin rode up to **23 mm above** the `M40`/`M42` skin line (`ang=0`: `r=0.465` at `Y=0.96` vs `0.442`). Fix: `apply_skin_clamp()` soft-clamps (2.5 mm blend) every bow/elbow vertex onto the original skin; forward of the `M40` rear edge it stays 3 mm under the faceted `M40` skin to avoid z-fighting. Section plots: `Dev/canopy_v12/render_iter21_sections_vs_M40_M42.png`.
- **Fault 2 — dent on the flank (`Z≈0.72`, ±70–76°):** caused by the hard `if pt.z < 0.72` switch that clamped `X` to `m40_outer_x()` (0.410) only below 0.72 → 1–3 cm step. Replaced by a continuous weight (`w_low`, fades 0.69→0.75), a linear extension of `m40_rear_y()` above 0.72 and the skin clamp.
- **Fault 1 — side fairing ("calombinho"):** `M40` carries a pointed horizontal fairing (peak `X=0.4446` at `Z=0.547`, ~12 mm proud) ending at the split `Y≈0.71`; the original `M42` continued it aft (`Y=0.677` 11 mm, `0.648` 6 mm, `0.627` 2.5 mm, tip `~0.60`). New object `V12_Canopy_Side_Fairings` (both sides, arch material) reproduces those measured sections, starting 5 mm inside the `M40` fairing.
- **Result:** user approved from the renders ("melhorou bastante"); final check in Blender pending.

#### v12 rework — Iteration 22: more side-rail detail (Issue #28)
- **References:** `Referencias/canopy/*.png` (aft-looking nose-camera stills).
- **Added** (`build_canopy_v12_iter22.py`, section 8d): twin black cable loom on the Step-2 ledge of both rails (`V12_Side_CableLoom`, surface-following via BVH ray cast) emerging from the elbow exactly where the arch harness / left groove cable tuck in and ending in the utility-light base; cream P-clips with screws every ~9 cm (`V12_Side_LoomPClips`, `V12_Side_SmallScrews`); rubber canopy seal bead on the lower inner edge (`V12_Side_CanopySealBead`); coil return springs + seat washers on the left lock pushrod (`V12_Side_LockSprings`). A red lock lever was tried and then **removed** in Phase 2: the original functional `Canopy Handle` (EDM node 9, arg 129) already sits at that spot.
- **Decision:** the redesign stays in the front cockpit; the splice at `Y=+0.015` sits at the intact middle arch, which hides it from inside, so the rear canopy keeps the original `M42`.

#### v12 rework — Phase 2: EDM export on the movable canopy (Issue #28)
- **Goal:** replace the broken first attempt (`3ce4ef7`, v12 bound to fixed `Node 33`) with the correct architecture: the whole new bow rides on the canopy.
- **Source:** always `Dev/canopy_v12/v11_1_backup/Cockpit/Shape/Cockpit_A-29B.EDM`. Pipeline: `rebuild_v12.ps1` → `build_canopy_v12_iter22.py` (with `V12_SKIP_RENDER=1`) → `build_v12_textures.py` → `export_v12_meshes.py` → `patch_edm_v12.py` (`V12_EDM_OUT` env var writes to a test path instead).
- **Meshes:**
  - `M40` (fixed windshield): untouched.
  - `M42` (`Node 6 BX_LOD_100`, child of `Node 4 Canopy`, arg 26): exact planar cut at `Y <= +0.015`; triangles that cross the plane are split, with position, normal and UV interpolated. 16,040 → 8,800 tris.
  - `M57`: `Mat 22 → Mat 11 (A29B_canopy_v12)`, stride 7 → 9, nodes `[29, 27, 28, 6, 962, 963]`. All static v12 geometry is on `Node 6` (inverse `Wn(6)`). 24,333 verts, 38,848 tris.
  - `M58` (`a29b_mirror`): the 2 original nodes `[26 Object118 (right), 20 Object085 (left)]`, original mirror UV space (no v flip). 92 verts, 88 tris.
  - `M41` (`mat01`): compass lens on `Node 8 BZ_LOD_100` (canopy). 325 verts, 576 tris.
  - `M59`: removed only the old square compass box (676 tris) and the old rail utility lights that the v12 lights replace (4,988 tris, canopy node 7, `|x|>0.33`, `y 0.15–0.27`). The functional `Canopy Handle` (node 9, arg 129) stays.
- **Nodes:** `962 V12_Compass_Card_Rot` (arg 757) and `963 V12_Cable_G_Motion` (arg 758) are now children of `Node 6`, with pivots in Node 6 local space. Node 6 is identity with the canopy closed, so the compass spin axis is +Z.
- **Atlas:** new Quadrant 1 row-3 swatches `lock_gray` (0,3) and `lamp_lens` (1,3); Quadrant 4 holds the yellow/black hazard placard (`v12_hazard_placard.png`). `export_v12_meshes.py` now fails on any material without a swatch, so nothing silently gets the matte-black default.
- **Self-check (passed):** at `ABRE=1`, M42, M41, M58 and the v12 part of M57 match the rigid motion of Node 6 with 0.000 mm drift (travel 0.7–1.3 m). At `ABRE=0` the mirror glass sits exactly where it was exported (0.000 mm).
- **Validation:** round-trip render from the EDM, closed and open (`verify_edm_roundtrip_v2.py`); `ModelViewer2.exe` loads the file with no crash or hang.
- **File:** `Cockpit/Shape/Cockpit_A-29B.EDM` 16,035,730 → 16,523,711 bytes; the previous file is kept as `Cockpit_A-29B.EDM.bak`.
- **Status:** local commit only, awaiting the user's DCS test (Spawn Objects, canopy open/close, mirrors, compass). Rollback: `Dev/canopy_v12/voltar_para_v11_1.ps1`.

#### v12 rework — Iteration 23: fixes from the first DCS test (Issue #28)
- **User report (DCS):** silver lock parts flickering over the black blocks; right mirror missing and mirrors not clickable; the v12 bow much darker than the original frame at the joins; a bright sliver on the inner face of the lower elbows; machined boxes too sharp.
- **Colour (decision: lighten the canopy, not darken the cockpit):** the original frame texture `a29b_frame_int.dds` measures RGB `134,144,150` (median on M40/M42) and RoughMet `255,121,24`. The `arch_gray` swatch went from `98,102,108` (RoughMet `245,155,50`) to exactly those values; `rivet_gray` went from `86,90,96` to `120,129,135`.
- **Right mirror invisible:** Node 26 is mirrored (det < 0). The patcher flipped the winding for det < 0 nodes, but DCS (like the original EDM) uses the stored winding on the final world positions, so the right glass faced forward and was back-face culled. The det-based flip is gone, and the patcher now forces every M58 triangle to face aft (self-check: 44/44 + 44/44).
- **Mirrors not clickable:** the click boxes `PNT_MIRROR_LEFT` (node 21) and `PNT_MIRROR_RIGHT` (node 24) stayed at the old housings, about 15 cm higher than the new glass. Their 4x4 matrices are overwritten in place (same byte size) so each box sits on its new glass centre. They are still children of the canopy (self-check: 0.000 mm when open).
- **Flicker:** coplanar faces on the left cam blocks (pivot pin cap flush with the block side; hook lug 1 mm from the block face) and on the right lock box (end blocks sharing the box end face). The pin is now 31 mm long, the lug sits well inside the block, and the end blocks overlap the box by 1.5 mm.
- **Bright sliver at the elbows:** the skin clamp squashed the outer fin (profile idx 8–13) into a 3–5 mm blade whose nose folded 180° (29 crease edges along `x ±0.43`, `y 0.59–0.71`). When the fin is thinner than 12 mm at the side elbows, it now fades smoothly into a plain chamfer between idx 7 and idx 14. Only the intentional hair-thin 12 o'clock seam edge remains.
- **Rounded edges:** every box primitive is now built by `rcube()` (bevel up to 1.6 mm, 2 segments), except the lubber line and the light label.
- **Known minor items (not fixed):** M43 glass edges sit up to 2 mm inside the bow at the rails; a small piece of the fixed hull M56 pokes up to 19 mm into the outer rail at `y 0.60–0.62` (exterior only).
- **Result:** M57 has 32,482 verts and 43,168 tris; the EDM is 16,842,995 bytes. All self-checks pass, ModelViewer2 loads it, and it awaits a DCS re-test.

#### v12 rework — Iteration 24: continuous outer fin + rounded grab handle (Issue #28)
- **User report (DCS, iter 23):** mirrors work. The outer fin ("aba") looked eaten at both elbows (the iter-23 fade removed it there) and irregular/wavy along the top; the left grab handle looked faceted and squeezed.
- **Cause:** the iter-21 skin clamp moved every fin point onto the M40/M42 skin on its own. Each station flattened the fin differently, which gave waves at the top and a knife blade at the elbows. At the elbows the per-point `x`/`y` limits from the M40 post did the same.
- **Fix (`build_canopy_v12_iter22.py`, station loop):** the rings are built first, then the visible fin (profile idx 7–13) gets ONE shape-preserving scale per station about the Step-2 outer corner (idx 6). A bisection finds the largest scale that keeps the fin inside the skin limit, and at the elbows also inside the M40 `x`/`y` limits. The scale is then smoothed along the stations (7-station window minimum followed by a `[1,4,6,4,1]` Gaussian, 3 passes, capped by the window minimum). The fin keeps its rounded nose and runs continuously from the 12 o'clock seam down to the rails. Its scale never drops below 0.39 and the residual clamp is 0.00 mm. The hidden outer flank (idx 14–16) keeps the soft per-point clamp, and the iter-23 fade was removed. Fold check: 0 crease edges over 120°.
- **Grab handle:** it is now its own object `V12_Side_GrabHandle`: a 24-sided tube with 40 stations and smooth shading, arching 16 mm above the rail so it clears the cam-latch blocks. `make_tube()` got an `up_hint` argument. Its automatic up-vector switch (Y → X when the tangent is almost along Y) was twisting this tube halfway along.
- **Result:** M57 has 32,275 verts and 44,728 tris; the EDM is 16,844,903 bytes. All self-checks pass and ModelViewer2 loads the file. Awaiting the DCS re-test.

#### v12 rework — Iteration 25: side "dente" at the rail/elbow joint (Issue #28)
- **User report:** a notch ("dente") on both sides, on top of the rail just aft of the side fairing tip.
- **Cause:** in iteration 24 the rails were left at full fin size while the first elbow ring needs about 40%. The fin dropped in a single step at `Y=0.56`.
- **Fix:** the smoothed per-station fin scale is now also applied, at full weight, to the rail rings next to the elbow. The fin tapers gradually from the rail into the elbow. The `M42` splice rings at `Y<=0.18` keep scale 1.0, so the exact splice is unchanged. Fold check: 0 crease edges.
- **Result:** EDM 16,844,975 bytes. All self-checks pass and ModelViewer2 loads the file. Awaiting the DCS re-test.

#### v12 rework — Iteration 26: rail-to-post curve (Issue #28)
- **User request (red line on a screenshot):** the rail top edge should continue straight from the rail and then curve smoothly up along the post, with no dip right after the rail.
- **Cause:** a legacy iteration-21 rule clamped every elbow point with `y > 0.56` to the outer x of the fixed M40 post. The elbow rings right after the rail (`y 0.58–0.68`) sit aft of the M40 rear edge, where there is no post. The rule pulled the outer flank inwards there and shrank the fin to about 55% in a single step.
- **Fix:** new `_under_m40(pt)` weight (1 forward of `m40_rear_y_ext(z)`, 0 more than 12 mm aft of it, smooth blend). It multiplies the legacy x-clamp weight in both elbow branches and the x term of the fin-scale excess. After the rail, the fin scale now ramps smoothly 1.0 → 0.90 → 0.81 → 0.71 → 0.61 → 0.56 and then stays around 0.55–0.60 up the post (limited by the original skin). Overall minimum is 0.54 (was 0.39). Fold check: 0 crease edges.
- **Debug aid:** `V12_DBG_FIN=1` prints the fin scale and the binding constraint for each left elbow/rail station.
- **Result:** all self-checks pass and ModelViewer2 loads the file. Awaiting the user's check in Blender and DCS.

#### v12 rework — Iteration 27: rigid rail, straight M40 seam, straight fairing (Issue #28)
- **User feedback on iteration 26:**
  - it changed other areas: the aft rail edge rose and the front elbow flank grew over the metal post;
  - a gap was visible between the canopy elbow and the M40 post;
  - the fairing "pin" poked through, then looked bent and fat;
  - the rail sides looked like rubber. They are steel and must be straight and flat, with only rounded edges and a smooth rise at the aft splice.
- **Measured first:** geometry was diffed between all EDM commits (left side, per 5 cm of Y) to find exactly what each iteration moved.
- **Changes in `build_canopy_v12_iter22.py`:**
  - Reverted the iteration-26 change to the elbow flank clamp (the `_under_m40` weight now only affects the fin-scale excess). Outer rail shoulder (idx 13–14) eased to the M40 outer x from Y=0.36, so there is no side step at Y=0.56.
  - **Straight M40 rear edge:** ray measurements on the M40 mesh show its rear edge is a straight line, `y = 0.7375 + 0.52 (z - 0.60)` (error < 1.5 mm, z 0.48–0.76). The old bent table left a 6 mm gap above the fairing and a 9 mm overlap below it. `m40_rear_y`/`m40_rear_y_ext` now use the line, and the sill end moved from 0.684 to `Y_SILL = 0.6643`. Seam gap at x 0.418 is now within ±0.5 mm from z 0.48 to 0.66. A ~6 mm groove remains at x ≥ 0.428 below z 0.55, where M40 has its own bevelled edge.
  - **Rigid rail:** after the fin scale, every profile line between Y=0.18 and Y=0.56 is the straight segment between those two end rings, measured at 0.0 mm deviation on all 17 lines (it was up to 6 mm). Aft of Y=0.18 the smooth rise into the exact M42 splice is kept, based on that line. The iteration-27a idx 15/16 line hack was removed.
  - **Side fairing:** now a straight, slim cone. Axis, top and bottom edges are straight from the M40 fairing end (Y=0.716, h 11.5 mm) to a tip at Y=0.615. Height and protrusion shrink linearly, the tip stays under the canopy top edge, and a safety clamp reports if it ever has to act (it did not).
- **Not applied:** a larger triangular gusset (`V12_ELB_H0/H3` env, default 0.095/0.085). It thinned the fin and opened a glass gap, so the defaults are unchanged.
- **Result:**
  - fold check 0 on both objects;
  - `ALL_EDM_SELF_CHECKS_PASSED`;
  - ModelViewer2 loads the file.
  - **Approved in DCS World by the owner (20 Dec 2026) — published in `v1.0.1`.**

#### 4K Liveries Update — EDA & Afghan Air Force (`YA-1408`, `13-2006`) (20–21 Dec 2026)
- **Updated `Liveries/A-29B/EDA/a29b_01.dds`:** replaced legacy 2K texture with the owner's new 4K (`4096×4096`, DXT5, 13 mipmaps) EDA livery — tested and approved in DCS World.
- **Added `Liveries/A-29B/AAF YA-1408/` (`Afghan Air Force (YA-1408)`):** 4K (`4096×4096`, DXT5, 13 mipmaps) in-service Afghan Air Force livery with wing/tail roundels, armored side cockpit plates, grey wheel wells, and shared 4K `Textures/a29b_01_RoughMet.dds`.
- **Added `Liveries/A-29B/AAF 13-2006/` (`Afghan Air Force / USAF FMS (13-2006)`):** 4K (`4096×4096`, DXT5, 13 mipmaps) US FMS delivery/training scheme without roundels, sharing `Textures/a29b_01_RoughMet.dds`.

## Iteration 28: straight steel-block side rail (Issue #28)

**Goal:** the user asked for the movable-canopy side rail to read as a solid block of metal (first tried as an unsaved test in Blender 5.3, then approved).

**Change** (`Dev/canopy_v12/build_canopy_v12_iter22.py`):
- Every profile line of each side rail is now one straight segment from the M42 splice ring (Y=0.015) to the elbow ring (Y=0.56). This replaces the Iteration 27 rail (straight only from Y=0.18, curved rise aft). Both end rings are unchanged.
- New `reseat_on_straight_rail()` pass: parts placed by fixed coordinates (rivets, cable loom, P-clips, seal bead, lock hardware, grab handle, utility lights, screws) follow the local skin displacement (up to 25.7 mm).

**Verification:** 0 folds / 0 degenerate faces on the arch and fairings; `ALL_EDM_SELF_CHECKS_PASSED` (drift 0.000 mm); renders checked; ModelViewer2 stayed running for 25 s with the file (no log found, so load errors were not checked). A few P-clip/screw parts remain 2.1-3.4 mm off the skin.

**Status:** tested and approved by the user in DCS.

---

### Execution — Digital clock / chronometer with working SEL and CTRL buttons
- **Date:** 2026-12-21
- **Status:** `WORKING, CONFIRMED BY THE USER IN DCS` (2026-12-21, published in `v1.1.0`)
- **Goal:** the clock on the front panel was a black disc and its two buttons did nothing.
- **Findings:** `Cockpit_A-29B.EDM` already had everything needed: connectors `CENTER_CLK` / `DOWN_CLK` / `RIGHT_CLK` (17.5 mm half width, visible glass radius 18.35 mm) and buttons `PNT_491` / `PNT_492` with press animation (args 491 / 492). **The EDM was not changed for this.**
- **Files:**
  - New `Cockpit/Scripts/Systems/clock.lua` (logic, device `CLOCK`), `Cockpit/Scripts/CLOCK/init.lua` and `page.lua` (indicator, 1 single `page_subset`, no string elements), `CLOCK/Resources/a29b_clock_face.png` and `a29b_clock_glyphs.png`.
  - `devices.lua` (`CLOCK` appended last, so no existing ID moves), `device_init.lua`, `clickabledata.lua` (`PNT_491` / `PNT_492` moved from `EXTANIM` to `CLOCK`), `Input/A-29B/keyboard|joystick/default.lua` (`Clock SEL`, `Clock CTRL`, no default keys).
- **Functions:**
  - `C`: mission local time, `HH:MM` + seconds + marker on the 60-segment ring. `ET`: elapsed time up to `99:59:59`; keeps counting while `C` is shown.
  - `SEL`: `C` / `ET`. Held 3 s: display test. `CTRL` in `ET`: start, stop, reset.
  - Time set (from `C`): hold `CTRL` 2 s, or `SEL` + `CTRL` together. `CTRL` advances the flashing digit, `SEL` goes to the next one; after the fourth digit the clock restarts at `:00`.
  - Lit when the emergency or emergency reserve bus is powered; timekeeping continues without power. Brightness follows the panel light knob (50 to 100%).
- **Assumptions:** no manual of the real A-29 clock was found. The `SEL` / `CTRL` roles, digit setting and 3 s test follow the similar Davtron M880A; the 2 s `CTRL` hold was added because the mouse cannot press two buttons at once. The power bus and brightness law are also assumptions.
- **Verification:** `Dev/clock_v1/test_clock.py` (local) runs the real Lua under Lua 5.1 with a stubbed DCS API: all function checks passed and the page elements rendered correctly.
- **Next step:** commit and include it in the next release (text ready in `Dev/clock_v1/PUBLISH_CLOCK.md`, local only).
- **First DCS test (2026-12-21): nothing was drawn.** `dcs.log` showed device `CLOCK` active and no Lua error. Cause found in the code: `page.lua` appended to `mask.vertices` / `mask.indices` in place, but indicator elements are C++ objects (`getValue` / `setValue` in `CockpitBase.dll`) and reading a field returns a copy, so the stencil mask stayed empty and every element was clipped.
  - **Fix:** build plain Lua tables and assign them once. **Rule for any indicator:** never modify `element.vertices`, `indices` or `controllers` in place.
  - The offline test now imitates this behaviour; it fails with the old page and passes with the fixed one. **Second DCS test:** the user reported it works.

---

### Cockpit v13 — Throttle, Left Console, Floor Heel-Wear, MIL-SPEC Gear Lamps & Canopy Polish (`v1.1.0`)
- **Date:** 2026-12-21
- **Status:** `APPROVED BY THE USER IN DCS WORLD (2026-12-21) — PUBLISHED IN v1.1.0`
- **Goal:** Upgrade the throttle quadrant, throttle grip/HOTAS, left console switches/guards, SALVO button, landing gear indicator lamps, side-plate operational weathering, and rudder floor heel-wear to payware-level 3D/PBR detail, and resolve in-game DCS visual defects reported on the canopy glass seam, bow arch contour, side-rail cables/grab handle, buried rivets, wire entry grommets, and right-rail lock hardware.
- **Files modified / added:**
  - `Cockpit/Shape/Cockpit_A-29B.EDM` (patched cleanly from `v1.0.2` via `Dev/cockpit_throttle_left_v13/patch_edm_v13.py`; backup kept in `Dev/cockpit_throttle_left_v13/backup_v12/` and rollback script `voltar_para_v12.ps1`).
  - `Textures/a29b_throttle_v13.png`, `a29b_throttle_v13_RoughMet.png`, `a29b_throttle_v13_lm.png` (`4096×2048` combined PBR atlas: left `2048×2048` throttle & left console, middle `1536×2048` left/right floor heel-wear tracks, top-right `512×512` non-glowing gunmetal `DIM → / PRESS TO TEST` gear lamp bezel).
  - `Textures/a29b_gear_lamp_v13.png`, `a29b_gear_lamp_v13_RoughMet.png`, `a29b_gear_lamp_v13_lm.png` (`1024×1024` MIL-SPEC concave emerald glass lens + micro-scratches + green emission map).
  - `Textures/a29b_plates_v13.png`, `a29b_plates_v13_RoughMet.png` (`2048×2048` F-5E-inspired procedurally weathered cockpit side plates; retains `a29b_plates_v11_lm.dds` night map).
  - `Textures/a29b_canopy_v12.png`, `a29b_canopy_v12_RoughMet.png` (bottom-right quadrant updated with authentic Embraer `CAUTION — CANOPY LOCK SYSTEM` placard + `CANOPY LATCH GUIDE • INSP 200 HRS` recessed mechanical track).
- **Key 3D/PBR changes & DCS in-game iteration fixes:**
  1. **Throttle & Left Console (`M50`, `Mat 15: A29B_throttle_v13`, 31 animated node slots, `stride=9`, 45,318 verts):**
     - Sculpted Embraer A-29B L-head throttle grip with continuous cylindrical UV unwrap (eliminating triplanar seam & roughness clouding reported in first DCS test), CNC billet mount, Allen clamp bolts, stainless torsion spring, Bishop-frame braided wire loom & pleated rubber gaiter, ribbed red idle/cutoff trigger (`arg 50`), stainless detent guide, weathered slate graduation deck (`MAX/IDLE/ST/CUT OFF`, `FRICTION`, `FLAP UP/DN`), matte scalloped friction wheel, dark-slate Flaps wedge (`arg 912`), and all 8 animated HOTAS caps (`args 32, 40, 60, 61, 63, 90, 100, 300`).
     - 17 animated chrome lathe-revolved left-console toggles + hex locknuts (matching exact original `M44` switch nodes; v10 `LDG` T-cap `arg 938` preserved untouched), dual-tone red + hazard-striped MIL-SPEC Fuel/Hydr/Bleed Shutoff guard (`arg 871`, removing legacy `Cover002` from `M45`), and coiled black ICS cable.
     - Centered 48-segment `SALVO` guard collar & 40-segment concave red pushbutton (`arg 811`, `+6.05 mm` Z correction; legacy off-center button & ring removed from `M56`).
     - Dedicated full left (`957` tris) and right (`957` tris) rudder floor heel-wear overlay plates (`+0.35 mm` flush lift, preserving all lightening holes & slots) with organic charcoal-black combat-boot rubber smudges, bare-aluminum wear, and fine grit scratches.
  2. **3 MIL-SPEC Green Gear Lamps (`M1/M2/M4`, `Mat 0/1/3`, `args 209–211`):**
     - Split cleanly at `r = 2.75 mm`: only the recessed concave scratched emerald glass lens (`161` verts each, unique scratch UV rotation per lamp) stays in `additive_self_illum_material` (`M1/M2/M4`), while the engraved `DIM → / PRESS TO TEST` gunmetal bezel rim (`320` verts each) and 32-flute knurled dark barrel live in non-glowing `M50` (`def_material`) so only the inner glass illuminates green.
  3. **Canopy Glass Seam, Arch Fairing & Side-Rail Hardware Fixes (`M43`, `M57`, `M59`):**
     - Extended the 43 front-arch boundary vertices of `M43` (`BY_LOD_100`) `+26 mm` along the glass surface tangent (`-4.5 mm` inward) into the metal bow channel, closing the `2–7.3 mm` white sky gap above the arch.
     - Faired the `M57` outer fin (`|ang| < 72°`) into a smooth `C²` circular arch (max radial shift `6.16 mm`), removing shoulder bulges at `±40–56°` and the top dip while leaving elbows, rails, mirrors, compass, and wires intact.
     - Rebuilt the distorted twin black side-rail cables on both rails (`3,892` tris replaced) and the distorted left canopy grab handle (`1,964` tris replaced) with zero-twist Bishop-frame tubes; replaced 12 P-clip screws flush atop the cream tabs and removed 6 half-buried side-rail rivets (`tile [1,0]`) on both sides.
     - Added 4 raycast-positioned surface-mounted machined chrome wire pass-through grommets (collar + recessed black hole) on both elbows with arch cable tails tucked `-7 mm` behind the holes so zero black tips protrude below the collars.
     - In `M59`: removed 2 stray gap screws (`344` tris) between the throttle quadrant and `ENG` panel (`Y = 0.783`), and shifted the clipping right-rail vertical grey block (`72` verts, `BU_LOD_100`) `-13 mm` X / `-5 mm` Z flush inward.
     - Straightened and centered the right-rail latch-box cover plate + corner screws, and added inward-facing textured quads for the Embraer `CAUTION — CANOPY LOCK SYSTEM` placard and `CANOPY LATCH GUIDE • INSP 200 HRS` recessed mechanical track.
- **Verification:** `ALL_V13_EDM_SELF_CHECKS_PASSED`, ModelViewer2 loaded cleanly with all textures mounted, and full in-game DCS World test approved by the owner (21 Dec 2026).

---

### Execution — Canopy arch and side rails: real painted surface (Issue #28)
- **Date:** 2026-12-21 (on top of `v1.1.0`)
- **Status:** `APPROVED BY THE USER IN DCS WORLD — RELEASED IN v1.1.1`. Rollback script kept locally at `Dev/canopy_paint_v14/voltar_para_v1.1.0.ps1` (run with DCS closed).
- **User request:** the new canopy did not match the paint of the rest of the aircraft.
- **Cause:** all 5,472 grey triangles of the arch and rails (`M57`) sampled a single point of the `arch_gray` swatch, so the paint had no variation at all. The colour was also slightly darker and greener (`138,148,154`) than the grey of the neighbouring frame in `a29b_frame_int.dds` (about `148,153,159`, std 5).
- **What changed:**
  - **`Cockpit_A-29B.EDM`, `M57` only:** new UV islands for the grey triangles (about 900 px/m; the neighbouring frame has about 640). All other `M57` UVs have `u * 0.5`. 32,428 -> 33,812 vertices, same triangles, normals and `itype` (`uint16`).
  - **`a29b_canopy_v12.png`, `_RoughMet`, `_lm`:** 2048x2048 -> 4096x2048. Left half: the old atlas, unchanged. Right half: the new paint (black in `_lm`), computed from the 3D position so UV seams do not show: same grey, fine speckle and soft clouds, light wear on sharp edges, light dirt around rivets, cables and inner corners.
  - **Right lock plate:** the skin came up to 0.6 mm through its front end; the flat colour used to hide it. The plate, its window and screws are tilted by up to 1 mm.
- **Pipeline (local):** `Dev/canopy_paint_v14/1_extract.py` -> `2_unwrap.py` (Blender) -> `3_bake.py` -> `4_patch.py`. **Any future rebuild of `M57` from the v12/v13 scripts must run it again**, because those scripts write the old UVs and a 2048x2048 texture.
- **Verification:** the file was read back: every other mesh identical, only the lock plate moved. Before/after Blender renders checked. ModelViewer2 opened the file and was responding after 18 s.

---

### Study — External rivets, panel lines and openings (nothing changed yet)
- **Date:** 2026-12-22. Reference: `Referencias/A-29 scale plan.pdf` (side, top, bottom and front views, fuselage sections).
- **Finding:** the exterior material `a29b_01.bmp` already uses a normal map (`Textures/a29b_01_nrm.dds`, 4096 px), but it is almost flat (standard deviation about 1 of 255; only the wheel wells, wing root and a few vents are visible). Panel lines and rivets are only painted. No livery in the repository overrides this map, so improving it once improves all of them.
- **Resolution:** the main airframe meshes have about 315 px/m, so one pixel is about 3 mm. An 8192 px normal map would give about 1.6 mm. About 18 % of the used UV area is shared by more than one part.
- **Recommendation:** rivets and panel lines in the normal map (plus light AO / roughness in `_RoughMet`); real geometry only for openings with visible depth. The model has about 109,000 triangles; thousands of modelled rivets could double that.
- **Caution:** the airframe is split for the damage model, and the debris files use the same shapes. Cutting openings must keep the splits, node bindings and debris consistent.

---

### Execution — Canopy v15 and one-piece glareshield (Issue #28)
- **Date:** 2026-12-22 (on top of `v1.1.3`, branch `pipo/canopy-v15`)
- **Status:** `APPROVED BY USER IN DCS WORLD (2026-12-22)`, released in `v1.2.0`. Rollback kept locally: `Dev/canopy_v15/voltar_para_v1.1.3.ps1` (run with DCS closed).
- **User request:** find and fix every defect of the rebuilt canopy, then check the whole cockpit, mainly the glareshield with open joints.
- **Canopy (`M40`, `M57`, `M59`):**
  - The bow was interpolated linearly every 10 degrees and the outer fin fairing ended abruptly at 60-72 degrees, which made facets and two shoulder kinks. The bow was refined (4,858 -> 9,074 triangles) and smoothed: largest turn of the outer fin per 17 mm went from 11.2 to 2.6 degrees. It moved by up to 4.6 mm, at the elbows.
  - The 12 o'clock joint is now only a thin line on the inner faces. The windshield frame inner lip was subdivided and smoothed.
  - The mirror brackets reach the bow (gaps of 10 to 24 mm closed) and the ceiling strip reaches it too (21 mm -> 1.3 mm). Mirrors did not move. The right grey rail block is slimmer.
  - `a29b_canopy_v12*.png`: paint baked again for the new shape, without the dark halos around the rivets.
- **Glareshield (`M55`):** each side was several loosely touching pieces, with a see-through hole where the tab met the cover. They were replaced by one closed 2.4 mm sheet per side with rounded edges, ending under the existing screw, plus a black rubber bead on the seam as in the reference photo. The main hood behind it is unchanged. New matt black paint in areas of `A29_frontal_panel*.png` used only by the old pieces.
- **Other defects fixed (`M56`):** both air ducts beside the CMFDs had outer faces only, so they were see-through from inside; they now have inner faces. Two small light leaks between the windshield frame and the nose were closed with dark plates.
- **Checked and left alone:** front consoles, panel, stick and pedals. The rear cockpit panel and consoles are visibly blurry (candidate for a separate task).
- **Size:** `M55` 14,678 -> 30,946, `M56` 61,380 -> 62,501, `M57` 45,487 -> 49,703, `M40` 9,612 -> 15,142 triangles; all below 65,535 vertices, `itype` unchanged. EDM 17,539,115 -> 18,748,193 bytes.
- **Pipeline (local):** `Dev/canopy_v15/` (`geom.py`, `unwrap.py`, `bake.py`, `patch.py`), then `Dev/glareshield_v1/` (`hood.py`, `build.py -t`).
- **Verification:** file read back, other meshes identical, no degenerate or newly inverted faces, no new gaps in the compared views, bow, glass and rear canopy move together when opened. ModelViewer2 loaded it and was responding after 18 s. Watch `Spawn Objects` and FPS in DCS.

---

### Diagnosis — Throttle grip and quadrant base v2
- **Date:** 2026-12-22 (branch `pipo/canopy-v15`)
- **Status:** `DONE IN A SEPARATE COPY — see next section`
- **User request:** the throttle and its base look too square and low resolution.
- **Reference:** `Referencias/Imagens/Cockpit-1-ST-scaled.jpg` (throttle area is about 460 × 430 px). `JPM7650` shows only the grip shape. A web search found no better photo.
- **Findings (`M50`, `A29B_throttle_v13`):**
  - Median texture density is about 1.4 px/mm. The parts share generic colour swatches; there is no unique unwrap, baked ambient occlusion or normal map.
  - The grip main shell has 2,104 triangles and samples a single swatch. The grey/black split seen in DCS is not in the texture; it is probably sunlight against shadow (not confirmed).
  - The inboard cover is a box with hard edges and a vertical rear face. On the arc edge a few triangles sample a different swatch and show as small rectangles.
  - On the deck, `CUT OFF` and `UP` overlap. The photo shows brackets joining `UP / FLAP / DN`, and no overlap.
  - HOTAS caps, friction wheel and flap lever have hard, unbevelled edges.
- **Constraints:** keep all node slots and animation arguments, the lever travel and the clickable positions.

---

### Build — Throttle grip and quadrant base v2
- **Date:** 2026-12-22 (branch `pipo/canopy-v15`)
- **Status:** `LOADED IN DCS WORLD, NOT APPROVED — SUPERSEDED BY REVISION B`. Rollback kept locally: `Dev/throttle_v2/voltar_throttle_antigo.ps1` (run with DCS closed; keeps canopy v15)
- **Geometry (`M50`):** 17,236 old triangles removed, 40,504 new; mesh 40,726 → 63,994 triangles, 45,318 → about 55,400 vertices (`uint16`, `itype` unchanged). All other meshes are identical. Node slots, animation arguments and clickable positions are unchanged.
  - Grip solved as one smooth blended surface; bevelled HOTAS caps, sockets, latch, flap lever; folded-sheet covers with rounded edges; deck plate with a real slot; real screw recesses; shutter that closes the slot under the lever.
  - Friction wheel moved outboard of the deck, as in the reference photo. The control face and the aft/inboard side are not visible in any photo and keep the previous arrangement.
- **Scale:** `MAX / IDLE / ST / CUT OFF` marks now sit where the lever is for argument 80 = 1 / 0 / -0.5 / -1. `UP / FLAP / DN` bracket copied from the photo.
- **Textures:** new `a29b_throttle_v14{,_RoughMet,_nml,_lm}.png`, 4096 × 4096. The top half is the old v13 atlas (cable, toggles, floor, lamps); the bottom half is unique to the new parts, 4 to 7.5 px/mm (was 1.4), with baked ambient occlusion and edge wear.
- **Material:** the `A29B_throttle_v13` record is now a copy of the `A29_frontal_panel` record (stride 15, normal map in slot 1) with the old shading uniforms and `normalMapValue = 1`.
- **Checks:** no degenerate faces; almost no back faces visible in about 86,000 rays (3 on the forward push-button); lever and flap swept over their full travel; ModelViewer2 loads the file (without textures).
- **Known, unchanged:** at full `MAX` the grip covers and touches the `ENG` switches, exactly as before, because the lever travel was not changed.

#### Revision B — grip finish, flap lever and button wear (2026-12-22)
- **Status:** `REVIEWED BY THE USER` (button wear approved; only the flap knob was still wrong, see Revision C). The first build is kept in `Dev/throttle_v2/v14_a/`.
- **User feedback in DCS (first build):** the cockpit loaded, but the grip showed grey and black patches, and the flap lever position looked wrong.
- **Grip patches:** the colour map is uniform there, so they come from shading. Probable cause (not confirmed): sky reflection on a finish that was too smooth, with uneven roughness. Grip roughness 0.43 -> 0.78, black parts 0.50 -> 0.78 and flap knob 0.48 -> 0.74, no metallic on the black parts and flap knob, roughness noise cut to 25 %, and a lower occlusion value (red channel) to weaken ambient reflection.
- **Flap lever:** argument 912 (0 = UP, 1 = DN) and the 45 degree travel are unchanged. The lever sat forward of its marks, so it was leaned 5 degrees aft; it now lines up with `UP` and `DN`.
- **Button wear (user request):** light caps with grime, fine scratches and paint rubbed to metal on edges and ribs; black caps, friction wheel and red latch with light edge wear.
- **Checks:** build checks OK, 63,994 triangles, 0 degenerate; back-face result unchanged; lever and flap sweeps repeated. This revision was not opened in ModelViewer2.

#### Revision C — upright flap knob and stick button wear (2026-12-22)
- **Status:** `RELEASED IN v1.2.0`, not tested in DCS World before the release (the user said no DCS test was needed for the knob). Rollback: `Dev/throttle_v2/voltar_revisao_b.ps1` (local, git-ignored, not yet run).
- **Flap knob (user request, from a reference photo at `DN`):** the knob is now an upright paddle with a thick top rim, a flat face and a tapered foot. It was lying flat.
- **Flap animation (node 798, argument 912):** pivot lowered to y 0.6013, z 0.1985 (radius about 80 mm, was 40 mm) and travel cut from 45 to 16 degrees, so the knob stays close to vertical at both ends and lines up with `UP` and `DN`. Argument values are unchanged. The `PNT_912` connector was compensated and stays at the same `UP` position.
- **Stick button wear (user request):** same recipe as the throttle buttons on the 8 moving buttons of mesh 46: grime, fine scratches and metal on edges and ribs for the light ones, light edge wear for the red and black ones. Geometry unchanged.
- **Textures:** `Textures/a29b_02.dds` and `a29b_02_RoughMet.dds`; only the DXT1 blocks holding button texels changed (11,828 and 2,399 blocks, all needed mip levels). The rest of both files is byte-identical.
- **Checks:** build checks OK, 63,894 triangles, 0 degenerate, back-face result unchanged, flap sweep touches only the slot; ModelViewer2 loads the file (without textures).

---

### Execution — New propeller blades, spinning and parked (Issue #25)
- **Date:** 2026-12-22, branch `fellomega/propeller-v2` (on top of `v1.1.3`). Merged in PR #30, released in `v1.2.0`.
- **Spinning blade:** new `Shapes/a29b_blade.FBX` (one blade, blurred by DCS through `3ARG_PROC_BLUR`) and three new textures: `Textures/a29b_prop_blade.dds`, `_nrm.dds`, `_RoughMet.dds`. Shape and paint were estimated from photos and drawn by script; no photo is used in the textures. The maker's decal is a plain oval because the real text is not readable.
- **Parked blades:** in `Shapes/a-29b.EDM` only mesh 12 (the old parked blades) was replaced, with the new blades feathered at 80 degrees (4,670 triangles, one added material). The upper limit of `arg 475` on node 120 went from 0.01 to 0.5, with no visible effect in DCS. Every other mesh was read back identical.
- **`A-29B.lua`:** added `propellorShapeBlurX = 0.6`.
- **Verification:** ModelViewer2 loaded the EDM without a crash (textures were not mounted there). In DCS the owner of the branch saw the blur, the feathering and the parked blades.
- **Open points:** the DCS log reports `texture 'a29b_prop_blade_flir' not found`. Full power views and a close look at the parked blades are still to be checked.
- **Caution:** `a-29b.EDM` is binary and cannot be merged by Git. Do not edit it in another branch while this one is open.

---

### Build — Centre panel instruments v1 and mirrors without an image
- **Date:** 2026-12-22
- **Status:** branch `pipo/instruments-v1`, by Pipo. Released in `v1.3.0`, after the user tried it in DCS World. Rollback: `Dev/instr_v1/voltar.ps1` (local, git-ignored).
- **User requests:** make the instruments in the middle of the front panel as close to the real ones as possible; the mirrors toggle but show no image since the last update.

#### Mirrors
- **Finding:** mirror mesh, material and Lua are identical in v1.1.3 and v1.2.0. The rendered image is linked to `a29b_mirror` only by the `mirrors` line of the aircraft livery. The last mission flown used livery `g rn 800 sqn camo`, which does not exist in the mod, and `FAB 90MIL` has no such line. The DCS log also says `no livery for cockpit_a-29b , mirrors and MFDs can be broken`. Most likely cause, to be confirmed in DCS.
- **Fix:** new `Liveries/Cockpit_A-29B/default/description.lua` (same scheme as the official F-5E and F/A-18C) links the mirrors for every aircraft livery; line added to `FAB 90MIL`; missing liveries replaced by `fab` in the two cold start missions, `ENTTO_CAS` and training M03 (only `livery_id` changed inside the `mission` file).

#### Instruments
- **References:** `embraer-super-tucano-007.jpg` (FAB-5900) and `images.jpg`.
- **Geometry:** new render node `M60` (27k triangles) with standby attitude indicator, climb gauge, display bezel, buttons, knobs, screws and aircraft number plate. 11 nodes reused, all animation arguments and clickable positions unchanged. The old parts leave `M52` and the four round screws leave `M55`. The three glasses (`M27`) have a slight dome and use the CMFD glass material, because the old one had `reflectionValue = 0`.
- **Textures:** `a29b_instr_v1{,_RoughMet,_nml,_lm}.png`, 4096 x 4096, 16 to 24 px/mm on the visible parts (was about 6.8), baked ambient occlusion and edge wear. The old number plate and the lighter rectangle were painted out of `A29_frontal_panel{,_RoughMet}.png`; the plate is now a real part.
- **Material:** the unused record 22 (`Instrument Gray`) became `A29B_instr_v1`, a copy of the `A29_instruments` record, so night lighting (argument 201) is kept.
- **Top display:** redrawn pages, kept in colour (the photo shows a green one); moving speed and altitude tapes, bank arc, pitch ladder numbered on both sides. `BFI/init.lua` was not touched. Pitch scale 0.70 mm per degree (was 1.0). The slip ball is still fixed, as before.
- **OFF flag:** `ASIOff.output` inverted in `mainpanel_init.lua`. Before, the flag moved into the window when power was available.

#### CMFDs (two large displays)
- **References:** `embraer-super-tucano-007.jpg`, `images.jpg`, `Cockpit-1-ST-scaled.jpg`.
- **Geometry:** `M53` rebuilt (15,036 -> 57,564 triangles, whole cockpit about 528k): rounded bezel with screw notches, sloped screen frame, captive mounting screws, finger ridges, concave keys, framed rockers, fluted mode knob. One unit is modelled and placed twice. Index type unchanged (`uint16`). All 28 keys, 3 rockers and the knob of each unit keep their nodes, animation arguments and positions; connectors, screen plane, glass and indicators were not touched.
- **Textures:** `a29b_cmfd_v1{,_RoughMet,_nml,_lm}.png`, 4096 x 4096. Keys are now black with a white square, as in the FAB-5900 photo (were light grey). They replace `A29_CMFD*` in the material record used only by `M53`; night lighting (argument 201) kept.
- **Checks:** all other meshes identical after read-back; 0 triangles against their normal; 0 back faces in 334,887 test rays, at rest and with controls moved; opens in ModelViewer2. Later approved in DCS.

#### Seat cushions, harness and throttle finish (2026-12-22, second round)
- **User requests:** use the stick finish on the throttle; improve any other weak 3D found.
- **Seat (front and rear):** new render node `M61` (about 21k triangles per seat) replaces four pieces of `M56` (159 triangles per seat, with belts painted on a flat cushion). Two thigh pads, centre pad and quilted back rest with piping and stitching, webbing lap belts with adjusters and tongues, crotch strap, rotary release box and red strap. Reference: `JPM7650-678x1024.jpg`. The old shoulder straps, ejection handles and seat frame were kept.
- **Seat material:** record 24 `A29B_seat_v1`, a copy of `A29B_instr_v1`, appended to the material list (24 -> 25). Textures `a29b_seat_v1{,_RoughMet,_nml,_lm}.png`, 4096 x 4096.
- **Throttle finish (reverted, see "Throttle blotches" below):** grip and black parts of `a29b_throttle_v14{,_RoughMet,_nml}.png` now use the stick values: colour 33, roughness 0.44 (was 0.78), no roughness noise, full ambient light on the grip (red channel 138 -> 251). Material uniforms were already the same on both. **To watch:** the first throttle build had roughness 0.43 and showed grey and black patches in DCS (cause never confirmed).
- **Left for later:** UFCP edges and keys; rear cockpit panel and consoles (still blurry painted textures).
- **Checks (seat and throttle round):** read-back OK, other meshes identical; 0 triangles against their normal; back faces seen in 52 of 193,600 test rays around the two seats (16 before), all in the gaps between the pads; ModelViewer2 opens it as fast as the previous file (9 s). Whole cockpit about 570k triangles. Later approved in DCS.

### Panel modules, UFC, raised console plates and side sheets

**Goal:** second round of DCS feedback: throttle blotches, plain grey plates beside the main panel, old centre modules, old UFC, thin console plates.

- **Raised plates** (EXT LT, ENG, ELECTRICAL, TRIMS, ICE/INTL LT, INRTL SEP/EXT LT, landing gear, MDP/ECS): the black plates now stand 4.7-5.3 mm proud with bevelled edges and counterbored switch holes. The black borders around EXT LT and ENG (two frames in M50) are gone.
- **Side sheets** beside the main panel under the glareshield: pressed panels, bent edge and screws, mirrored left/right with shared UVs.
- **Modules:** radio/audio, KLN 90B, ELT/PIC NAV, FUEL and autopilot rebuilt; every animated knob and button keeps its original node.
- **UFC** rebuilt; keys keep small deliberate rotations (up to about 3 degrees).
- **Materials:** `A29B_console_v1` (light 202), `A29B_console2_v1` (201), `A29B_modules_v1` (201), `A29B_ufc_v1` (489), sharing two 4096 atlases (`a29b_console_v1`, `a29b_modules_v1`). New render nodes M62-M65. Old pieces leave M48, M49, M50, M52 and M54 through their index buffers only. Cockpit triangles 569,922 -> 647,006.
- **Throttle blotches:** they appeared only with the stick finish (roughness 0.44); grey areas follow the reflection direction, not the geometry. The previously approved finish (roughness 0.78) is back.
- **Checks:** EDM read-back, back-face rays from five eye points, ModelViewer2 load. Approved by the user in DCS.

### Third round: legends, INOP tape, gear lights, levers, eyelets
- **DCS feedback on the previous round:** user approved it ("ficou tudo perfeito") and asked for the items below. Sources in `Dev/inop_v1/` (git-ignored); previous EDM kept as `Dev/instr_v1/base_panel.edm`.
- **Autopilot legends:** each word centred, by its painted pixels, on its own half of the button; HDG and ALT moved to the upper half (they sat on the divider).
- **INOP tape:** modelled masking tape with torn ends and handwriting, on the panel above the knob without function.
- **Gear lights:** the three greens and the handle used opaque materials, whose emission DCS clamps at 0.1 (`deferred/GBuffer.hlsl`), so higher values add nothing. Additive layers (`A29B_glow_*`, args 209-212, same type as the autopilot legends) now sit over them.
- **Levers:** on the left panels the pivot was 5 mm below the bushing top and the throw was 12/38 degrees, so the shaft came out of the bushing side. 37 levers on both sides now pivot at the bushing top, with a ball in the opening; left throws are even. Args unchanged; guarded levers 871 and 965 untouched.
- **TAXI switch:** red boot instead of the metal nut, as in the reference photo.
- **UFC side wheels:** panel shadow was baked into the wheel texture and turned with it. All rotating UFC, radio and fuel controls were re-baked alone.
- **Canopy cable eyelets:** the cable crossed the rim and went on behind the ring; the last stretch now drops through the hole, both sides. The two rear eyelets are 22% larger so the twin cable clears the rim.
- **Checks:** EDM read-back, back-face rays, levers rendered at both ends, ModelViewer2 load.

### Fourth round: FUEL/HYDR/BLEED guard and gear lights off state
- **Guard:** the lever of arg 871 went through the closed striped guard. The whole set (guard, base, lever) was replaced by the red one of the ELECTRICAL panel (arg 965), turned 180 degrees on the same hinge pin. Nodes, args and animation unchanged. Source: `Dev/inop_v1/build3.py`.
- **Gear lights looked dimly lit when off (seen in DCS):** the additive layers kept the 0.1 off value copied from `A29_alarms`; the four now start at 0. The lens in `Textures/a29b_gear_lamp_v13.png` was also darkened to 22% (ring untouched).
- **Handle:** the glow covers the whole plastic instead of stopping before the tip, and its red is deeper so it does not turn pink in sunlight.
- **Checks:** EDM read-back, back-face rays, guard rendered shut/open/lever thrown, ModelViewer2 load.

---

### Execution — Landing gear: tires, legs, bays, nose doors, lights and folding braces
- **Date:** 2026-12-22, branch `fellomega/landing-gear` (on top of `v1.2.0`), by FellOmega-Rep. Released in `v1.3.0`.
- **Files:** `Shapes/a-29b.EDM` and eleven new textures: `Textures/a29b_main_gear`, `a29b_nose_gear` and `a29b_gear_bay` (each with `_nrm` and `_RoughMet`), `a29b_nose_text.dds` and `a29b_nose_lamp.dds`.
- **Needs the DLL and `FM/config.lua` of the same branch**, see "Drawn landing gear struts without shaking" in `FM_INVESTIGATION.md`.

#### What changed
- **Tires:** they flatten at the ground and bulge to the sides under load, following the strut args (nose 1, left 6, right 4). Before, the round wheel sank into the ground. The tread now has grooves.
- **Main legs:** new upper cylinder, piston, swan-neck arm, torque links, side brace, brake housing and wheel. The brake hoses bend with the strut.
- **Nose leg:** new cylinder, piston, fork, torque links, drag brace, wheel, and steering cylinder with its hoses.
- **Bays:** new texture for the main and nose bays. Loose hoses and a stick were removed from the main bays.
- **Nose lights:** round housings with reflector, bulb and glass. The light sources and connectors were not moved, and the lens glow still uses `arg 208`.
- **Nose doors:** ribs, frames and hinge arms inside, and sharp warning text on the long door. The outer skin still uses `a29b_01`, so the doors follow the livery. The text is a separate decal (`a29b_nose_text`), the same for all liveries, and the old blurred text is no longer shown.

#### Folding braces: the pin was not centered
- **Report:** while the gear moves, the pin that joins the two bars of each brace is off center, on all three legs.
- **Cause (already in `v1.2.0`):** each bar was animated on its own with 3 or 4 keys, and nothing tied the two bars together. Largest distance between the bars at the pin: nose 222 mm, left 56 mm, right 26 mm. The right brace was also about 17 mm out of line with the gear down.
- **Change:** both bars now follow the solved pin position, with 72 to 78 keys per leg (nodes 4, 32, 274, 288, 203 and 221). The right brace is a mirror of the left one. On the main legs the pin moved 2 to 3.5 mm along the brace.
- **Now:** at most 0.2 mm at the shared pin over 1,060 gear positions per leg.
- **Accepted limits, near gear up:** the end pins of the main braces are off by up to 4.2 mm, otherwise the brace would go through the leg tube or the wing skin. The folded nose brace goes 35 mm above the bay ceiling, inside the fuselage.
- Leg, wheel and door movement were not changed.

#### Checks
- **Offline:** drawn tires match the approved ones; torque links, fork, steering cylinder and doors checked for contact through strut travel, steering and folding; door frames stay behind the painted skin; ModelViewer2 loads the file without a crash (textures were not mounted there).
- **In DCS:** the owner of the branch reviewed the tires, legs, bays, nose gear and braces, and approved the result.
- **Not confirmed in DCS yet:**
  - nose lights with the taxi and landing lights on, by day and at night
  - nose door text with each livery
  - wing upper skin and cockpit floor with the gear up

#### Known, not changed
- The warning text on the main gear doors is still blurred.
- Faint thin dark lines are visible on the nose piston from very close.
- **Caution:** `a-29b.EDM` is binary and cannot be merged by Git. Do not edit it in another branch while this one is open.

---

### Fix — Nose lamps did not look lit after the new landing gear
- **Date:** 2026-12-22, branch `pipo/instruments-v1`, by Pipo.
- **Report:** in DCS the landing gear light does not turn on after merging `fellomega/landing-gear`.
- **Finding:** light nodes, connectors and `lights_data` are the same as in v1.2.0. The new material `a29b_nose_lamp` kept `selfIlluminationValue = 50` (`arg 208`), but its texture has alpha 87 of 255 (`a29b_01` has 255). With `BLENDING = 1` the shader uses alpha twice, in the emissive value and in the blending, so the lamps were about 8.6 times dimmer.
- **Change:** `Shapes/a-29b.EDM`, one float at `0x2AE4`: `50 -> 430`. Same file size, look of the unlit lamps unchanged.
- **Checks:** ModelViewer2 loads the file. The user confirmed in DCS that the light works. Released in `v1.3.0`.

## MAA-1B Piranha missile (December 23, 2026)

- **Goal:** carry the Brazilian MAA-1B Piranha on the outer pylons (1 and 5), next to the existing AIM-9.
- **Files:** `missiles.lua` (new: weapon and loadout `{A29B_MAA1B}`), `entry.lua` (loads it), `A-29B.lua` (pylons 1 and 5), `weapon_system_api.lua` (panel name `MAA1B`), `Shapes/A29B_MAA1B.edm`, `Textures/af1mb_piranha_*.dds`, `ImagesGUI/A29B_MAA1B.png`.
- **3D model:** supplied kit, geometry unchanged. An `AttachPoint` connector was added at (0.075, 0.068, 0), the method DCS's own AIM-9 uses, so the body hangs under the `aero-3b` (LAU-7) rail instead of sinking into it. Two 4096 textures were reduced to 2048.
- **Trap:** the kit's Lua calls `enhanced_a2a_warhead()`, which is not available to this mod; the warhead is a plain table.
- **Performance:** a game profile scaled from DCS's AIM-9M/AIM-9X, not real data.
- **Checked:** Lua runs with stubbed DCS functions, `ModelData` has the same length as the AIM-9M, model opens in ModelViewer2, fit rendered in Blender.
- **First DCS test (December 23, 2026): rail visible, missile missing.** `dcs.log`: `Can't load lod //models/a29b_maa1b.edm ... Can't create node by name: model::TransformNode` plus garbage. Cause: our build script left out the NUL after the last name in the EDM string table. ModelViewer2 opened the file anyway, so also check `dcs.log` after adding a model. Fixed; the second test in DCS showed the missile on the rail (approved by Pipo).

### APKWS laser-guided rockets (December 23, 2026)
- **Goal:** carry the APKWS that DCS already includes. No new model or weapon: loadouts `{LAU-131 - 7 AGR-20A}` (M151) and `{LAU-131 - 7 AGR-20 M282}` on pylons 1, 2, 4 and 5 (`A-29B.lua`).
- **Why a pylon entry was not enough:** DCS declares the APKWS as an air-to-ground missile, and `weapon_system.lua` marks any missile that is not air-to-air as "no weapon". It is now handled as a rocket, with the panel names `AGR20` and `AGR20M` (`weapon_system_api.lua`).
- **Aiming:** `CalculateRocket()` lives inside `avSimplest.dll` (no source), so it is not called for this weapon. A small Lua calculation (`calculate_laser_rocket`) uses the DCS motor data and an approximate drag. The delayed CCIP release is skipped for this weapon.
- **Laser:** the existing FLIR turret already has a designator, default code 1688. The `FLIR Laser On/Off` command has no default key.
- **Checked:** the three scripts load; aiming point plausible in six test cases, below 0.1 ms per call. A run of `weapon_system.lua` with stubbed DCS functions selects, aims and fires it, single and in pairs. **Pending in DCS:** loadout, selection, launch, laser guidance. Released in `v1.3.2` with that warning.

## Livery FAC 3106 (December 23, 2026)

- Colombian Aerospace Force scheme from issue #32, painted on the existing `a29b_01` layout (`Liveries/A-29B/FAC 3106`). Approved by Pipo in DCS. Released in `v1.3.2`.

## Cockpit inventory against RAZBAM and FAB references (December 23, 2026)

- **Goal:** list what the published images of RAZBAM's abandoned A-29B show, what our cockpit has, and in which order to close the gap. Nothing was changed in the mod.
- **Rule:** RAZBAM's images are ideas only (no texture or model is copied). They show a three-display version. For layout and instrument positions the FAB photos and our current cockpit win.
- **Method:** current `Cockpit_A-29B.EDM` rendered from similar viewpoints; texture values averaged over the visible triangles of each mesh.

### Finish: measured values

| Part | Mesh | Texture | Roughness / metallic | Normal map |
| :--- | :--- | :--- | :--- | :--- |
| Tub, walls, seat shell, centre cover | 56 | `a29b_02` | 0.66 / 0.07 | none |
| Frame and sills | 40 | `a29b_frame_int` | 0.48 / 0.10 | shares `a29b_01_nrm` |
| Canopy bow and rails | 57 | `a29b_canopy_v12` | 0.49 / 0.22 | none |
| Stick and small parts | 46 | `a29b_02` | 0.50 / 0.17 | none |
| Raised plates | 51 | `a29b_plates_v13` | 0.73 / 0.11 | none |

The walls are already fairly matte in the RoughMet map. The metallic look seems to come mostly from light and dark clouds painted into the colour texture, plus the missing grain. `a29b_02` is shared by many parts, so edits must stay inside the wall areas or move to a new texture.

### Gaps

| Area | Ours today | To do |
| :--- | :--- | :--- |
| Interior paint | cloudy, blue, no grain | even blue-grey, fine grain, grime in corners, chips on edges |
| Light knobs | plain white, clip in sunlight | off-white, wear, black/white pointer line |
| Toggles and screws | bright chrome | duller metal, varied screw heads |
| Stick | near-white tube, flat dark patch at the base | dark grey tube with collars, rubber bellows boot, base plate |
| Footwells | plain floor with scratches | dark heel plates as in the FAB photo |
| Side walls | flat with painted or shallow panels | ribs, recesses, storage pocket, hoses |
| Seat, upper part | low-poly head box, blurred labels | head box, headrest, side rails, hoses, bottle, readable labels |
| Centre cover between seats | plain boxes | fabric cover with folds and fasteners |
| Canopy rails | v12, detailed on the front | latch hooks and rollers towards the rear |
| Rear cockpit | flat painted panel and consoles; no stick, throttle, pedals or displays | full 3D rebuild |

### Already present, only finish work
SALVO box, side air outlet (right), canopy handle, coiled cord, ribbed glareshield, UFC, CMFDs, raised console plates, red guards, breaker panel, seat cushions and lap belts.

### Order
1. Paint, wear and light knobs (textures).
2. Seats (one model, used twice).
3. Front details: stick boot and tube, heel plates, side walls.
4. Rear cockpit, displays modelled but off.
5. Centre cover and canopy rails.

## Front cockpit: matte paint, seat, stick, floor and side walls (December 23, 2026)

- **Status:** built in a separate copy (`Dev/paint_v2/out`, `Dev/cab_v2/out`, both git-ignored). **Approved by Pipo in DCS on December 23, 2026. Released in `v1.3.2`.**
- **Decision (Pipo):** finish the front first. The rear cockpit (seat head, panel, consoles, cover between the seats) stays as it is and will later be copied from the finished front. Only shared textures (side walls, frames, canopy) change at the rear now.

### Paint (stage 1, textures only)
- Clouds, vertical streaks and yellowish edge lines removed from the interior paint; even matte blue-grey with fine grain, small chips, scratches and grime. Shading, rivets and panel lines kept.
- Light knobs are now cream and matte. Their roughness was about 0.03 (a mirror), which is why they clipped to white in sunlight. Toggles and screws are duller.
- 20 files. In the shared DDS files only the DXT1 blocks inside the interior areas were rewritten, in every mip level. In the external model, `a29b_02` is used only by the cockpit interior and the stick.
- `a29b_plates_v13` goes from 2048 to 4096.

### New 3D parts (stages 2 and 3, front only)
- **Seat:** parachute box with rivets, canopy breakers, padded headrest, canvas top, rails, cross beams, inertia reel, shoulder harness over the back rest, cartridge tubes with printed bands, oxygen bottle and hoses, wiring, readable placards.
- **Stick:** dark tube with collars, cable and ties, bellows boot, fixed clamping frame. The boot moves with the `STICK` node; a hidden skirt keeps the opening closed at full travel (20 degrees pitch and 15 degrees roll combined, checked by calculation).
- **Floor:** dark heel plates with ribs. **Side walls:** stiffeners, clamped wire bundles, document pocket (left), air hose (right).
- One new material `A29B_cabin_v1` (`a29b_cabin_v1`, `_nml`, `_RoughMet`, `_lm`), cloned from `A29B_seat_v1`. Three new meshes (`uint16`), two on `Cockpit Base` and one on `STICK`.
- Replaced parts removed from mesh 56 (7,419 triangles) and mesh 46 (5,480). Existing `itype` values are unchanged. Cockpit total: 676,983 -> 770,724 triangles; file 33.6 -> 40.6 MB (including the canopy rail below).
- All shapes, textures and placards are original work. RAZBAM images were used only to see which parts exist.

### Checks
- Every other mesh, node and material reads back identical after the build. ModelViewer2 opened the file and kept running for 40 s without a model error. Previews rendered in Blender from the built `.EDM`.
- **DCS:** cockpit approved by Pipo. Night look and frame rate were not reported separately.

### Left canopy rail, canopy handle and cable entry
- **Removed:** the rod with springs, the blocks and the plain handle (meshes 57 and 59). FAB photos taken from the front (`Referencias/canopy`) show a different mechanism and no exposed springs.
- **New rail, from those photos:** strip with nine round holes and a bolt in each, latch bar in roller guides, four hooks, thin wiring with ties, pull loop used to close the canopy, locking pin with ring and red tag, drive housing. Small details are interpretation, because the photos are not sharp enough.
- **New handle:** base, hub, forged arm and ribbed grip, with an OPEN/LOCK placard that matches argument 129 (forward = closed, up = open). It stays on the existing `Canopy Handle` node; the rail stays on the canopy node, so it opens with the canopy (argument 26). A sweep from 0 to 90 degrees found no contact with the frame; the arm only touches the link end at 90.
- **Cable entry, both sides:** the wires ended bluntly in the wall. They now leave the last clamp, bend and enter a screwed flange with a metal ring and rubber boot, aligned to the sloped fairing.
- The last wall stiffener was shortened because its top came through the canopy sill.

## Exterior relief, spinner and exhausts (December 23, 2026)

- **Goal:** first step of the exterior upgrade, using `Referencias/A-29 scale plan.pdf` (local, not in the repository).
- **Comparison:** at the best fit (86 px/m) the side outline overlaps the plan by about 95 %. Differences: the spinner tip was about 10 cm short, the chin under the nose is up to 5 cm shallow, the cowling top is slightly high, and the dorsal fin lacks its curve into the fin.
- **Relief (`Textures/a29b_01_nrm.dds`, 4096 RGBA -> 8192 `BC5U`, same size on disk):** the old map had every panel line in place, but at about 1 of 255, so it could not be seen. Height was recovered from it and rebuilt with real depth, so it still matches the painted lines of every livery. No livery replaces this map.
- **Added from the plan:** 12 covers with screws and 10 bolts under each wing, and 3 louvres under the rear fuselage.
- **Interpretation, not in the plan:** faint flush rivet rows along wing ribs and spars and fuselage frames.
- **`Textures/a29b_01_RoughMet.dds`:** darker occlusion and more roughness inside the grooves. The EDA livery uses its own file and does not get this part.
- **`Shapes/a-29b.EDM`, render mesh 35 only:** spinner tip moved forward by up to 9.5 cm along its own tilted axis; spinner and both exhausts subdivided. 8,562 -> 17,810 triangles, 14,363 vertices, `itype` unchanged. All other objects are byte-identical, and the damage splits are untouched.
- **Notes:** the model shader rebuilds Z from X and Y and treats 128 as flat (the old map used 127). +G points down in the texture. Spinner node 119 has its own scale, so normals must be normalised again after a transform.
- **Checks:** Blender before/after renders; no inverted or degenerate faces; ModelViewer2 loads the model and stays responsive for 30 s.
- **Status:** **approved by Pipo in DCS on December 24, 2026**. **Released in `v1.3.5`.** Earlier note: installed on branch `pipo/exterior-v1`, not committed. **Pending:** test in DCS. Rollback: `Dev/backup_antes_externo_v1/`. Scripts: `Dev/ext_v1/` (both local).
- **Next:** chin and cowling outline (moves the nose gear doors too), dorsal fin curve, antennas, exhaust openings.

## Antennas, air scoop and exhaust openings (December 24, 2026)

- **Goal:** second step of the exterior upgrade. Kept apart so the first step can be tested in DCS on its own.
- **File:** `Dev/ext_v2/out/a-29b.EDM` (local), built on top of the step 1 model. Same textures, no new files.
- **From the plan:** dorsal, ventral and forward blade antennas (position, sweep, rounded tips, real aerofoil thickness), the two small fins under the tail, oval antenna bases, the GPS plate with two domes, and the air scoop on the spine.
- **Interpretation, not in the plan:** the depth of the scoop duct, blade thickness, and the raised flange around each exhaust. The flange follows the pipe section and hides the old 14-sided hole, whose vertices moved out by 7.5 %.
- **Render mesh 35 only:** 17,810 -> 28,484 triangles, 20,237 vertices. All other objects are byte-identical.
- **Notes:** the new parts reuse the texture areas of the old ones, and bases and flanges take the skin around them, so they follow each livery. The inside of the scoop uses the antenna colour. Checked with the default FAB livery only.
- **Checks:** Blender before/after renders, no face against its normal, ModelViewer2 loads the model and stays responsive for 30 s. **Not tested in DCS.**
- **Status:** **approved by Pipo in DCS on December 24, 2026**. **Released in `v1.3.5`.** Earlier note: installed on December 24, 2026 so Pipo can check everything in one session; not committed. To return to step 1 only, copy `Dev/backup_antes_etapa2/Shapes/a-29b.EDM` back. Scripts: `Dev/ext_v2/build.py`, `collar.py`.
- **Next:** chin and cowling outline, dorsal fin curve.

## Rear cockpit in 3D (December 24, 2026)

- **Goal:** the rear seat had a flat painted panel and consoles, with no stick, throttle, pedals or displays. It now repeats the approved front cockpit.
- **Method (`Dev/rear_v1/prep.py`, `build.py`):** parts of 27 front meshes copied with the measured offset (0, -1.34, +0.138) m, on the same materials. No new textures.
- **Animated:** a `REAR_COCKPIT` transform node holds copies of 330 front nodes with the same arguments, so the rear stick, throttle, pedals, switches and needles follow the front ones. Rear controls are not clickable.
- **Left out or changed:** no HUD glass, frame or camera (a plain lid closes the top of the UFCP), no front canopy handle or rail. Everything stops at the wall behind the front seat. The rear displays stay dark, because the indicators are drawn only at the front.
- **Old rear parts (mesh 56):** panel cover, pedestal and side pods removed; old consoles and floor lowered 2.2 cm, as they hid the new plates.
- **Interpretation:** the rear layout is a copy of the front, not taken from photos of a real rear cockpit.
- **Size:** about 602,000 more triangles, 964 -> 1,295 nodes, file 40.6 -> 71.1 MB. GitHub warns above 50 MB and refuses above 100 MB.
- **Checks:** every other mesh and all original nodes byte-identical; rear and front poses match for 206 arguments at four values each; ModelViewer2 loads the file and stays responsive for 38 s; Blender renders.
- **Status:** **approved by Pipo in DCS on December 24, 2026**. **Released in `v1.3.5`.** Earlier note: installed, not committed. **Pending in DCS:** `Spawn Objects`, frame rate from both seats, night lighting. Rollback: `Dev/backup_antes_etapa2/Cockpit/Shape/`.

## Livery PT-ZZM (December 24, 2026)

- Embraer demonstrator from issue 32: two-grey camouflage, shark mouth, winged diamond, blanked markings. Script `Dev/liveries_v1/zzm.py`.
- Only one photo of the right side was available. The left side mirrors it, and the wing and tailplane pattern is interpretation.
- **Status:** **approved by Pipo in DCS on December 24, 2026**. **Released in `v1.3.5`.** Earlier note: in `Liveries/A-29B/PT-ZZM` (ignored by git, needs `git add -f`). Waiting for the verdict in DCS, like PP-ZTF.

## Livery FAB 5910 "Senta a Pua" (December 24, 2026)

- Brazilian commemorative scheme from issue 32: green over grey with a wavy edge, C1 code, squadron emblem, 56 mission marks, FAB star, green and yellow rudder. Script `Dev/liveries_v1/senta.py`.
- The ostrich emblem is our own simplified drawing. "C1" sits 13 cm further aft than in the photo, so the exhaust does not cover it.
- Only one photo of the left side was available. The right side repeats it. Plain green wing tops with two stars are interpretation.
- **Checks:** Blender renders only.
- **Status:** **approved by Pipo in DCS on December 24, 2026**. **Released in `v1.3.5`.** Earlier note: in `Liveries/A-29B/FAB 5910` (ignored by git, needs `git add -f`). Waiting for the verdict in DCS.

## Livery FAE 1017, Ecuadorian Air Force (December 24, 2026)

- Digital camouflage from issue 32: green, tan and olive blocks, black nose, grey underside, "COTOPAXI" name. The issue labels the photo as Paraguay, but the aircraft reads "Fuerza Aerea Ecuatoriana". Script `Dev/liveries_v1/fae.py`.
- The fuselage and fin blocks were traced one by one from the photo of the left side. The right side mirrors it.
- **Interpretation:** the top of the wings and tailplane is not visible in the photo, so it uses a generated pattern with the same block size (9.6 cm). No national roundel was added, because none is visible.
- **Checks:** Blender renders only.
- **Status:** **approved by Pipo in DCS on December 24, 2026**. **Released in `v1.3.5`.** Earlier note: in `Liveries/A-29B/FAE 1017` (ignored by git, needs `git add -f`). Waiting for the verdict in DCS.

## Throttle clear of the ENG switches at MAX (December 24, 2026) - released in `v1.3.5`

- **Goal:** at `MAX` the grip touched the `START` switch of the ENG panel (measured gap 0 mm).
- **Change:** only the last rotation key of argument 80, on the front and rear throttle nodes (60 bytes): travel ends 4.3 degrees earlier. Script `Dev/throttle_max_v1/build.py`, based on the rear cockpit file.
- **Result:** smallest gap 8.5 mm over every position of the four switches. Seen from behind, the grip still hides part of the panel.
- **Checks:** gap measured on the mesh, Blender renders, ModelViewer2 opens it and stays responsive for 40 s. Not tested in DCS.
- **Install (DCS closed):** copy `Dev/throttle_max_v1/out/Cockpit_A-29B.EDM` over `Cockpit/Shape/`, after the rear cockpit is approved.

## Rotating beacon, nose grilles, exhaust lips and white stick grip (December 24, 2026)
- **Reported by Pipo in DCS:** the beacon lamp on the spine looked like a patterned ball and did not rotate; the nose grille was crude; the exhaust edge looked like paper; the stick grip turned white with a chrome trim switch in some liveries.
- **Causes:**
  - The lamp ball (`Sphere001`, `Material #60842`) used the aircraft paint `a29b_01`, so the whole livery sheet was wrapped around it.
  - The model has a rotating node on argument 201, but no script ever moved it. The two lights on that node were also about 150 degrees wide each, so rotation would not have been visible.
  - `Liveries/A-29B/USAFAFSOC/description.lua` replaced `a29b_02.bmp` with a 2048 px interior sheet from 2008. The current grip is mapped to a place that is a light grey panel in that sheet, while the current metal/roughness map stayed active, hence the chrome look. It is the only livery in the repository that replaced this material.
- **Changes in the exterior model** (`Dev/ext_v3/build.py`, output `Dev/ext_v3/out/a-29b.EDM`; the body mesh goes from 28,484 to 35,608 triangles):
  - Beacon: oval base, red dome (new material `a29b_beacon_glass_mat`), fixed dark core and two opposite lit windows on the rotating node. Lamp texture `a29b_beacon_lamp`, `BLENDING` 0 to 1, `selfIlluminationValue` 6 to 60. Light cones `Phi` 2.58 to 0.55, `Theta` 2.62 to 1.25, `Distance` 2.1 to 7 m.
  - Both nose grilles: 9 solid slats with rounded edges, raised frame and 6 screws each. The round lens on the right goes from 12 to 44 sides, with a rim.
  - Both exhausts: 8 mm edge with a rounded lip, fading into the inner wall over 70 mm. Outside shape unchanged.
- **Scripts:** `extlights.lua` drives argument 201 while the beacon is on (90 flashes per minute; 0 to 1 is half a turn and the head is symmetric). Its update step is now 1/50 s for smoother motion. AI aircraft keep the simple flashing from `lights_data`.
- **Stick:** the livery no longer replaces `a29b_02.bmp`, and the cockpit material was renamed to `a29b_in.bmp` (same length, 2 bytes) so that downloaded liveries cannot replace it either. Output `Dev/stick_v1/out/Cockpit_A-29B.EDM`, built on the throttle MAX fix above, so it includes it.
- **Checks:** only the intended objects differ and the node tree is identical; no reversed faces; both models open in ModelViewer2 with no model error; the light script and the livery file ran in DCS's own `lua.dll` with stand-in functions (90 half turns per minute, lamp off with the switch and without power). **Not checked in DCS:** look and brightness of the lamp, sweep of the light, order of the two transparent parts.
- **Lesson:** the string table of an `.EDM` ends with an empty entry that is only the closing zero. New strings go before it; added after it, the last one fails to load (`Invalid string index`).
- **Status:** **Released in `v1.3.5`** on December 24, 2026, after Pipo approved the release. `Dev/instalar_ext_v3.ps1` (local) stops if DCS is open and backs up to `Dev/backup_antes_ext_v3/`.

## Livery gallery (December 24, 2026)
- Pipo's in-game side views of the 10 liveries, cropped to the same framing with light tone correction: `docs/screenshots/livery-photos/`, and all together in `docs/screenshots/liveries-all.jpg`. The aircraft itself was not retouched. Script: `Dev/fotos_liveries/go.py` (local).
- `Liveries/A-29B/FAB 90MIL` has no `name` in its `description.lua` and no screenshot was supplied, so it is not in the sheet.

## Afghan cockpit side armor and fuel tank name (December 24, 2026)
- **Goal (Pipo):** the bolted armor plates beside the cockpit of the Afghan aircraft as real 3D parts, shown only with the Afghan liveries; and the fuel capacity in the name of the external tank.
- **Model (`Shapes/a-29b.EDM`):** two plates per side (front and rear cockpit), one mesh of 8,404 triangles. The outline follows the one already painted in the liveries, the plates stand 10 mm off the skin with a rounded edge, and each painted screw has a 3D head. New material `a29b_armor`, without a normal map, so that the panel relief of the fuselage is not stamped on the plate. All existing objects are byte-identical.
- **Only in two liveries:** the mesh hangs under a new visibility node on argument **1470** (visible from 0.5 to 1.1, hidden at 0). `AAF YA-1408` and `AAF 13-2006` set it with `custom_args = { [1470] = 1.0 }`, the method used by official DCS liveries. Any livery that uses the plates must also map `a29b_armor` (diffuse and `ROUGHNESS_METALLIC`), because DCS replaces textures by material name.
- **Paint (both Afghan `a29b_01.dds`):** the painted outline of the rear plates crossed the canopy sill, so the plates end just below the sill, the painted top line was removed and the top aft screw moved 16 px down on each side. Only the touched DXT blocks were rewritten.
- **Visual only:** no change to weight, drag or damage.
- **Tank (`loadout.lua`):** `A-29B TANK` is now `A-29B Fuel Tank 230 kg / 508 lb (~287 L)`. Kilograms come first because the cockpit fuel pages use them. 230.3 kg is `Weight - Weight_Empty`; the litres assume 0.803 kg/L. The CLSID is unchanged, so saved missions and loadouts keep working.
- **Checks:** the opening canopy never comes closer than 14 mm to the plates; model opens in ModelViewer2 with no model error; livery and loadout files run in DCS's own `lua.dll`. **Not checked in DCS:** plates shown and hidden when changing livery, tone of the plates against the fuselage, tank name in the loadout menu.
- **Status:** **Released in `v1.3.5`** on December 24, 2026, after Pipo approved the release. Source `Dev/armor_v1/`, installer `Dev/instalar_blindagem.ps1`, backup `Dev/backup_antes_blindagem/` (all local).

## Exterior openings, nose lamp, rear grille and pylons in 3D (December 24, 2026)
- **Goal (Pipo, from DCS screenshots):** pylon details were only painted, dark lines crossed the Afghan armor plates, the nose lamp was a picture, and the hatches, latches and vents looked poor as paint only.
- **Cause of the lines on the armor:** not the paint. The plates used the fuselage `a29b_01_RoughMet`, whose occlusion channel draws the panel lines. They now use their own flat `a29b_armor_RoughMet.png`. This corrects the previous section, which said that leaving out the normal map was enough.
- **Model (`Shapes/a-29b.EDM`):** the skin is cut where each part goes and new parts follow its curve (new meshes with the same `a29b_01` material, so every livery keeps its paint):
  - Nose: 6 cowling latches, 2 slatted cooling slots, filler door with two levers, control door, round and oval covers, round louvers on the left, twin louvers on the right.
  - Fuselage and tail: service doors with a real gap, handle, lock and screws; static ports; 7 tail panels.
  - Rear air outlet: old 6 flat fins and box replaced by a framed opening with 11 slats and a dark duct.
  - Nose lamp: reflector, bulb and glass, reusing the `a29b_nose_lamp` and `glass` materials of the landing light. It therefore glows with argument 208, like the lamps on the nose gear. The old picture disc was removed.
  - Four wing pylons, both sides: access panel with screws, two locks, connector, 3 screws. The centerline pylon is unchanged.
- **Paint:** leftovers of the 2008 drawing removed from the fuselage sides and pylons of `AAF YA-1408` and `AAF 13-2006`. Numbers, arrows, triangles and badges kept. Wings and gear doors not cleaned.
- **Size:** 269,899 triangles in the whole model, about 60,000 more than before.
- **Checks:** node tree identical, only the intended meshes changed, no reversed faces in the new parts, model opens in ModelViewer2 with no model error, both livery files run in DCS's `lua.dll`. **Not checked in DCS:** look, frame rate, lamp glow, damage.
- **Status:** **Released in `v1.3.5`** on December 24, 2026, after Pipo approved the release. Source `Dev/ext_v4/`, installer `Dev/instalar_ext_v4.ps1`, backup `Dev/backup_antes_ext_v4/` (all local).

## Afghan armor rebuilt from a photo, fin and wing openings, bulkhead behind the front seat (December 24, 2026)
- **Goal (Pipo):** the armor plates should stand out more, with 45-degree edges, a continuous arc along the bottom and real screws; the fin and wing openings were still paint only; looking back from the front seat, parts of the rear cockpit seemed to float.
- **Armor (`Shapes/a-29b.EDM`, node `AAF_ARMOR`, argument 1470):** outline, screws and warning triangles traced on Pipo's reference photo, aligned to the model with 12 common points (typical error 1 to 13 px at 340 px/m, one point 23 px). The gap between the plates was then widened by hand to clear the emergency handle. Plates stand 28 mm off the skin with bevelled edges; 14 large slotted screws per side. The thickness is estimated from the bevel width in the photo. The right side mirrors the left, because the photo shows only the left.
- **Armor texture:** new `Textures/a29b_armor_AAF.dds` (2048 px), mapped to `a29b_armor` in both Afghan liveries.
- **Emergency handle:** 3D on the left side, over the painted one, in every livery.
- **Fin:** 5 access panels, a static port and two small covers. **Wings:** gun bay doors with keyhole latches, fuel caps, access and tank panels with screws, link and case ejection louvers and slots, pylon attachment plugs. Positions come from the texture and agree with the scale plan. Parts are attached to the damage node of the skin below them.
- **Afghan paint:** old drawing leftovers also removed from the wings and belly, roundels and walkway stripes kept. **Known leftovers:** white light patches beside the 3D fin lights, and the jagged edge of the black leading-edge strip.
- **Bulkhead (`Cockpit/Shape/Cockpit_A-29B.EDM`, `COCKPIT_BULKHEAD`):** plate from the deck to the rear glareshield, with edge trim, access panel, stiffeners and screws. Uses the existing `a29b_02` material. No reference photo was used for its details.
- **Size:** 343,644 triangles in the exterior model (269,899 before); 4,582 added to the cockpit.
- **Checks:** node trees unchanged; existing cockpit meshes byte-identical; both models open in ModelViewer2; canopy clears the armor by at least 18 mm through its travel; no cockpit part crosses the bulkhead; the rear pilot's forward view renders the same. **Not checked in DCS:** look, frame rate, wing damage.
- **Status:** **Released in `v1.3.5`** on December 24, 2026, after Pipo approved the release. Sources `Dev/armor_v2/`, `Dev/bulkhead_v1/`; installer `Dev/instalar_armor_v2.ps1`; backup `Dev/backup_antes_armor_v2/` (all local).

## Crooked wing-root line, straight wing boots and engine cowling seams in 3D (December 24, 2026)
- **Reported by Pipo in DCS:** a crooked line below the armor (seen in several liveries), a pixelated edge on the black leading-edge strip, and nose covers that were still only drawn.
- **Crooked line:** it was drawn above the wing-root fairing in `Textures/a29b_01_nrm.dds` and `a29b_01_RoughMet.dds`, shared by every livery, and also in the paint of FAB 5910, FAC 3106, FAE 1017, PP-ZTF and PT-ZZM. Removed from all of them. The smooth riveted arc below it is kept.
- **Leading-edge strip:** repainted with a straight edge in the two Afghan liveries and in those same five, where it was ragged near the wing root. Position fitted to the strip of the default livery. EDA keeps its original, slightly wavy edge.
- **Nose (`Shapes/a-29b.EDM`, node 11):** the engine cowling panel seams are now real gaps with a thin rim, about 3 mm wide, on both sides. Two oval covers added below the right side. The rim samples the paint beside the old drawn line, so no livery needs changes for it. The seam across the very top of the hood is still texture, as are the outlines around the windshield base and the air intake.
- **FAE 1017:** removed a painted emergency handle that sat beside the 3D one.
- **Size:** 354,727 triangles (343,644 before).
- **Checks:** node tree and tail unchanged, only the fuselage mesh changed plus one new mesh; model opens in ModelViewer2; in the textures only the 4x4 blocks touched by the fixes were rewritten (0.1 to 1.5 percent). **Not checked in DCS.**
- **Status:** **Released in `v1.3.5`** on December 24, 2026, after Pipo approved the release. Sources `Dev/fix_v1/`; installer `Dev/instalar_fix_v1.ps1`; backup `Dev/backup_antes_fix_v1/` (all local).

## Straight panel gaps, pylon fit, wing guns, tail lines and rounder cockpit (December 24, 2026)
- **Reported by Pipo in DCS (`v1.3.5`):** a hole in the right cowling seam, crooked cowling lines that missed the windshield line, blurred text on the main gear doors, pylons that looked stuck into the wing, guns with painted holes, tail lines that were only paint, and a polygonal cockpit from outside.
- **Cause of the hole and the crooked lines:** the `v1.3.5` seams were separate parts traced over the wavy drawn lines, and the skin was cut wider than those parts. They are gone. Gaps are now cut into the skin mesh itself along straight lines, so skin and gap are one surface.
- **Model (`Shapes/a-29b.EDM`):**
  - Panel gaps, about 4 mm wide and 4.5 mm deep: cowling, windshield line, fuselage, tail, fin, rudder, stabilizers and wings. Shapes follow the scale plan; positions stay where the texture draws them, because latches, doors and all liveries follow the texture.
  - Air intake on top of the cowling rebuilt with a curved outline.
  - Four wing pylons rebuilt: rounded nose, top edge following the wing, small fillet at the joint. They no longer rise in front of the leading edge.
  - Two wing guns rebuilt: perforated jacket with 102 real holes each, inner barrel and open muzzle.
  - Glareshields, windshield and canopy arches and front seat rounded. The base of the windshield keeps its old outline.
  - Main gear doors: sharp warning text, reusing `a29b_nose_text`. The old text is hidden by sampling the clean paint beside it. The tire pressure line could not be read in the old paint of most liveries; `121 +/- 3 PSI` follows the nose door and a faint older text in `FAB 90MIL`.
  - One missing skin triangle at each wing root closed (it showed as a small white triangle).
- **Textures:** old drawn lines erased from `a29b_01_nrm.dds` and `a29b_01_RoughMet.dds` only where a real gap replaces them. No livery file changed.
- **Size:** 437,423 triangles (343,644 in the source of this build, 354,727 in `v1.3.5`).
- **Checks:** node tree and tail unchanged; existing normal map and RoughMet headers and sizes unchanged; no cracks seen in the renders; model opens in ModelViewer2 with no model error. A few narrow gap walls lean slightly inward. **Not checked in DCS:** look, frame rate, wing damage, gear and canopy movement.
- **Status:** installed locally on branch `pipo/exterior-v2`, prepared for `v1.4.0`. Source `Dev/ext_v5/`, installer `Dev/instalar_ext_v5.ps1`, backup `Dev/backup_antes_ext_v5/` (all local).

## Performance pass without quality loss: BC7 textures, lighter meshes and exterior LODs (December 24, 2026)

**Goal:** VR users reported poor performance. Reduce video memory and triangle count without visible loss.

**Textures**
- Measured in ModelViewer2: PNG textures are loaded uncompressed. All PNGs in `Cockpit/Textures` and `Textures` were converted to BC7 DDS with full mip chains, except `Textures/starsafire.png` (its size is not a multiple of 4). Materials name textures without extension, so no EDM change was needed for this.
- Eight uncompressed DDS files (five in `Textures`, three in liveries) were also converted to BC7. `a29b_gear_bay_nrm.dds` was left uncompressed because its BC7 error was the highest of the group (48 dB).
- Four one-colour light maps (`A29_frontal_panel_lm`, `A29_alarms_lm`, `a29b_seat_v1_lm`, `A29_safire_ii_lm`) are now 64 x 64, with identical content.
- Resolution of every other texture is unchanged. Measured error: about 50 to 75 dB PSNR.

**Geometry** (vertices are never moved; redundant ones are dropped within a tolerance)

| Model | Used | Triangles before | Triangles now | Largest deviation measured |
|---|---|---|---|---|
| `Cockpit_A-29B.EDM` | always | 1,376,499 | 1,132,551 | 0.05 mm |
| `a-29b.EDM` | 0 to 60 m | 437,423 | 356,492 | 0.2 mm |
| `a-29b_lod1.EDM` | 60 to 250 m | 437,423 | 187,456 | 18 mm on a few points of one mesh, 99% under 5 mm |
| `a-29b_lod2.EDM` | 250 to 1,000 m | 437,423 | 75,906 | not measured (target 20 mm) |
| `a-29b_lod3.EDM` | 1,000 to 3,000 m | 437,423 | 45,220 | not measured (target 80 mm) |
| `a-29b_lod4.EDM` | beyond 3,000 m | 437,423 | 35,719 | not measured (target about 280 mm) |

- Nodes, animation arguments, connectors, lights, materials and `itype` are identical in all files.
- A first version of the reduction covered the side consoles with a wrong triangle. The deviation check only compared old to new, so it missed this; the before/after render showed it. The tool and the check now test both directions.

**Result**
- ModelViewer2 with the cockpit: 5,009 MB of video memory before, 1,959 MB after, with the same picture. All six models load without errors.
- Not measured: FPS and frame time in DCS, on screen or in VR.
- Cost: DDS files are larger on disk than PNG, so the replaced files grew from about 710 MB to 1.2 GB.
- Status: prepared for `v1.4.0`; frame rate not measured. Undo: `Dev/otim_v1/instalar_otim_v1.ps1 -Desfazer`.

## Bent propeller after a ground strike (December 25, 2026)
- **Branch:** `pipo/systems-v1`, by Pipo. Not tested in DCS.
- **Files:** `Shapes/a-29b.EDM`, `a-29b_lod1` to `a-29b_lod4`. New render item `PROP_BENT` on a new visibility node (argument 450, visible at 1). Node 120 (parked blades) is hidden by the same argument. Same material and textures as the parked blades.
- Details, limits and test list: `FM_INVESTIGATION.md`, entry of the same date.
