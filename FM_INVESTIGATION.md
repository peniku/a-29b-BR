# A-29B Super Tucano by Pipo (DCS) — Investigação e Base de Conhecimento do Flight Model

> **Projeto:** **A-29B Super Tucano by Pipo** (`peniku/a-29b-BR`), fork evolutivo baseado no projeto original iniciado por **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).

> [!IMPORTANT]
> **LEITURA OBRIGATÓRIA PARA QUALQUER IA QUE MEXER NESTE PROJETO:**
> 1. Leia este documento inteiro antes de propor ou editar qualquer arquivo.
> 2. **Documente aqui TUDO o que for aprendido, testado, alterado ou revertido** (na Seção 8 — Diário de Testes e Alterações).
> 3. Consulte também [`AGENTS.md`](./AGENTS.md). Este arquivo é a fonte única de verdade compartilhada entre todas as IAs e desenvolvedores do projeto.

---

## 1. Arquitetura Atual do Flight Model

Ao inspecionar o repositório (`entry.lua`, `A-29B.lua`, `FM/config.lua`, `Cockpit/Scripts/Systems/` e os símbolos/strings de `bin/avSimplest.dll`), confirmou-se a seguinte estrutura:

- **Binário EFM (`bin/avSimplest.dll`):**
  - Declarado em `entry.lua` via `make_flyable("A-29B", current_mod_path..'/Cockpit/Scripts/', A29B, current_mod_path..'/comm.lua')` com `A29B[2] = 'avSimplest'`.
  - **Não existe código-fonte C++ (`.cpp`/`.h`) neste repositório**, apenas a DLL compilada (`bin/avSimplest.dll`).
  - A inspeção dos símbolos internos da DLL revela que ela implementa a classe **`ExternalFM::ExternalSFM`** (com `AeroDynamicsSystem`, `ControlSystem`, `EngineSystem`), exportando a API padrão de EFM do DCS (`ed_fm_simulate`, `ed_fm_add_local_force`, `ed_fm_add_local_moment`, `ed_fm_configure`, etc.).
  - **Descoberta-chave:** Diferente de um EFM totalmente independente baseado em tabelas completas 6-DOF, o `ExternalSFM` desta DLL **consome parâmetros no formato `SFM_Data`** (`Cx0`, `Cya`, `B`, `B4`, `Nmg`, `MinRUD`, `MaksRUD`, `ForsRUD`, `dcx_eng`, `hMaxEng`, `dpdh_m`, `dpdh_f`, `Nominal_RPM`, etc.) definidos em `A-29B.lua`, somados a `FM/config.lua`.

- **Configuração de Massa, Inércia e Suspensão (`FM/config.lua`):**
  - `center_of_mass = {-0.4697, -0.552, 0.0}`
  - `moment_of_inertia = {14056.0, 40927.0, 30700.0}` (no sistema do DCS: `{Ixx (roll), Iyy (yaw), Izz (pitch)}`)
  - Flag `debug = false` na linha 1 (pode ser usada para habilitar telemetria/debug do EFM).
  - *Anomalia lateral já identificada na suspensão:* o trem principal direito tem metade do amortecimento de compressão (`main_amortizer_direct_damper_force_factor / 2.0`, linha 278) e raio de roda diferente (`0.53` vs `0.563` do trem esquerdo, linhas 281 e 233).

- **Dados Aerodinâmicos e de Motor (`A-29B.lua`, linhas 523–779):**
  - Tabela `SFM_Data.aerodynamics` com coeficientes escalares (`Cy0 = 0.1933`, `Mzalfa = 4.355`, `Mzalfadt = 0.8`, `kjx = 2.25`, `kjz = 0.00125`, `Czbe = -0.056`) e `table_data` em função de Mach (`Cx0`, `Cya`, `B`, `B4`, `Omxmax`, `Aldop`, `Cymax`).
  - Tabela `SFM_Data.engine` e `extended` (`thrust_max` com `17000 N` ao nível do mar de 0 a 400 KCAS, `TSFC_max`, `rpm_throttle_responce`, `thrust_rpm_responce`).

- **Sistemas em Lua (`Cockpit/Scripts/Systems/`):**
  - `avionics.lua`: apenas controla indicadores de trim e luz de cautela do `AutoRudder` (`MAN_RUD_T`), não aplica forças de voo.
  - `engine.lua`, `autopilot.lua`, `flaps.lua`, `brakes.lua`, `airbrake.lua`: interface de comandos e cockpit; a física de voo em si está na `avSimplest.dll` + parâmetros de `A-29B.lua` e `FM/config.lua`.

---

## 2. Investigação 1 — "Túnel de Vento" (A-4E-C vs A-29B) e Influência do Modelo 3D

**Pergunta:** *O A-4E-C foi feito em túnel de vento e o A-29B não tem túnel de vento (o formato dele não implica nada em como ele responde ao voo)? Isso é verdade ou boato?*

### Conclusão: **Meia-verdade com um ponto técnico muito importante**

1. **Sobre o formato 3D (`.EDM`):**
   - **No DCS World, NENHUM avião — nem o A-4E-C, nem os módulos oficiais da Eagle Dynamics, nem o A-29B — usa a geometria 3D (`.EDM`) para simular aerodinâmica em tempo real.**
   - O arquivo `.EDM` (`Shapes/a-29b.EDM`) serve apenas para renderização visual e colisão (`A-29B-collision.EDM`). O DCS não roda túnel de vento virtual / CFD sobre a malha 3D. Portanto, a frase *"o formato 3D não implica nada na resposta de voo"* é **verdadeira para qualquer aeronave no DCS**.

2. **Onde está a diferença real entre o A-4E-C e este A-29B:**
   - **Community A-4E-C:** O EFM em C++ do A-4E-C foi construído usando **tabelas aerodinâmicas (lookup tables) extraídas de relatórios reais de túnel de vento da NASA/Douglas** para o A-4 Skyhawk (curvas reais de $C_L$, $C_D$, $C_m$, $C_n$, $C_l$ variando com $\alpha$, $\beta$, Mach, deflexão de superfícies, slats, etc.) e ajustado com feedback de pilotos reais de A-4.
   - **Este A-29B:** **Não utiliza dados de túnel de vento do A-29B** (que são dados proprietários/restritos da Embraer, diferentemente dos relatórios públicos antigos da NASA para o A-4). Ele utiliza um **`ExternalSFM`** (`avSimplest.dll`) alimentado por parâmetros simplificados (`SFM_Data` em `A-29B.lua`), estimados e ajustados manualmente.

---

## 3. Investigação 2 — Giro no Próprio Eixo ao Aplicar Rudder (Yaw Spin)

**Sintoma:** *Ao aplicar rudder (leme), o avião começa a girar continuamente em torno do próprio eixo.*

### Causas Raiz Identificadas

1. **Momento de inércia em yaw (`Iyy`) muito superdimensionado em `FM/config.lua`:**
   - Em `FM/config.lua` (linha 106):
     ```lua
     moment_of_inertia = {14056.0, 40927.0, 30700.0}
     ```
   - No DCS, o eixo Y é o eixo vertical (yaw). Um valor de `Iyy = 40.927 kg·m²` é extremamente alto para um turboélice leve de ~3.356 kg vazio (a título de comparação, é mais da metade da inércia de um caça a jato como o F-16).
   - Com inércia rotacional muito alta, uma vez que o avião adquire velocidade angular em yaw ($\omega_y$), **ele carrega muito momento angular e demora muito para parar de girar**, especialmente se o amortecimento aerodinâmico for fraco.

2. **Baixa estabilidade direcional e ausência de amortecimento completo em yaw no `ExternalSFM`:**
   - Em `A-29B.lua` (linha 532), o único parâmetro direcional exposto no `SFM_Data` é:
     ```lua
     Czbe = -0.056
     ```
   - O `SFM_Data` não possui tabelas completas de derivadas laterais-direcionais ($C_{n\beta}$ de estabilidade direcional, $C_{nr}$ de amortecimento de taxa de guinada, $C_{l\beta}$ de efeito diedro / acoplamento yaw-roll).
   - Em um avião real, dar rudder gera derrapagem ($\beta$), que imediatamente cria: (a) momento restaurador da deriva ($C_{n\beta}$), (b) amortecimento proporcional à velocidade de giro ($C_{nr}$), e (c) rolagem induzida pelo efeito diedro ($C_{l\beta}$). Sem essas derivadas bem modeladas (conforme também relatado nas Issues #118 e #119 do repositório original `luizrenault/a-29b-community`), o rudder atua quase como um "motor de giro" puro em torno do eixo vertical.

3. **Efeito de *prop wash* no rudder implementado na DLL (`avSimplest.dll`):**
   - O changelog (v0.5.5) registra a adição de *"Rudder and Elevator prop wash effect"*. Quando o prop-wash gera momento de guinada no leme sem o devido amortecimento aerodinâmico ($C_{nr}$) — especialmente em baixa velocidade ou alto AoA — a aeronave entra em rotação contínua no próprio eixo ("pião" / *flat spin* artificial).

---

## 4. Investigação 3 — Subida Vertical Travando no Ar Antes de Cair (Stall Freeze / "Modo Drone")

**Sintoma:** *Ao subir verticalmente em linha reta, antes de começar a cair, o avião "trava" (congela/paira) no ar e só depois cai.*

### Evidências Confirmadas no Projeto e Comunidade
- **Já documentado no `README.md` (linha 215):**
  > `- Stall is weird (freezes in space), same when flying inverted, on apex of looping, etc.`
- **Já reportado na comunidade (`luizrenault/a-29b-community`, Issue #141):**
  > *"Aeronave se comportando como drone nas velocidades de stall e em solo com potência aplicada"*

### Causas Raiz Identificadas

1. **Comportamento do `ExternalSFM` / SFM próximo de velocidade zero ($V \to 0$) e pitch $\pm 90^\circ$:**
   - No ápice de uma subida vertical (ou topo de um looping), a velocidade aerodinâmica cai para próximo de `0 kt` e o ângulo de arfagem passa por $+90^\circ$.
   - Modelos simplificados tipo SFM / `ExternalSFM` sofrem com dois problemas clássicos nessa região:
     1. **Singularidade / proteção anti-`NaN` em $V \approx 0$:** O cálculo de $\alpha = \operatorname{atan2}(-v_y, v_x)$ e $\beta = \arcsin(v_z / V)$ fica indefinido quando $V \to 0$. Para evitar crash/NaN, o código costuma travar/zerar forças ou momentos aerodinâmicos abaixo de uma velocidade mínima, ou sofrer **gimbal lock** em Euler pitch = $\pm 90^\circ$, fazendo a atitude "congelar" brevemente no espaço até a gravidade acelerar o avião para trás/baixo.
     2. **Ausência de dinâmica real de pós-estol:** Em `A-29B.lua` (linhas 595–617), a tabela `SFM_Data` apenas define `Aldop = 18°` e `Cymax = 1.7771` em baixa velocidade (`0` a `110 kt`), sem curva de pós-estol (queda de $C_L$ e aumento de $C_D$ para $\alpha$ de $18^\circ$ até $90^\circ$/$180^\circ$) e sem momento de picada (*pitch-down*) nem queda natural de asa (*wing drop*).

2. **Empuxo estático alto e constante em `0 KCAS` + Prop-wash:**
   - Em `A-29B.lua` (linha 678), `extended.thrust_max` entrega `17000 N` constantes de `0 KCAS` até `400 KCAS` (mesmo sem queda realista de empuxo com velocidade de avanço da hélice ou de potência com altitude baixa). Somado ao prop-wash artificial sobre profundor/leme em velocidade quase nula, o avião perde a transição natural de perda de controle no ápice e "pendura" como um drone antes da gravidade vencer e derrubar o nariz.

---

## 5. O Que Pode Ser Ajustado Aqui vs. O Que Exige o Código C++

| Aspecto | Ajustável só com Lua (`A-29B.lua` / `FM/config.lua`)? | Requer código-fonte C++ (`avSimplest.dll`)? |
| :--- | :---: | :---: |
| Momento de inércia (`Ixx, Iyy, Izz`) e CG (`FM/config.lua`) | **Sim** (testar redução de `Iyy` e `Izz`) | Não |
| Estabilidade direcional básica (`Czbe`), `kjx`, `kjz`, `Aldop`, `Cymax`, tabela de empuxo (`A-29B.lua`) | **Sim** (efeito depende de quanto o `ExternalSFM` lê cada campo) | Parcialmente |
| Assimetria do trem de pouso direito/esquerdo (`FM/config.lua`) | **Sim** | Não |
| Amortecimento de yaw ($C_{nr}$), acoplamento yaw-roll ($C_{l\beta}$), intensidade do prop-wash | **Não** | **Sim** |
| Correção definitiva do "congelamento no ar" em $V \to 0$ / pós-estol / gimbal lock | **Não** (só mitigável parcialmente) | **Sim** |

### Próximos Passos Sugeridos de Diagnóstico
1. **Confirmar se o código-fonte C++ da `avSimplest.dll` está disponível** (sem ele, só conseguimos mitigar via `FM/config.lua` e `A-29B.lua`, não corrigir a física interna de pós-estol/gimbal lock/prop-wash).
2. **Testar `debug = true` em `FM/config.lua`** no DCS para visualizar em tempo real `Alpha`, `Beta`, `wx/wy/wz`, `Fx` e confirmar exatamente quais variáveis do `A-29B.lua` alteram o comportamento do `ExternalSFM` em voo.
3. **Experimento controlado em Lua:** testar redução de `moment_of_inertia` (especialmente `Iyy`) em `FM/config.lua` e ajuste de `Czbe` em `A-29B.lua` para medir o impacto direto no giro de rudder.

---

## 6. Código-Fonte da `avSimplest.dll` e Caminhos Alternativos

### Onde está o código-fonte da `avSimplest.dll`?
- O código-fonte C++ da `avSimplest.dll` **não é público no GitHub** (`luizrenault/a-29b-community` distribui apenas os binários compilados `bin/avSimplest.dll` e `bin/avSimplestRadio.dll`).
- O próprio `README.md` (linha 8) esclarece a política do autor (**Luiz Renault**):
  > *"All aircraft systems implemented in C++ can be freely used in other non-paid public open-source DCS World Modules on request."*
- **Como solicitar acesso:**
  1. Pelo repositório oficial no GitHub: `https://github.com/luizrenault/a-29b-community` (abrindo issue ou entrando em contato com `luizrenault`).
  2. Pelo tópico oficial no fórum da Eagle Dynamics: `https://forums.eagle.ru/topic/265017-a-29-super-tucano/`.

### Detalhe Crítico de Arquitetura: O que mais está dentro da `avSimplest.dll`
A `avSimplest.dll` **não contém apenas o Flight Model (`ExternalFM::ExternalSFM`)**. Conforme `Cockpit/Scripts/device_init.lua`, ela também fornece os dispositivos C++ do cockpit:
- `avSimplestMFD` / `ccSimplestMFD` (CMFDs esquerdo e direito)
- `ccSimplestHUD` (HUD)
- `avSimplestWeaponSystem` (sistema de armamentos)
- `avSimplestFLIR` (FLIR)
- `LR::avSimplestILS` (ILS)

### Alternativa caso não consiga o código-fonte: DLL de EFM separada
No DCS World, é possível **desacoplar o Flight Model dos aviônicos** sem perder a `avSimplest.dll`:
- Em `entry.lua`, pode-se declarar duas DLLs em `binaries = { 'avSimplest', 'A29B_EFM' }` e apontar `A29B[2] = 'A29B_EFM'` no `make_flyable(...)`.
- A `avSimplest.dll` continuaria carregando os aviônicos/cockpit, enquanto uma nova DLL `A29B_EFM.dll` (escrita em C++ a partir do `ED_FM_Template` oficial do DCS ou de bases open-source como Community A-4E-C / OV-10A) implementaria um EFM 6-DOF limpo apenas para as callbacks `ed_fm_*`.
- *Ressalva a validar antes:* confirmar se algum dispositivo de cockpit na `avSimplest.dll` depende de chamadas internas diretas ao `ExternalSFM` (ou se tudo é lido via `base_data` / `param_handle` padrão do DCS).

---

## 7. Engenharia Reversa vs. Reconstrução Limpa (Status: Projeto Original Abandonado)

### Lua vs. C++ (DLL)
- **Arquivos `.lua` (`A-29B.lua`, `FM/config.lua`, `Cockpit/Scripts/`):** Já são **código-fonte aberto em texto puro** — não precisam de engenharia reversa; podemos ler e editar tudo diretamente.
- **Binário `bin/avSimplest.dll` (C++ compilado, ~428 KB):** É onde está a lógica de física (`ExternalFM::ExternalSFM`) e também os dispositivos de aviônicos.

### Por que NÃO vale a pena fazer engenharia reversa da `avSimplest.dll`
1. **Complexidade e fragilidade:** Descompilar C++ otimizado (ex.: Ghidra/IDA) e tentar recompilar uma DLL compatível com o DCS exigiria reconstruir headers internos não documentados da Eagle Dynamics (usados por `avSimplestMFD`, `ccSimplestHUD`, `avSimplestFLIR`, `avSimplestWeaponSystem`, `LR::avSimplestILS`). Qualquer divergência de ABI causa crash imediato no DCS.
2. **Não precisa mexer nela para ter um Flight Model novo:** A API de EFM do DCS (`wHumanCustomPhysicsAPI_ImplementationDeclare.h`) é **pública e oficial** (vem na própria pasta `API/` do DCS World) e é independente dos aviônicos.

### Estratégia Recomendada (Passo a Passo)
1. **Teste rápido de desacoplamento (5 minutos):** Testar em `entry.lua` trocar `make_flyable("A-29B", ..., A29B, ...)` por `nil` no 3º parâmetro (usando temporariamente o SFM nativo do DCS), mantendo `'avSimplest'` em `binaries`.
   - **Se o cockpit/HUD/CMFDs/FLIR continuarem funcionando:** fica provado que os aviônicos da `avSimplest.dll` **não dependem** do `ExternalSFM` interno, liberando o caminho 100% limpo para criar uma `A29B_EFM.dll` própria.
2. **Caminho A (Definitivo — EFM próprio em C++):** Manter `avSimplest.dll` intacta só para aviônicos e criar `A29B_EFM.dll` limpa em C++ (com aerodinâmica 6-DOF de turboélice, pós-estol real sem congelar em $V \to 0$, amortecimento em yaw $C_{nr}$ e acoplamento yaw-roll $C_{l\beta}$).
3. **Caminho B (Rápido — Ajustes em Lua):** Se quiser testar melhorias imediatas antes de escrever C++, ajustar `moment_of_inertia` e suspensão em `FM/config.lua` + `SFM_Data` em `A-29B.lua` (com `debug = true` em `FM/config.lua` para observar os números em tempo real no DCS).

---

## 8. Diário de Testes e Alterações (Changelog de Engenharia)

### Teste #1 — Validação de Desacoplamento entre Aviônicos (`avSimplest.dll`) e Flight Model
- **Data:** 2026-12-18
- **Status:** `SUBSTITUÍDO PELO TESTE #2` (usuário solicitou implementar a solução completa antes de testar no DCS)
- **Descoberta da Auditoria de Cockpit/Lua (`Cockpit/Scripts/**`):**
  - **Confirmado:** Nenhum script Lua do cockpit depende de `param_handle` proprietário da `avSimplest.dll` para o Flight Model. Toda a comunicação de instrumentos (HUD, CMFDs, EICAS, BFI, UFCP, FLIR, ILS, armas) flui por `sensor_data` (`get_base_data()`), `BASE_SENSOR_*`, `iCommand*` padrão do DCS e draw arguments (`0, 3, 5, 9, 10, 11, 12, 15, 16, 17, 407`), além de `LEFT_BRAKE_PEDAL` / `RIGHT_BRAKE_PEDAL` (opcionais em `mainpanel_init.lua`).
  - **Contrato exato do EICAS (`Cockpit/Scripts/Systems/CMFD/eicas.lua`):** `sensor_data.getEngineLeftRPM() * 100` alimenta o torque com `64.6% -> 0% TQ`, `84.0% -> 10% TQ`, `100.0% -> 100% TQ`. `getEngineLeftTemperatureBeforeTurbine()` alimenta T5 (`* 1.067`, verde `< 860 °C`).

---

### Teste #2 — Novo EFM 6-DOF Independente (`bin/A29B_EFM.dll`) + Correções em `FM/config.lua` e `entry.lua`
- **Data:** 2026-12-18
- **Status:** `PRONTO PARA TESTE NO DCS`
- **Objetivo:** Substituir o `ExternalSFM` legado da `avSimplest.dll` por um EFM 6-DOF próprio, aberto e compilável em C++ (`FM/src/A29B_EFM.cpp` -> `bin/A29B_EFM.dll`), mantendo `avSimplest.dll` carregada intacta para os aviônicos (HUD, CMFDs, FLIR, ILS, armas).
- **Arquivos criados/alterados:**
  1. **`FM/src/A29B_EFM.cpp`** (novo): EFM 6-DOF completo do A-29B Super Tucano (EMB-314 / PT6A-68C), compilado contra os headers oficiais do DCS World (`Y:\DCS World\API\include`):
     - **Correção do giro no eixo com rudder:** Estabilidade direcional realista (`Cn_beta = 0.155`), forte amortecimento de guinada (`Cn_r = -0.48` + piso de amortecimento em baixa velocidade), autoridade equilibrada de leme (`Cn_dr = 0.060`), acoplamento diedro yaw-roll (`Cl_beta = -0.095`) e *prop-wash* fisicamente limitado na cauda.
     - **Correção do travamento no ar na subida vertical / estol:** Aerodinâmica 100% vetorial em eixos do corpo (imune a *gimbal lock* em ±90° de pitch e sem travamento/NaN em `V -> 0`), modelo contínuo 360° de estol e pós-estol com momento natural de picada na recuperação, e empuxo realista do PT6A-68C de 1.600 shp (~11,9 kN estático máx., `T/W ≈ 0,31`, nunca paira como drone).
     - **Integração completa de sistemas:** Motor (Ng/Np/Torque/T5/FF alinhados ao `eicas.lua`, start/cutoff `309/310/311/313`), trem de pouso (`68/430/431`), flaps (`72/145/146`, arg `9/10`), freio aerodinâmico (`73/147/148/10025`), freios diferenciais e parking brake (`74/75/855/2101/2112/2113` + `LEFT/RIGHT_BRAKE_PEDAL`), NWS com atenuação por velocidade, trim 3 eixos (`93-99/215`), piloto automático básico (`386/389/408/427/428`), efeito solo, `ed_fm_make_balance` e telemetria `ed_fm_debug_watch` (`Ctrl+Pause`).
  2. **`FM/src/build.ps1`** (novo): Script PowerShell para recompilar `bin/A29B_EFM.dll` via `zig c++` (x64 Windows, linkagem estática sem dependências externas).
  3. **`FM/src/test_physics.cpp`** (novo): Suíte de testes físicos offline (step de rudder + release, subida vertical passando por `V = 0`, contrato PT6A-68C/EICAS).
  4. **`FM/config.lua`**:
     - `moment_of_inertia` ajustado de `{14056.0, 40927.0, 30700.0}` para `{5800.0, 14500.0, 11500.0}` (realista para 3.356 kg vazio; reduz drasticamente a inércia de yaw que alimentava o giro no rudder).
     - Corrigida assimetria do trem principal direito: removido `/2.0` do `amortizer_direct_damper_force_factor` e `wheel_radius` igualado de `0.53` para `0.563`.
  5. **`entry.lua`**:
     - `binaries = { 'avSimplest', 'A29B_EFM' }`
     - `A29B[2] = 'A29B_EFM'` e `make_flyable("A-29B", current_mod_path..'/Cockpit/Scripts/', A29B, current_mod_path..'/comm.lua')`.
     - *Reversão rápida:* mudar `A29B[2]` para `'avSimplest'` volta ao EFM legado; trocar `A29B` por `nil` no `make_flyable` testa SFM nativo.
- **Checklist para validar no DCS:**
  1. Avião carrega sem crash; HUD, CMFDs (incluindo EICAS Torque/Ng/Np/T5/Fuel), UFCP, FLIR e armas funcionam normalmente?
  2. Em voo de cruzeiro, aplicar **rudder forte e soltar**: a guinada estabiliza e amortece rápido sem ficar girando no próprio eixo?
  3. **Subida vertical em linha reta (90°)** até perder velocidade: ele desacelera continuamente até `V = 0` e cai/abaixa o nariz naturalmente sem "travar" no ar?
  4. **Taxi, decolagem, flaps, trem de pouso, freios diferenciais e pouso** respondem de forma suave e simétrica?
  5. Pressionar **`Ctrl+Pause`** (Info Bar) para ver a telemetria `A29B_EFM` em tempo real se quiser ajustar algum ganho fino (taxa de rolagem, sensibilidade de pitch, velocidade máxima, etc.).
- **Verificação Offline Concluída (2026-12-18):**
  - `bin/A29B_EFM.dll` compilada com sucesso (`239.104 bytes`, x64 Windows PE DLL, sem dependências externas faltando) e validada via carregamento dinâmico x64 (`ctypes.WinDLL`: `DLL LOADED OK`).
  - `FM/src/test_physics.cpp` — **7/7 testes PASS**:
    - *Rudder step + release:* 1,5s de leme direito total → `beta = -26,31°`; 3,0s após soltar o pedal → `|wy| = 0,622°/s`, `|beta| = 0,630°` (amortecimento limpo, sem giro infinito).
    - *Subida vertical (+90° pitch) com potência máxima:* desacelera suavemente passando por `V = 0` até cair (`min_vx = -5,02 m/s`, `0 NaNs`, sem congelar/pairar).
    - *Motor PT6A-68C / EICAS:* Idle `Ng = 64,6%` (`0 N`), Máx `Ng = 99,9%` (`11.886 N` estático, `T/W ≈ 0,31`).
- **Instalação no DCS World (2026-12-18):**
  - Criada Junction NTFS: `M:\Saved Games\DCS\Mods\aircraft\A-29B` → `E:\Projetos\a-29b-BR`.
  - Qualquer alteração em Lua ou recompilação de `bin/A29B_EFM.dll` feita neste repositório já reflete automaticamente no DCS sem precisar copiar arquivos.
- **Resultado observado no DCS (Tentativa 1 — 18:27):**
  - Ambas as DLLs (`avSimplest.dll` e `A29B_EFM.dll`) carregaram sem erro; dispositivos de cockpit (VUHF1, VUHF2, ILS, CMFDs, HUD) e shaders (`mirror_material.fx`) finalizaram às `18:27:11`.
  - Após `18:27:11`, o DCS travou em `Spawn Objects` com 1 núcleo de CPU em 100% (`12,7%` total) sem avançar.
- **Ajuste aplicado (Tentativa 2 — 18:34):**
  - Removidos de `FM/src/A29B_EFM.cpp` os callbacks opcionais ausentes no `ED_FM_Template` oficial (`ed_fm_make_balance`, `ed_fm_wind_vector_field_*`, `ed_fm_LERX_vortex_update`, `ed_fm_pop_simulation_event`, `ed_fm_push_simulation_event`).
  - Adicionado trace leve em `M:\Saved Games\DCS\Logs\a29b_efm_trace.log` (`DLL_PROCESS_ATTACH`, `ed_fm_configure`, `ed_fm_*_start*`, 3 primeiros `ed_fm_simulate`, `ed_fm_release`) e recompilada `bin/A29B_EFM.dll`.
- **Resultado observado no DCS (Tentativa 2 — 18:48):**
  - **SUCESSO!** `a29b_efm_trace.log` confirmou `DLL_PROCESS_ATTACH` → `ed_fm_configure` → `ed_fm_hot_start` → `ed_fm_simulate #1..#3 (dt=0.00600)` rodando perfeitamente no DCS 2.9 ao lado da `avSimplest.dll`.
  - O travamento anterior em `Spawn Objects` foi causado por um dos callbacks opcionais removidos na Tentativa 2.
- **Empacotamento e Release `v0.8.1-efm` (2026-12-18):**
  - Removido o trace hardcoded (`M:\Saved Games\DCS\Logs\a29b_efm_trace.log`) de `FM/src/A29B_EFM.cpp` e recompilada a DLL limpa de release.
  - Atualizada versão em `entry.lua` para `"0.8.1-efm"`.
  - Criado documento consolidado `RELEASE_NOTES_v0.8.1-efm.md` com resumo completo das correções e guia de instalação/testes.
  - Subido para `origin` (`peniku/a-29b-BR`) e publicada a Release `v0.8.1-efm` com `A-29B-v0.8.1-efm.zip`.

---

### Teste #3 — Correção de Sensibilidade Excessiva nos Comandos + Técnicas de Estabilidade do A-4E-C (Issue #7)
- **Data:** 2026-12-18
- **Status:** `APROVADO EM VOO NO DCS` (ativo via Junction em `M:\Saved Games\DCS\Mods\aircraft\A-29B`; feedback do usuário: *"essa versão com esse flight model ficou boa demais"*)
- **Sintoma reportado na `v0.8.1-efm`:** *"Se você dá input, o avião fica maluco, parece que ele recebe muito input."*
- **Causa raiz identificada (`FM/src/A29B_EFM.cpp`):**
  - As derivadas aerodinâmicas (`Cm_de = 0.98/rad`, `Cl_da = 0.175/rad`, `Cn_dr = 0.060/rad`) são definidas **por radiano** (`57,3°`), mas estavam sendo multiplicadas direto pelo input normalizado `[-1..+1]` **sem multiplicar pelo ângulo máximo real de deflexão das superfícies (~20° = 0,35 rad)** — resultando em **3x a 4x autoridade excessiva** (ex.: taxa de rolagem teórica de `427°/s` e pitch tentando puxar `78°` de AoA a 250 KCAS).
- **Melhorias aplicadas em `FM/src/A29B_EFM.cpp` (combinando correção de radianos + arquitetura do EFM do `A-4E-C`):**
  1. **Deflexões físicas em radianos:** `MAX_ELEV_RAD = ±20°`, `MAX_AIL_RAD = ±20°`, `MAX_RUD_RAD = ±25°` aplicados antes das derivadas (`Cm_de = 0.88/rad`, `Cl_da = 0.175/rad`, `Cn_dr = 0.068/rad`).
  2. **Atuadores com limite de taxa (*rate-limited*):** inspirados no `Actuator` do A-4E-C (`5.5/s` pitch/yaw, `7.0/s` roll), eliminando trancos instantâneos no manche.
  3. **Atenuação por pressão dinâmica (*q-limiting*):** acima de ~165 KCAS (`q > 4500 Pa`), a deflexão máxima de profundor/leme/aileron endurece progressivamente (até `-42%` em pitch / `-45%` em leme a 300 KCAS), simulando comandos mecânicos reais.
  4. **Amortecimento filtrado de $\dot{\alpha}$ (`Cm_adot = -6.0`) e $\dot{\beta}$ (`Cn_bdot = +0.08`):** `MovingAvg<10>` + supressão em solo (`V < 25 m/s`), idêntico ao `FlightModel.cpp` do A-4E-C — deixa o nariz firme e sem *porpoising*.
  5. **Rotação de momentos *Stability → Body axes*** (clamped `±45°`), igual ao `FlightModel.cpp:258-261` do A-4E-C.
- **Verificação Offline Concluída (`bin/A29B_EFM.dll`, 240.128 bytes — 8/8 PASS):**
  - *Rudder cheio (1,5s) + solto (3,0s):* derrapagem controlada `-12,73°`, taxa inicial `-11,29°/s`, amortecimento limpo para `|wy| = 0,023°/s` e `|beta| = 0,157°`.
  - *Roll cheio a 250 KCAS:* **`131,6°/s`** (era `427°/s`!).
  - *Subida vertical (+90°) e PT6A-68C/EICAS:* 100% PASS (`0 NaNs`, `Ng 64,6% -> 99,9%`, `11.886 N`).
- **Como reverter em 1 comando caso fique ruim:**
  ```powershell
  git checkout v0.8.1-efm -- FM/src/A29B_EFM.cpp FM/src/test_physics.cpp bin/A29B_EFM.dll
  ```




### Investigação #3 — Viabilidade de melhorar o 3D do cockpit (2026-12-18)
- **Objetivo:** Saber se dá para suavizar o arco do canopy, que aparece "quadriculado" visto do assento. Só leitura; **nenhum modelo foi alterado**.
- **Descobertas:**
  - Não há fonte 3D (`.blend`/`.max`) no repositório, só os `.EDM` compilados.
  - `Cockpit/Shape/Cockpit_A-29B.EDM` é EDM versão 10, sem criptografia. Um script próprio leu 60 malhas (~108 mil triângulos) e o Blender 4.2 renderizou seis delas.
  - Blocos de malha: `uint32 nVerts`, `uint32 stride`, `float32[nVerts*stride]`, `uint8 tipoÍndice`, `uint32 nÍndices`, 4 bytes, índices.
  - Arco/moldura do canopy: offset `0x4c486`, 1.125 vértices, stride 15, 1.098 triângulos. Vidro: `0x5e62d`, 596 triângulos. Laterais e moldura do para-brisa: `0x417dc`, 646 triângulos.
  - Causa do aspecto "quadriculado": poucos segmentos na curva (geometria), não textura.
- **Não verificado:** regravar o EDM e carregá-lo no DCS. Nenhum exportador EDM foi encontrado nas pastas verificadas.
- **Próximo passo:** subdividir/suavizar só as três malhas acima e regravar numa cópia do EDM, mantendo backup do original (a pasta é junction ativa no DCS).

---

### Batch Fix — EFM Moments, Gear WOW Interlock & Cockpit Param Bridge (Issues #12, #13, #14, #18, #19)
- **Date:** 2026-12-19
- **Files modified:**
  - `FM/src/A29B_EFM.cpp` & `bin/A29B_EFM.dll`
  - `FM/src/test_physics.cpp`
  - `Cockpit/Scripts/mainpanel_init.lua`
  - `Cockpit/Scripts/Systems/gear.lua`
  - `Cockpit/Scripts/Systems/flaps.lua`
- **Changes:**
  1. **Stability → Body Moment Rotation Signs (#12):** Fixed inverted sine terms in `compute_aerodynamics`:
     `Mx = Mx_stab * cos_ar + My_stab * sin_ar` and `My = My_stab * cos_ar - Mx_stab * sin_ar`. Added unit test (Test 5) verifying right roll at +12° AoA produces negative `dMy`.
  2. **Landing Gear Weight-on-Wheels (WOW) Interlock (#13):** Blocked `CMD_GEAR_TOGGLE` and `CMD_GEAR_UP` retraction when `S.wow_nose || S.wow_left || S.wow_right` is true; `CMD_GEAR_DOWN` is always allowed. Added unit test (Test 6).
  3. **Single Source of Truth for Gear & Flap Levers (#14):** `A29B_EFM.cpp` now publishes `EFM_READY`, `EFM_GEAR_TARGET`, and `EFM_FLAPS_TARGET` via `cockpit_param_api`. `gear.lua` and `flaps.lua` send commands to the EFM and sync the 3D cockpit levers (`arg 821`, `arg 912`) from the DLL state at 50 Hz (automatically reverting the gear lever if WOW blocks retraction). Removed unused `nil` `Keys.PlaneFlaps*Hotas` branches in `flaps.lua`.
  4. **3D Cockpit Stick & Pedals Animation (#18, #19):** `A29B_EFM.cpp` publishes `EFM_STICK_PITCH`, `EFM_STICK_ROLL`, and `EFM_RUDDER_PEDAL` in `[-1.0, +1.0]`. Updated `mainpanel_init.lua` gauges (`arg 3` Pitch `output = {1, -1}`, `arg 2` Roll `output = {-1, 1}`, `arg 4` Rudder `output = {-1, 1}`, all `input = {-1, 1}`) to replace the old `{-100, 100}` SFM scale and inverted stick signs.
- **Status:** Compiled (`bin/A29B_EFM.dll`) and unit-tested (`test_physics.cpp` — 6/6 tests); awaiting in-flight verification in DCS 2.9.

---

### Performance & Aerodynamic Calibration Against Real A-29B / PT6A-68C Specs (Issue #7)
- **Date:** 2026-12-19
- **Files modified:**
  - `FM/src/A29B_EFM.cpp` & `bin/A29B_EFM.dll`
  - `FM/src/test_physics.cpp`
  - `A-29B.lua`
- **Discrepancies fixed:**
  1. **Low-speed & takeoff thrust curve (`update_engine`):** Replaced the flat `max(v_fwd, 84.0)` cap (which locked thrust at `11.9 kN` from `0` to `163 kt`) with a smooth momentum-theory induced velocity `v_ind_low = 62.0 / (1 + (v_fwd/35)^2)` (`v_eff = v_fwd + v_ind_low`). Static thrust is now `~16.2 kN` (`T/W ~ 0.42` at 3,900 kg — realistic takeoff roll, still far below 1.0 so zero drone hover) and transitions smoothly into `P * eta / V` above ~120 kt.
  2. **Altitude power lapse & 35,000 ft service ceiling (`update_engine`):** Updated altitude power lapse exponent from `0.85` to `1.08` above `~8,000 ft` (`sigma < 0.78`), bringing `Max RoC` at `35,000 ft` from `620 fpm` down to **`109 fpm`** (matching the real A-29B 35,000 ft service ceiling).
  3. **Clean `CD0` & external stores parasite drag (`compute_aerodynamics`):** Refined clean `CD0` from `0.0245` to `0.0218` (clean `Vmax` @ 10,000 ft moves from `307 KTAS` to **`318.8 KTAS`**, matching the real ~320 KTAS spec) and added `cd_stores` proportional to payload mass above clean weight (`3356 + internal_fuel`), adding up to `+0.014` CD0 for heavy combat loads (~`54 kt` speed penalty at 5,200 kg, realistic loaded A-29B behavior).
  4. **Takeoff spiraling slipstream left-yaw (`compute_aerodynamics`):** Added `slipstream_my = 0.22 * (torque_rel * 4200) * (1 - 0.75 * smoothstep(25, 110, V))` so high power on the takeoff roll (`alpha ≈ 0`) produces authentic left-yaw tendency requiring gentle right rudder.
  5. **G-limits (`A-29B.lua`):** Updated `Ny_max` / `Ny_max_e` from `8.0` to **`7.0`** and `Ny_min` from `-4.0` to **`-3.5`** (matching real A-29B clean certification). Kept internal fuel at `495 kg` to preserve exact calibration with `Cockpit/Scripts/Systems/CMFD/eicas.lua` (`fuel_init = 495`).
- **Status:** Compiled (`bin/A29B_EFM.dll`) and unit-tested (`test_physics.cpp` — 7/7 tests PASS); ready for in-flight verification in DCS 2.9.

---

### Right Wheel Rotation (`arg 103`), Structural Limits & Autopilot HDG Hold
- **Date:** 2026-12-19
- **Files modified:**
  - `FM/src/A29B_EFM.cpp` & `bin/A29B_EFM.dll`
  - `FM/src/test_physics.cpp`
  - `Cockpit/Scripts/Systems/autopilot.lua`
- **Changes:**
  1. **Right Main Wheel Rotation (`arg 103`):** `A29B_EFM.cpp` now integrates `right_wheel_phase` from `vel_body.x / (2*pi*0.563)` when `wow_right` is true (with smooth airborne spin-down) and writes directly to `array[103]` in `ed_fm_set_draw_args_v2` / `ed_fm_set_draw_args`.
  2. **Realistic Structural Limits (`compute_aerodynamics` + `ed_fm_repair`):**
     - Clean G-limit `+7.0 / -3.5 G` (loaded `>300 kg` stores: `+5.5 / -2.5 G`) with progressive warning buffet above limit and wing structural failure at `1.35x` sustained `> 0.35s` (asymmetric lift loss & roll; respects `S.immortal` and resets on `ed_fm_repair`).
     - `Vne` flutter buffet above `340 KCAS` and wing structural failure above `385 KCAS` sustained `> 1.5s`.
     - `Vfe` / `Vlo` warning buffet above `150 KCAS` and flap/gear overspeed jam/damage above `175 KCAS` sustained `> 1.5–2.0s`.
  3. **Autopilot HDG Hold (`autopilot.lua` ↔ `A29B_EFM.cpp`):**
     - `autopilot.lua` computes the exact shortest-turn signed heading error `AP_HDG_ERR` (`-180..+180 deg`) between `ADHSI_HDG_SEL` (the ADHSI heading bug) and `get_avionics_hdg()` at 50 Hz, and engages attitude/altitude hold when `AP ON` + `HDG` is active (with or without `ALT`).
     - `A29B_EFM.cpp` reads `AP_ON`, `AP_HDG`, and `AP_HDG_ERR` via `cockpit_param_api`, commanding bank angles up to `±25°` (`1.2°` bank per degree of error) with subtle turn pitch compensation.
     - **Smooth AP engagement (`ALT`, `HDG`, `RP`):** Added rate-limited servo filters (`ap_pitch_cmd_filt` @ `0.45/s`, `ap_roll_cmd_filt` @ `0.65/s`) and softened `ALT` gains (`±10°` pitch cap, `±0.28` elevator cap, stronger pitch-rate damping) to eliminate abrupt pitch jerks when engaging `ALT`.
- **Status:** Compiled (`bin/A29B_EFM.dll`, `243,712` bytes), 8/8 unit tests PASS (`test_physics.cpp`), `WinDLL OK`; pushed and ready for DCS 2.9 testing.

### 2026-12-19 — Roadmap to v1.0.0 Batch (Issue #22: AP NAV/APR/GS, Ground Reverse/Beta, Engine Thermal/Torque Limits, Combat Damage, Gear/Engine Warnings & Built-in Kneeboard)
- **Objective:** Implement the core systems, flight model, and usability items from Roadmap Issue #22 in a single verified batch:
  1. **Autopilot `NAV`, `APR` & `GS` (`Cockpit/Scripts/clickabledata.lua`, `Cockpit/Scripts/Systems/autopilot.lua`, `FM/src/A29B_EFM.cpp`):**
     - Enabled clickable cockpit buttons `PNT_435` (`AP Nav`), `PNT_436` (`AP Approach`), and `PNT_437` (`AP GS`).
     - Unified lateral steering (`AP_LAT_ACTIVE`, `AP_LAT_BANK_DEG`) in `autopilot.lua`: `HDG` tracks `ADHSI_HDG_SEL`, `NAV` tracks active UFCP/CMFD waypoint bearing (`CMFD_NAV_FYT_DTK_BRG` / `CMFD_NAV_FYT_VALID`), and `APR` tracks tuned ILS Localizer deviation (`NAV_ILS_LOC_VALID` / `NAV_ILS_LOC_DEV`).
     - Added vertical ILS Glideslope tracking (`AP_GS_ACTIVE`, `AP_GS_PITCH_DEG`) from `NAV_ILS_GS_VALID` / `NAV_ILS_GS_DEV` consumed smoothly by `A29B_EFM.cpp`.
  2. **Ground Propeller Reverse / Beta Pitch (`FM/src/A29B_EFM.cpp`, `Input/A-29B/keyboard/default.lua`, `Input/A-29B/joystick/default.lua`):**
     - Added `CMD_PROP_REVERSE = 10026` (`Propeller Reverse / Beta Toggle (Ground)`, default `LAlt + R`, also bindable on HOTAS/joystick).
     - Generates progressive reverse braking thrust (`-3.5` to `-7.3 kN`) with negative prop blade pitch (`-15° * DEG2RAD`) only when Weight-on-Wheels (`WOW > 0`), and automatically disengages if the aircraft becomes airborne.
  3. **PT6A-68C Engine Thermal (`T5`/ITT) & Torque Limits (`FM/src/A29B_EFM.cpp`, `Cockpit/Scripts/Systems/engine.lua`):**
     - Tracks continuous operation above `> 98.5%` TQ or `> 845°C` ITT (`eng_overheat_tmr`), publishing `EFM_ENG_LIMIT_WARN` to trigger `WARNING_ID.ENG_LMTS` on the cockpit warning system and progressively degrading `eng_health` if held continuously beyond `180 s`.
  4. **Combat Damage Integration (`FM/src/A29B_EFM.cpp`):**
     - Implemented `ed_fm_on_damage(int Element, double element_integrity_factor)` mapping DCS `A-29B.lua` damage cells (`11/12` engine, `23/29/35` left wing, `24/30/36` right wing, `25/26` ailerons, `31/32/37/38` flaps, `39/40/53/54/55` fin/rudder, `45/46/51/52` stabilizer/elevator) to asymmetric lift/roll, extra drag, control authority loss, and engine power loss, with full restoration in `ed_fm_repair()`.
  5. **Landing Gear Warning & `BEEP SUPPRESS` (`Cockpit/Scripts/Systems/gear.lua`):**
     - Wired `WARNING_ID.LDG_GEAR` when airborne with gear not locked down, throttle `< 25%`, IAS `< 125 kt`, and radar altitude `< 500 m`.
     - Wired `device_commands.LndGearBeep` (`PNT_822` `BEEP SUPPRESS`) to silence the active warning until gear is lowered or throttle is advanced (`>= 30%`).
  6. **Built-in Kneeboard (`KNEEBOARD/IMAGES/*.png`):**
     - Generated 3 high-contrast aviation kneeboard reference cards (`01_A29B_Checklists.png`, `02_A29B_Limits_Performance.png`, `03_A29B_Autopilot_Weapons_Guide.png`) accessible in-cockpit via `RShift + K`.
- **Verification:**
  - `bin/A29B_EFM.dll` compiled cleanly (`245,760` bytes), loaded via `ctypes.WinDLL`.
  - `FM/src/test_physics.cpp` expanded with **Test 9** (ground reverse thrust `-6,094 N`, airborne auto-disengage `+1,262 N`, left wing combat damage roll `-22,125 Nm`, engine damage + repair): **9/9 PASS**.
  - All modified Lua scripts checked for balanced syntax. Ready for in-sim DCS 2.9 testing.

### 2026-12-19 — `v0.9.1` Polish (Overspeed On-Screen + Master Warning, Clean Exhaust, Cold-Start Propeller Spin-Up & Kneeboard Path)
- **Objective:** Finalize `v0.9.1` based on live DCS 2.9 flight testing feedback:
  1. **Landing Gear & Flaps Overspeed Notifications (`A29B_EFM.cpp`, `alarm_api.lua`, `gear.lua`, `flaps.lua`):**
     - Published `EFM_GEAR_DAMAGED`, `EFM_FLAPS_JAMMED`, and `EFM_WING_DAMAGED` via `cockpit_param_api`.
     - Added `WARNING_ID.GEAR_OVSPD` and `WARNING_ID.FLAPS_OVSPD` so overspeed damage triggers both an on-screen message (`LANDING GEAR OVERSPEED — GEAR DAMAGED!` / `FLAPS OVERSPEED — FLAPS JAMMED!`) and the cockpit **Master Warning** until acknowledged (auto-clears on repair).
  2. **Clean PT6A-68C Exhaust (`A-29B.lua`):**
     - Set `smokiness_level = 0.0` and `exhaust_length_ab = 0.0` on both nose `engines_nozzles`, eliminating the unrealistic white smoke streaks passing beside the propeller and cockpit canopy.
  3. **Realistic Cold-Start Propeller Spin-Up (`A29B_EFM.cpp`):**
     - Adjusted cold-start spool constants (`spool_tau = 7.5 s`, shutdown `5.0 s`) and progressive free-turbine propeller acceleration (`Ng > 14%`, `idle_blend^2.4`, `np_tau = 3.2 s`).
     - Removed manual `array[407]` overwrites in `ed_fm_set_draw_args*` (letting DCS `3ARG_PROC_BLUR` manage `arg 407` natively) and converted `ED_FM_PROPELLER_1_RPM` to `rad/s` (`S.np_rpm * 2*PI/60`) so the 5 blades visibly accelerate from standstill before blending into the blur disk.
  4. **Built-in Kneeboard Path (`Cockpit/Scripts/KNEEBOARD/pages/`):**
     - Moved the 3 kneeboard PNGs from `KNEEBOARD/IMAGES/` to `Cockpit/Scripts/KNEEBOARD/pages/` (the exact directory scanned by DCS's `KNEEBOARD/indicator/init.lua`) so every user gets the kneeboard automatically via `RShift + K`.
- **Verification:** `bin/A29B_EFM.dll` (`246,272` bytes, `WinDLL` OK), **9/9 PASS** in `test_physics.cpp`, validated and approved in DCS 2.9 by the user. Released in **`v0.9.1`**.

### 2026-12-20 — `v0.9.1-hotfix1` (Progressive Hydraulic Wheel Brake Curve & Torque Calibration)
- **Problem:** Testers reported that even 1–2% toe-brake input felt like near-full braking during taxi despite full 3D pedal travel.
- **Root Cause:** `brake_moment_main = 8000.0` N·m per wheel in `FM/config.lua` (~`28.4 kN` total, oversized for a 3,900 kg turboprop) combined with a 100% linear `ED_FM_SUSPENSION_1/2_RELATIVE_BRAKE_MOMENT` curve caused small pedal taps to stop the aircraft abruptly. Also found a duplicate `Wheel Brake Right` axis entry in `Input/A-29B/joystick/default.lua`.
- **Changes:**
  - `FM/src/A29B_EFM.cpp`: Applied blended hydraulic curve `0.15 * x + 0.85 * x^2.2` to `ED_FM_SUSPENSION_1/2_RELATIVE_BRAKE_MOMENT` (smooth low-pressure modulation with zero deadzone, full 100% braking at full pedal / parking brake; 3D cockpit pedal animation remains linear).
  - `FM/config.lua`: Calibrated `brake_moment_main` from `8000.0` to `4800.0` N·m per wheel (~`0.45 G` max dry-runway braking).
  - `Input/A-29B/joystick/default.lua`: Removed duplicate `Wheel Brake Right` axis line.
- **Verification:** `bin/A29B_EFM.dll` (`246,272` bytes, `WinDLL` OK), **9/9 PASS** in `test_physics.cpp`. Released in **`v0.9.1-hotfix1`**.

### 2026-12-20 — Full Damage Model v1 (Breakable Wings & Tail, Real Collision Model, Debris, Fire Points & EFM Breakup Physics)
- **Objective:** Wings, tail and control surfaces must break off in flight when hit by missiles or gunfire, leave matching debris, burn from the right places and leave the aircraft uncontrollable.
- **Root cause of the previous behaviour:** `A-29B-collision.EDM` was a byte-identical copy of the A-4E-C collision model (wrong size, orphan segments: `Corrupt damage model`, `No property record for segment`), both `A-29B-oblomok-wing-*.edm` files were the same legacy EDM v8 B-17 wing rejected by DCS 2.9, and `a-29b.EDM` had no damage arguments at all.
- **Changes:**
  1. **`Shapes/a-29b.EDM`:** airframe split with torn-edge cuts (wing `|z|` = 0.82 / 3.17 / 4.60 m, tail `x` = -4.95 m, fin `y` = 0.42 m, stabilizers `|z|` = 0.50 m), with recessed ribs, broken spars and stringers behind each cut. The intact aircraft is unchanged (0.0 mm vertex deviation). Gear, pylons, lights and connectors follow the part they are mounted on.
  2. **`Shapes/A-29B-collision.EDM` (EDM v10):** 35 official cells built from the real airframe geometry. `WHEEL_F/L/R` keep exactly the same animated positions, so `FM/config.lua` is untouched. Every segment is named after its cell.
  3. **Debris (17 EDM v10 files, aircraft coordinates):** `A-29B-oblomok-wing-{L,R}`, `-wing-{L,R}-center`, `-wing-{L,R}-out`, `-aileron-*`, `-flap-*`, `-stab-*`, `-elevator-*`, `-fin`, `-rudder`, `-tail`.
  4. **`A-29B.lua`:** `Damage` uses `verbose_to_dmg_properties` with official cell names; `DamageParts` `1000 + cell`; `fires_pos` in the DCS order (`[1]` fuselage, `[2–7]` wings R/L root to tip, `[8–11]` engine).
  5. **`FM/src/A29B_EFM.cpp`:** new `CombatDamage` state per cell and side. Holed wings keep 75–100 % of their lift, a torn part keeps none. One complete wing lost = 50 % of the lift gone plus a roll moment of `0.5 * Fy_aero * arm`. The 0.25 / 0.35 authority floors are gone, so destroyed surfaces have zero authority. Losing the tail or fin makes pitch or yaw statically unstable. Holed wing tanks leak up to 2.5 kg/s (4 kg/s with the inner wing gone), limited to that side's half of the internal fuel; unlimited fuel and immortal are respected.
- **Damage cells → draw arguments (1.0 = destroyed):**

| Cell | Arg | Cell | Arg |
|---|---|---|---|
| `WING_L_IN` / `CENTER` / `OUT` | 225 / 224 / 223 | `WING_R_IN` / `CENTER` / `OUT` | 215 / 214 / 213 |
| `AILERON_L` / `FLAP_L` | 226 / 227 | `AILERON_R` / `FLAP_R` | 216 / 217 |
| `STABILIZATOR_L` / `ELEVATOR_L` | 235 / 239 | `STABILIZATOR_R` / `ELEVATOR_R` | 233 / 237 |
| `TAIL` | 81 | `FIN_L_BOTTOM` / `RUDDER` | 244 / 248 |
| `COCKPIT` (canopy) | 65 | | |

  Set by DCS but without a visual effect in this model yet (no bullet-hole geometry): `NOSE_*` 146 / 149 / 150, `CABIN_*` 298 / 299, `FUSELAGE_*` 153 / 154, `TAIL_*_SIDE` 157 / 158, `WHEEL_*` 134 / 135 / 136. `ENGINE`, `CREW_1/2` and `FUEL_TANK_F/B` (left / right wing tank) have no argument.
- **Offline verification:** `test_physics.cpp` all PASS including the new Test 10 (torn wing, zero authority, tail/fin loss, fuel leak, repair); `bin/A29B_EFM.dll` has the same 46 exports as before and loads with `WinDLL`; the module Lua was executed with the official `Damage.lua` and matches all 35 collision cells; no damage argument collides with an existing animation; every EDM opens in ModelViewer2 without `NGMODEL` errors (the legacy files reported `Wrong version of model file`).
- **EDM v10 notes (found while validating):** the three root bounding boxes start right after the root properties (a one-byte shift gives `Model has invalid bounding box` or an access violation). The argument count stored before the node list must also cover arguments used by *animated materials* (lights: 49, 51, 83, 88, 200, 208, 209), not only by nodes: with a too small value the wing debris corrupted the heap and crashed ModelViewer2 in 2 of 7 openings; with 1476 it was stable in 14 of 14.
- **Status: APPROVED IN DCS BY THE USER (2026-12-20), released in `v1.0.0`.** The `dcs.log` of the test session has no `Corrupt damage model`, `Wrong version of model file`, `No property record` or bounding box errors.
- **Open points:** bullet-hole visuals, a separating canopy, and hit-point tuning (values are estimates based on the MB-339).

### 2026-12-21 — Rigid landing gear and shaking on touchdown (diagnosis only, nothing changed yet)
- **Report:** the struts look completely rigid and the aircraft shakes hard on landing.
- **Main finding:** `FM/config.lua` defines `suspension` as a loose global. `entry.lua` passes only the `A29B` table to `make_flyable`, and that table has no `suspension` field. Running the files in `luae.exe` showed that the F-5E, F-16C, FA-18C and UH-60L all have `<FM table>.suspension` with 3 legs, and the A-29B has none. The A-4E-C also passes `suspension = suspension`. So DCS most likely never receives our gear settings and uses generic ones. To be confirmed by an in-game test.
- **Consequence:** earlier edits to that block (left/right symmetry, `brake_moment_main` 8000 -> 4800) probably had no effect. The progressive brake curve lives in the DLL and does work.
- **Do not just connect the table:** the values are close to those of the heavier A-4E-C. Main static force is 34.3 kN per leg against about 18 kN of real load, damping is 52.5/70 kN (F-5E: 30/20), and the 0.70 m travel does not match the 0.15 m drawn by the model (args 4/6). The nose has a static force of 17.2 kN against about 2.3 kN of load.
- **Plan:** set `A29B.suspension`, retune the three legs for 3,900 kg, check that `arg 103` (right wheel) is not driven by both DCS and the DLL, then test in DCS: ride height, taxi, braking, soft and firm landings.

### 2026-12-21 — Landing gear struts connected and retuned (`v1.1.2`, Issue #7)
- **Objective:** working struts and no more bouncing on touchdown (see the diagnosis above).
- **Changes:**
  - `FM/config.lua`: the three legs now live in `A29B.suspension`, so they are part of the table given to `make_flyable`.
  - Travel measured on `Shapes/a-29b.EDM`: 0.153 m main (args 4/6) and 0.155 m nose (arg 1). Were 0.70 / 0.25.
  - Spring / static force / damping (compression, extension): main `1.3e7 * x^2.5`, 1 kN, 22 / 18 kN; nose `4.0e6 * x^2.5`, 1 kN, 9 / 9 kN.
  - `wheel_radius` held the wheel **diameters**: 0.563 -> 0.2815 main, 0.433 -> 0.2165 nose. `wheel_brake_moment_max` 4800 -> 2400 N·m keeps the intended ~0.45 G. Wheel inertia 3.6 -> 1.0 and 0.6 -> 0.25.
  - Leg `mass` / `moment_of_inertia` removed (the ED modules do not set them). Tyre damage limits, nose shimmy damper and `self_attitude = false` follow the F-16C / F-5E.
  - `A-29B.lua`: main strut travel -0.356 -> -0.153; static compression -0.070 main, -0.041 nose.
  - `FM/src/A29B_EFM.cpp`: right wheel animation (`arg 103`) uses the real 0.2815 m radius; it turned at half speed. DLL rebuilt.
  - `test_physics.cpp` Test 8 had the wrong radius built in; it now checks the exact phase (0.509 rev at 5 m/s).
- **Offline check** (`Dev/suspension_v1/landing_sim.py`, assumed strut law, for comparison only), 3,900 kg at 2 m/s sink: old values 8.0 g peak, 4 touchdowns, 4 cm of travel; new values 3.3 g, 2 touchdowns, 9.5 cm. At rest the mains compress 7 cm and the nose 4 cm.
- **Result:** tested in DCS and approved by the owner (22 Dec 2026). No detailed measurements were recorded.
- **Rollback (DCS closed):** `Dev/suspension_v1/voltar_suspensao_antiga.ps1`.

### 2026-12-22 — Very tight turn at full aft stick without losing speed (diagnosis only, nothing changed yet)
- **Report:** at 90 degrees of bank with full aft stick the aircraft turns in a very small radius and keeps its speed.
- **Reproduced offline** with the real `A29B_EFM.cpp` code (`Dev/turn_v1/turn_sim.cpp`, 3,900 kg, 300 m, full power, no stores). Level turn at full stick: settles at 148 kt, 2.6 G, 235 m radius, 18.6 deg/s, alpha 17.9 deg, for as long as wanted. At a fixed 90 degrees of bank: 207 to 244 kt at 5.3 to 7.4 G, while descending about 1,090 m in 18 s.
- **Main error:** drag falls when the wing starts to stall. In `compute_aerodynamics`, `k_induced * CL * CL * (1.0 - 0.6 * stall_blend)` removes induced drag faster than `1.25 * sin^2(alpha) * stall_blend` adds separation drag. Total CD is 0.179 at 16 deg, 0.167 at 18 deg and 0.165 at 20 deg. There is also no extra drag between about 10 deg and the stall.
- **Contributing:** full elevator trims at 17 to 18 deg, just past the maximum lift (CL 1.6), and the stall there is mild: CL is still 1.48 at 18 deg and there is no wing drop, so holding full stick costs almost nothing.
- **Not the cause:** thrust. Propeller efficiency is 0.74 at 150 kt and 0.80 at 220 kt, which is plausible.
- **No published sustained-turn data for the A-29 was found**, so the final target must be agreed with the owner or taken from a flight manual.

### 2026-12-22 — Stall and high-alpha drag calibrated on real flight tests (`v1.1.3`)
- **Objective:** fix the full-stick turn above, using real data.
- **Sources:** Flight International flight tests of the [EMB-314](https://www.flightglobal.com/flight-test-embraer-emb-314-super-tucano-amazon-warrior/42032.article) (prototype, March 2002) and the [T-6B](https://www.flightglobal.com/flight-test-raytheon-t-6-texan-ii-a-better-texan/58329.article) (January 2005, similar aspect ratio and PT6A engine). EMB-314, 4,065 kg clean: buffet at 100 kt, full aft stick stall at 94 kt, wing rock of about 10 degrees, good control. Gear and flaps, 3,915 kg: about 84 kt, 2,000 ft/min sink. This gives CLmax 1.43 clean and 1.73 landing. The T-6B gives 1.47 clean. The T-6B NATOPS manual was not readable, and no sustained-turn chart was found.
- **Changes in `FM/src/A29B_EFM.cpp`** (constants `STALL_A0`, `STALL_W`, `CL_FLAPS`, `CD_SEP`, `ROCK`):
  - Induced drag is no longer removed in the stall. New separation drag, `5.0 * (alpha - 10 deg)^2` in rad, held above 20 deg.
  - Stall starts at 13.6 deg (was 15.5). CL settles near 1.0 after the stall. Full flaps add 0.46 of CL (was 0.65).
  - Less roll damping and a gentle wing rock when stalled; ailerons keep more authority. No hard wing drop, because the real aircraft is described as benign.
  - Buffet now starts before the stall.
- **Offline results** (`Dev/turn_v1/fm_check.cpp`, real EFM code):

| Check | Real | Before | Now |
|---|---|---|---|
| Clean stall, full aft stick, mean speed | 94 kt | 90 kt | 96 kt |
| Clean buffet at 1 G | 100 kt | none before the stall | 99 kt |
| Clean CLmax | 1.43 | 1.59 | 1.44 |
| Landing stall | ~84 kt | 78 kt | 84 kt |
| Landing sink, full aft stick | ~2,000 ft/min | 1,285 | 1,776 |
| Wing rock | ~10 deg | 0 | 9 deg |
| Level turn at full stick, sea level, 3,900 kg | no data | 146 kt, 2.6 G | 128 kt, 1.8 G |
| Best sustained level turn | no data | 2.95 G at 200 kt | 2.95 G at 200 kt |

- Below 10 degrees of alpha, clean, nothing changed (cruise, climb, top speed).
- **Tests:** 3 new checks in `test_physics.cpp`; 21 of 21 pass, and the 3 new ones fail on the old model.
- **Limits:** at a fixed 90 degrees of bank the aircraft still holds about 200 kt while it loses altitude (723 m in 14 s offline).
- **Result:** tested in DCS and approved by the owner (22 Dec 2026). No detailed measurements were recorded.
- **Rollback (DCS closed):** `Dev/turn_v1/voltar_v1.1.2.ps1`.

### 2026-12-22 — Propeller ground strike damage (`v1.1.3`, Issue #27 stays open)
- **Report:** in a belly landing the propeller goes through the ground with no damage.
- **Cause:** `Shapes/A-29B-collision.EDM` and the `Damage` table in `A-29B.lua` have no blades, so DCS never reports the contact, and the EFM always returned `ED_FM_PROPELLER_1_INTEGRITY_FACTOR = 1.0`.
- **Change (`FM/src/A29B_EFM.cpp`, `update_prop_strike`):** the EFM computes the height of the lowest blade tip from the hub position (3.10, -0.526 m, measured on `Shapes/a-29b.EDM`), the 2.388 m diameter, the attitude, the terrain height and the terrain slope.
  - Contact up to 12 cm deep: the blades wear with depth and time. Less thrust and vibration, engine still runs.
  - More than 12 cm, or a long contact: propeller broken, thrust zero, engine destroyed, no restart until repair.
  - Immortal mode is respected and repair restores everything. The integrity parameter now reports the real state.
- **False strike protection:** ignored in the first second after spawn and when the tip would be more than 1.6 m below the ground. Buildings and trees are not counted.
- **Assumption to confirm:** the API does not say if the reported position is the model origin or the CG (0.55 m apart). The EFM finds out from the height when standing on both main wheels.
- **Offline results:** blade tip 0.34 m above the ground at rest, 0.08 m in a hard landing 3 degrees nose down. 25 of 25 tests pass (4 new). Stall, turn and loop results are identical to the approved model.
- **Not included:** fire and smoke (need `ed_fm_pop_simulation_event`, see the known pitfalls), bent blades on the 3D model, and strikes on buildings or ship decks.
- **Result:** tested in DCS by the owner (22 Dec 2026): the strike breaks the propeller and stops the engine.
- **Open problem:** the propeller keeps spinning on the 3D model after the engine is destroyed. Offline the EFM reports less than 10 RPM within 3 s, so the visible rotation does not follow it. Cause not isolated. To be solved later in Issue #27.
- **Rollback (DCS closed):** `Dev/prop_strike_v1/voltar_sem_dano_helice.ps1`.

### 2026-12-22 — Propeller feathering, coast-down and blur speed (Issue #25)
- **Branch:** `fellomega/propeller-v2` (on top of `v1.1.3`). Merged in PR #30, released in `v1.2.0`.
- **Feathering:** the blade pitch sent to DCS goes to 80 degrees in 5 s at shutdown and back in 3 s once the engine runs. Cold start begins feathered, hot starts do not. This is visual only; forces do not use it.
- **Coast-down:** below 500 RPM with the engine off, the propeller slows down on its own inertia and stops about 28 s after cutoff.
- **Blur problem:** on engine start the propeller jumped straight to full blur.
- **Cause, measured in DCS with a temporary recorder:** DCS sets `arg 475` to `ED_FM_ENGINE_1_RELATED_RPM * Nominal_Fan_RPM` (2000 in `A-29B.lua`), and the blur is on above about 67. The EFM returned Ng there, so the blur began with the propeller at 0 RPM and ended with it still at 109 RPM.
- **Change:** `ED_FM_ENGINE_1_RELATED_RPM` now returns the propeller speed (`np_rpm / 2000`). Ng goes to the cockpit through the new parameters `EFM_NG` and `EFM_NG_VALID`.
- **Rule for cockpit scripts:** `sensor_data.getEngineLeftRPM()` is now the propeller speed. Use `get_engine_ng()` from `Systems/engine_api.lua` for Ng. `engine.lua` and `eicas.lua` were changed to use it.
- **Tests:** 28 of 28 pass in `test_physics.cpp` (3 new). All earlier test results are identical to `v1.1.3`. The old and new EICAS code gave the same values and warnings in an offline comparison (recorded DCS run plus a 0 to 110 % Ng sweep, 0 differences).
- **Result:** in DCS the owner of the branch confirmed that the propeller now starts turning and gains speed. The EICAS page, the engine sound and the shutdown after this last change are still to be confirmed in DCS.
- **Open question for Pipo, nothing changed:** the EICAS NP value is calculated from Ng, not from the propeller. At ground idle it shows about 49 %, while the EFM propeller is at 1200 RPM (60 %). Showing the real value alone would trigger the red NP range (52 to 68 % on the ground) at every idle, so the idle propeller speed would have to change too.

### 2026-12-22 — Automatic engine start and shutdown (Win+Home / Win+End)
- **Branch:** `fellomega/propeller-v2`. Merged in PR #30, released in `v1.2.0`.
- **What it does:** `Cockpit/Scripts/Systems/autostart.lua` (new device `AUTOSTART`) moves the real cockpit switches in order and waits for the real Ng. A cold start takes about 30 s and a shutdown about 12 s. Both are also in the joystick list, unbound.
- **Why not `Macro_sequencies.lua`:** `engine.lua` already sends `iCommandEnginesStart` and `iCommandEnginesStop` from the starter switch and the cutoff, so the usual macros would start again by themselves.
- **Rules:** the throttle must be at idle. Shutdown works only on the ground. Starting one sequence cancels the other. The parking brake is left ON after a start.
- **Order matters:** the lever must leave cutoff before the starter, because `engine.lua` stops the engine at 15 % Ng while the lever is at cutoff.
- **Tests:** all scenarios pass in a simulated cockpit outside DCS (start, stop, restart, cancel, no fuel, in the air). A full start and shutdown was recorded in DCS. A switch-by-switch check in DCS is still to be done.

### 2026-12-22 — Drawn landing gear struts without shaking
- **Branch:** `fellomega/landing-gear` (on top of `v1.2.0`), by FellOmega-Rep. Released in `v1.3.0`.
- **Report:** with the new tires the parked gear kept shaking on the 3D model.
- **Cause:** on the ground DCS moves the strut args by about +-0.015 (2 mm) many times per second. DCS also overwrites the arg named in `arg_amortizer` after the DLL has set it, so filtering it in the DLL alone has no effect.
- **Change:**
  - `FM/config.lua`: `arg_amortizer` now points to unused args: nose 1 -> 901, left 6 -> 906, right 4 -> 904.
  - `FM/src/A29B_EFM.cpp`: the DLL alone writes args 1, 6 and 4 from `ed_fm_suspension_feedback`. The drawn strut only moves when the real one leaves a band of 0.016.
- **Drawing only:** suspension forces, spring and damping are not changed.
- **Rule:** the wheels and tires in `Shapes/a-29b.EDM` follow args 1, 6 and 4. Do not point `arg_amortizer` back to them, or the shaking returns.
- **Tests:** 1 new check in `test_physics.cpp`; 30 of 30 pass, including the stick throttle check below. A fresh build of the source gives the same `bin/A29B_EFM.dll`, except for its build stamps.
- **Result:** tested in DCS by the owner of the branch: the shaking is gone.

### 2026-12-22 — Throttle axis for self-centering sticks
- **Branch:** `fellomega/landing-gear`. Released in `v1.3.0`.
- **Objective:** use the throttle with a gamepad stick, which returns to the center by itself.
- **Change:** new joystick axis `Throttle Rate (self-centering stick)` (`Keys.ThrottleRate`). Forward adds power, back removes it (45 % per second at full deflection), and the throttle stays where the stick is released. It is unbound by default and the normal `Thrust` axis works as before.
- **Files:** `Cockpit/Scripts/command_defs.lua`, `Input/A-29B/joystick/default.lua`, `FM/src/A29B_EFM.cpp`.
- **Caution:** the DLL reads this axis as command 10043, and the ids follow the order in `command_defs.lua`. Add new keys after `ThrottleRate`, not before it.
- **Tests:** 1 new check in `test_physics.cpp`. **Not confirmed in DCS yet.**

### 2026-12-22 — Propeller drag and knife-edge flight (Issue #24)
- **Branch:** `pipo/knife-edge-prop-drag`, from `main` at the first `v1.3.0` build. Released in the updated `v1.3.0` package.
- **Result:** tested in DCS by Pipo and approved. The separate checks listed at the end were not reported one by one.
- **Report:** the aircraft kept its speed too easily at idle and after losing the propeller. Knife edge could not be held (Issue #24).
- **Causes:**
  - A stopped or broken propeller caused no drag at all, so the aircraft lost speed more slowly without a propeller than at idle.
  - In knife edge, the rudder side force (`-0.16 * rudder_tot`) was larger than the side force of the fuselage from about 230 kt, and it ignored the high-speed rudder limit.
- **Change, `FM/src/A29B_EFM.cpp` only (constants at the top of the file):**
  - Propeller drag area: idle 0.28 -> 0.50 m2, feathered 0 -> 0.30 m2, broken 0 -> 0.60 m2. Airframe drag is unchanged.
  - Side force `CY`: -0.68 -> -(0.95 + 0.80 |sin b|) per unit of sin b; rudder part is now -0.18 per radian of real deflection.
  - Rudder power `Cn_dr` 0.068 -> 0.085; rudder throw lost at high speed 45 % -> 20 %.
- **Reference:** a forum post by T-6B pilots quotes 1,350-1,500 ft/min at 125 KIAS (https://www.airwarriors.com/community/threads/naval-aircraft-and-aoa.47640/page-3#post-1000644). It only supports the feathered value and is not the manual itself. The idle and broken values and the knife-edge behaviour are estimates; no A-29 data was found.
- **Offline results (real EFM code, 3,900 kg):**

| Check | v1.3.0 | New |
|---|---|---|
| Glide at 125 KIAS, feathered | 1,057 ft/min | 1,322 ft/min |
| Descent at 125 KIAS, idle | 1,292 ft/min | 1,475 ft/min |
| Level 250 -> 150 kt, idle / feathered / broken | 39 / 57 / 57 s | 31 / 38 / 28 s |
| Knife edge 250 kt, full top rudder: side force / weight | -0.11 | 1.11 |
| Knife edge 250 kt: height after 10 s | -569 m | -1 m (211 kt) |
| Knife edge 230 kt: height after 10 s | -522 m | -33 m (202 kt) |
| Knife edge 200 kt: height after 10 s | -470 m | -83 m |
| Full rudder sideslip at 200 kt, held straight | 11 deg, 5 deg bank | 14 deg, 35 deg bank |

- With half rudder, or slower than about 200 kt, the nose drops in knife edge. Turns, stall speeds and loops are nearly unchanged.
- **Tests:** 2 new checks in `test_physics.cpp`; the belly-landing check now expects drag instead of zero thrust. 32 of 32 pass.
- **To check in DCS:** knife edge to both sides from 250 kt, sideslips, crosswind landing, takeoff yaw, and speed loss at idle, with the engine off and after a propeller strike.

### 2026-12-24 — Energy loss in hard turns (trial DLL, not installed)
- **Report:** users say the aircraft loses too little energy in very tight turns. The version they fly is not known; before `v1.1.3` the full-stick turn really did hold its speed.
- **Measured with the current code** (`Dev/bleed_v1/bleed.cpp`, 3,900 kg, 300 m, full power, level turn): it already loses a lot at full stick. Lighter turns lose less.
- **References:** no A-29 sustained-turn data was found. Industry pages quote 2 G sustained at 22,000 ft for the T-6A, without weight or speed. Our model gives 1.72 G there at 3,900 kg and 1.92 G at 3,500 kg, so this figure does not show that it holds too much energy.
- **Trial change** (`Dev/bleed_v1/c.cpp`; `FM/src` and `bin` are untouched): `CD += 0.045 * (CL - 0.6)^2` above CL 0.6, without the flap lift, plus `0.08 * elevator^2` (rad). These two values are estimates.

| Check | Current | Trial |
|---|---|---|
| Full stick from 250 kt, speed after 360 degrees | 151 kt | 136 kt |
| 5 G from 250 kt, speed after 360 degrees | 166 kt | 147 kt |
| 4 G from 250 kt, speed after 360 degrees | 207 kt | 194 kt |
| Best sustained turn, sea level | 2.98 G | 2.88 G |
| Best sustained turn, 22,000 ft | 1.72 G | 1.66 G |
| Climb at 150 kt, sea level | 3,426 ft/min | 3,422 ft/min |
| Climb at 110 kt, sea level | 3,078 ft/min | 3,010 ft/min |
| Landing sink, full aft stick (real ~2,000) | 1,853 ft/min | 2,029 ft/min |

- **Tests:** 32 of 32 pass with the trial code, same exported functions. Not tested in DCS.
- **Next:** ask the users for version, weight, speed and G, then compare both DLLs in DCS. If approved, move the change to its own branch.
- **Version:** Pipo confirmed on December 24, 2026 that the complaints came from `v1.3.2`.

### 2026-12-24 — Autopilot `ALT` leaves the heading free
- **Request:** `ALT` alone also held the heading. Pipo wants it to hold only the altitude.
- **Cause:** `ALT` set the target bank to zero, so the autopilot kept levelling the wings against the pilot.
- **Change (`FM/src/A29B_EFM.cpp`, `bin/A29B_EFM.dll`):** with `ALT` and no lateral mode (`HDG`, `NAV` or `APR` steering), the autopilot sends no roll command. `ALT` + `HDG`, `ALT` + `NAV`, and `RP` are unchanged.
- **6-DOF simulation, 60 s from level flight at 110 m/s, bank set by the pilot and stick released:**

| Bank | Heading change before | Heading change now | Largest altitude error now |
|---|---|---|---|
| 20 deg | 5 deg | 34 deg | 2.6 m |
| 30 deg | 9 deg | 66 deg | 6.7 m |
| 45 deg | 18 deg | 123 deg | 17.5 m |

- **Side effect:** hands off, propeller torque slowly banks the aircraft to the left (about 7 deg after 10 s, 43 deg of heading in 60 s). Use roll trim, or add `HDG`.
- **Test:** 1 new check in `test_physics.cpp`.
- **Status:** shipped in `v1.4.1`.

### 2026-12-25 — Alarms, Hellfire, fuel transfer, planned failures (branch `pipo/systems-v1`, not tested in DCS)
- **Goal:** fill the largest gaps in the aircraft systems. APKWS launch and laser guidance were confirmed in DCS by Pipo on this date.
- **Voice and tone alarms** (`Systems/alarm_voice.lua`, new; `alarm.lua`, `alarm_api.lua`, 12 `.wav` and 12 `.sdef`): pull up, stall, over G, speed, landing gear, minimum (`DA/H` radar height), altitude (`DA/H` barometric), autopilot off, bingo, joker, plus a warning and a caution tone. One message at a time, the most important first; silent for 5 s after loading and without electrical power. The voice was made with the Microsoft Zira voice of Windows; no clear redistribution terms were found; Pipo decided to ship it in `v1.5.0`, a free, non-commercial mod.
  - Limits come from the EFM: stall just before the buffet, over G at 7 / -3.5 G (5.5 / -2.5 G with stores), speed at 340 kt or 155 kt with gear or flaps. The `LMT` page limits are used only after the pilot changes them, because the defaults (220 kt, 0.45 Mach) are normal flight. The barometric altitude is also used only after it is changed from 2,000 ft.
- **AGM-114** (`A-29B.lua`, `weapon_system.lua`, `weapon_system_api.lua`): `AGM114x2_OH_58` was commented out on the four wing pylons since commit `9bc59e5`; it is back. In CCIP the piper marks the point tracked by the FLIR. Without a FLIR point there is no piper, but the missile can still be released. Not known: how the launcher sits on the pylon, and if the missile follows the laser.
- **EFM** (`FM/src/A29B_EFM.cpp`, `bin/A29B_EFM.dll`): new cockpit parameters `EFM_STALL_WARN`, `EFM_OVER_G`, `EFM_OVERSPEED`, `EFM_G_LOAD`, `EFM_ENG_DAMAGE`, `EFM_ENG_FIRE`, `EFM_PROP_DAMAGE`, `EFM_FAIL_HYD`, `EFM_FAIL_AP`, `EFM_FUEL_LEAK`, `EFM_FUEL_EXT`, and `EFM_FUEL_XFR_OFF` (input). No new exported function.
  - Mission editor failures now work for `L-ENGINE` / `R-ENGINE` (engine stops), `HYDRO` (gear only falls, in 9 s; no airbrake; brakes at 60%) and `AUTOPILOT`. The other failures in the list still do nothing.
  - Heavy combat damage to the engine turns on the `FIRE` warning.
- **Fuel** (`fuel.lua`, `engine.lua`): `TRANSFER` at `OFF` keeps the fuel in the external tanks; the engine stops if the internal fuel ends. The main pump must be on `AUTO` to start the engine. `FUEL PRESS` and `FUEL XFER` cautions added.
- **CMFD:** `PFL` lists active failures and `CLR` hides them; `BIT` shows the state of the systems instead of a debug list.
- **UFCP:** `MARK` key 7 marks in the mode on the display (it always went back to `ONTOP`), so a FLIR point can be saved as a mark point. `FIX` uses its own mode, accepts the FLIR point and shows the distance to the waypoint. It still does not update the navigation.
- **Other:** cabin pressure needs the engine and the air conditioner on; the `MSL` volume knob works; the last flare and the last chaff can be dropped; new key `Countermeasures Program Start/Stop` (5 pairs, 1 s apart).
- **Checked outside the game:** 36 of 36 in `test_physics.cpp` (3 new); all changed Lua files compile; alarms, AGM-114 and APKWS selection and release, `PFL`, `BIT`, `MARK` and `FIX` run with stubbed DCS functions. The DLL has the same exported names.
- **To check in DCS:** the mission loads (`Spawn Objects`); each voice and its volume; no false alarms in a normal circuit; AGM-114 fit, launch and laser guidance; `PFL` and `BIT` text; `MARK` with a FLIR point; cold start by hand and by auto start; a planned `HYDRO` failure.
- **Still missing:** see block 2 below.
- **Propeller after a strike (Issue #27):** not changed. The way the propeller speed is sent to DCS was corrected in `v1.2.0`, after the report, so first check if the problem still exists.

### 2026-12-25 — Block 2: RWR, UFCP pages, dead controls (branch `pipo/systems-v1`, not tested in DCS)
- **Goal:** fill the empty pages and the controls that did nothing.
- **RWR and EW page** (`Systems/rwr.lua`, `CMFD/ew.lua`, `CMFD_EW.lua`, `devices.lua`, `device_init.lua`): native DCS device `avSimpleRWR`, up to 10 contacts, nose up, strong signals near the centre, `LOCK` and `LAUNCH` after the name. A name that starts with a number gets a `U` in front, because DCS turns text such as `29` into a number and drawing it crashes the game.
  - **If the mission stops loading (`Spawn Objects`), set `RWR_INSTALLED = false` in `device_init.lua` and try again.** This is a new native device and the largest risk of this block.
  - `SIGNAL` 1 search, 2 lock, 3 launch; `POWER` from 0 to 1; `AZIMUTH` in radians, positive to the left. Learned from how the community modules A-4E-C and UH-60L read the same device; no code copied. The first version of the page had left and right swapped, found in review.
- **UFCP:**
  - `FIX` closed by itself after 0.5 s (`ufcp_ins_only()` always returned to `MAIN`). The call was removed. The block 1 test had replaced that function, so it did not show the problem.
  - `MARK` / `FIX` in `HUD` mode: the ground under the flight path marker, up to 20 km (`UFCP/designate.lua`, new). No point when climbing.
  - `CRUS`: fuel flow, endurance, range, fuel at the waypoint. No wind forecast; it uses the present ground speed and fuel flow.
  - `TK/L`: rotation, approach, touchdown and stall speeds for the present weight, from the 94 / 84 kt stall at 4,065 kg. The factors (1.1, 1.3, 1.15) are the usual ones, not from the manual.
  - `ACAL`: barometric, GPS and radar altitude and the difference. It does not correct the altimeter.
  - `TAC CTLN` / `TAC AVOID`: position, bearing, distance and radius of the cartridge points, read only.
  - `IDNT` sends the identification for 18 s; key 3 on `MAIN` shows or hides `PFL` on the right CMFD.
- **CMFD:** `MENU 2` `MSMD RST` restores the default pages and `SG RST` the brightness, from either CMFD. Old bug corrected: a home point on an empty waypoint stopped the update of both CMFDs (`eicas.lua`).
- **Cockpit:** seat switch moves the pilot's eyes; emergency speed brake `CLOSE` retracts the brake; the `VOLUME` knob changes the alarm volume, never below 40%.
- **EFM:** new output `EFM_MASS`. No new exported function.
- **Checked outside the game:** 36 of 36 in `test_physics.cpp`; all changed Lua files compile; the UFCP and the CMFDs run complete, with stubbed DCS functions; the drawing of the EW page was only checked for structure.
- **To check in DCS:** first, that the mission loads; then the EW page against a radar threat, `FIX`, `MARK` in `HUD` mode, each new page, seat and speed brake switches, alarm volume.
- **Not done, and why:** `C/F`, `PARA`, `FTI` and data link pages (no description of what they do); ice (DCS gives no cloud or moisture data to the module); oxygen (no control in the cockpit; the cabin altitude alarms already exist); `COM3`, `COM4`, `ADF`, `NAV`, `MKR` audio knobs (no sound of our own to change); `DAY/NIGHT` (switch positions not confirmed); HF radio; rear seat.

### 2026-12-25 — Wing torn off by G and bent propeller (branch `pipo/systems-v1`, not tested in DCS)
- **Requests:** break the wing above a specific G; show a bent, broken and stopped propeller after it hits the ground (Issue #27).
- **Wing** (`FM/src/A29B_EFM.cpp`): the limits are now constants at the top of the file (`G_LIMIT_*`, `G_BREAK_*`, `G_BREAK_TIME`). The values are the same as before:

| | Alarm and shaking | Wing breaks (more than 0.35 s) |
|---|---|---|
| Up to 300 kg of stores | +7.0 / -3.5 G | +9.45 / -4.73 G |
| More than 300 kg | +5.5 / -2.5 G | +7.43 / -3.38 G |

  - Before, the wing "failed" with 35 % less lift and always rolled to the same side, with nothing to see. Now one whole wing tears off at the root, with the same physics as a wing shot off (half of the lift, roll, drag, fuel leak). The wing with more load goes first: stick right while pulling breaks the left wing. Speed above 385 KCAS for 1.5 s does the same.
  - `ed_fm_pop_simulation_event`, the official way to tell DCS about the damage, is not used because it froze the game. The DLL moves the damage arguments of the model instead (225, 224, 223, 226, 227 left; 215, 214, 213, 216, 217 right).
  - Reachable in level flight with full back stick (offline model): clean from about 310 kt, with 600 kg of stores from about 280 kt.
- **Propeller** (`Shapes/a-29b.EDM` and the four LODs): new item `PROP_BENT`, made from the parked blades: five blades bent against the rotation, one of them snapped. Draw argument 450 shows it and hides the parked blades. Every other item and node was read back identical. The EFM sets the argument when the propeller is broken and stopped, and the propeller now stops in 0.7 s.
- **Limits:** no wing debris; other players do not see either effect, because `net_animation` already has 39 entries for a limit of 32; the bent blades appear only for a broken propeller, not for light contact.
- **Checked outside the game:** 41 of 41 in `test_physics.cpp` (5 new); same 46 exported names; the five models open in ModelViewer2 without model errors; pictures rendered in Blender.
- **To check in DCS:** if DCS overwrites the damage arguments the wing stays visible; what happens to weapons and the wheel of the missing wing; the bent blades after a belly landing, and that no spinning blades are drawn over them; repair restores both.
- **Rollback of the models (DCS closed):** `Dev/prop_bent_v1/voltar_helice_antiga.ps1` (local).

### 2026-12-25 — Code review and test missions (branch `pipo/systems-v1`, not tested in DCS)

- **Review of the branch:** one bug found and fixed, in `Systems/CMFD/ew.lua`: the EW page drew the contacts with left and right swapped.
- **Test missions (local, not in the repository):** `Saved Games/DCS/Missions/A-29B testes`, built by `Dev/missoes_teste/gera.lua` from the Quick Start "Takeoff" mission. The briefing of each one has the check list.
  - 1 normal flight; 2 RWR (SA-8 ahead to the right, 55G6 ahead to the left, immortal on); 3 Hellfire on four BTR-82A; 4 hydraulic failure at 1 to 2 min and autopilot failure at 3 to 4 min; 5 wing torn off by G; 5b the same with immortal on; 6 belly landing for the bent propeller.
  - Checked outside the game only: the files load as Lua, no repeated ids, valid archives. They were not opened in the mission editor.

### 2026-12-25 — First DCS test by Pipo and fixes (branch `pipo/systems-v1`)

- **Confirmed in DCS by Pipo:** alarms; bent propeller after a ground strike ("perfect"); the wing tears off by G and disappears; the planned failures seem to work.
- **RWR stayed on `RWR ON` with SA-3, SA-8 and SA-10 active.** `Sensors` in `A-29B.lua` was empty. The DCS aircraft that have an RWR, and the A-4E-C and UH-60L mods, declare `RWR = "Abstract RWR"`; now this one does too.
- **EW page:** new `RNG` button (OSS 1), `FAR`, `MED`, `NEAR`. The receiver gives signal strength, not distance, so each step spreads the strong signals; weaker ones stay on the outer ring. Known radars show short names (`SA3`, `SA10`).
- **Hellfire did not follow the laser.** The DCS AGM-114K seeker sees 8 degrees (APKWS: 40) and relies on the launching aircraft to point it. In level flight the spot is some 20 degrees below the nose. New own missile `A29B_AGM_114K` in `missiles.lua`, with the DCS airframe, motor and autopilot and a 60 degree seeker, on the DCS M272 rail (`{A29B_AGM114Kx2}`). It replaces `AGM114x2_OH_58` on the pylons, so saved missions must be loaded again with the new item.
- **Stores of the lost wing kept flying in formation.** `weapon_system.lua` now jettisons the stations of a wing when its damage argument (225 / 224 left, 215 / 214 right) reaches 1. It also covers wings shot off.
- **Checked outside the game:** selection and release of the new missile, jettison of the right stations, EW page names, sides and ranges, `missiles.lua` with stubbed DCS functions.
- **To check in DCS:** contacts on the EW page and their side; Hellfire guidance and fit on the pylon; whether the Sidewinders and the rails also fall with the wing.

### 2026-12-25 — Second DCS test by Pipo: EW contacts outside the screen, one Hellfire per pylon

- **Confirmed in DCS:** the RWR now receives contacts (SA-10, P-19, E-3A), so the missing `RWR = "Abstract RWR"` was the cause.
- **Contacts drawn outside the CMFD, over the scenery:** `move_up_down_using_parameter` works in metres, not in screen units. `CMFD_EW.lua` now multiplies the radius by `GetScale()`, as the FLIR page does.
- **Two AGM-114 selected, one visible:** `dcs.log` had `Can't open model A29B_M272`. The rail did not load, its connectors were missing and both missiles sat on the same point. An adapter in `Elements` needs the name of the model file (`M272`).
- **To check in DCS:** contacts inside the rings and on the right side; two missiles side by side on the rail; laser guidance; stores of a lost wing.

### 2026-12-25 — RWR lock and launch tones; third DCS test by Pipo

- **Confirmed in DCS by Pipo:** contacts inside the EW page, two Hellfires on the rail and laser guidance, wing torn off with its stores falling.
- **New `Systems/alarm_rwr.lua`,** run by `alarm.lua`: DCS's own sounds `Aircrafts/Cockpits/RWR/LockNewUS` (a radar locked on us, `SIGNAL` 2) and `LaunchWarningUS` (missile guidance, `SIGNAL` 3), in their own channel so the voice alarms are still heard. The `avSimpleRWR` device does not play them by itself. `VOLUME` changes them, never below 40 %.
- **Checked outside the game:** search is silent; lock, launch, back to lock, lost contact, RWR off, and launch together with a voice alarm.
- **To check in DCS:** both tones are heard and stop when the threat ends.
- **EW page kept as it is** (owner's decision). Threat rings belong on the HSD, as on the F-16.

### 2026-12-25 — SAM rings of the mission on the HSD (as on the F-16)

- **Goal:** show the enemy SAM sites known before take-off, with the maximum range of their type.
- **New `Systems/CMFD/threats.lua`:** reads the mission that DCS leaves unpacked in `<temp>/DCS/Mission/mission`. The file is used only if it has our own route (`get_mission_route()`), which proves it is the mission being flown and gives our side. Any failure means no rings, never an error.
- **Shown:** enemy vehicles of the `LAUNCHERS` table, launchers of one type within 5 km joined into one site. **Not shown:** groups hidden on the map or on the MFD, late activation, ships, guns.
- **Fixed picture:** positions at the start of the mission. Moved or destroyed sites are not updated. The mission file has no live data.
- **Ranges:** DCS's threat ranges as listed by the public pydcs project; SA-2, SA-5, Rapier and NASAMS match DCS's own open files.
- **`hsd.lua`:** the 21 circles of the avoid areas are shared. The DTC has priority and keeps its numbers; the nearest SAM sites use the free ones and show a name. Lines are cut at the edge of the page. Updated 10 times per second instead of 50: `update_hsd` went from about 350 to 195 us per call outside the game.
- **Pilot control:** `INT` on the DCTL page hides both, as it already did for the avoid areas.
- **Checked outside the game** with the owner's mission (SA-3, SA-6, SA-10): rings at 20 and 80 NM, DTC area together with them, hidden groups, wrong mission, missing and broken file.
- **To check in DCS:** rings and names on the page; a multiplayer client, where the unpacked mission may not exist.
- **Not done:** AWACS tracks. No datalink device usable by a mod was found.

### 2026-12-25 — HSD drawn over the ADHSI; ADHSI views; round rings; RWR tones until WARNING

- **Pipo's test in DCS:** SAM rings shown and the launch tone heard. Problems: rings not round, HSD drawings over the attitude indicator of the ADHSI, no lock tone.
- **Cause of the overlap:** since all the CMFD pages load as one page (Issue #15), they share one list of element names. `CMFD_HSD.lua` and `CMFD_ADHSI.lua` used the same names (`HSI_Origin`, `HSI_Origin_Rot`, `HSI_GPS_Origin`), so the HSD was drawn on the ADHSI, at the HSD range, and was missing from its own page. `CMFD_Menu1.lua` had the same problem with `osb_txt_*`. **Rule:** a name used as `parent_element` must not repeat in another page.
- **New map** (`Systems/CMFD/map.lua`, `Indicator/CMFD_MAP.lua`, `CMFD_MAP_defs.lua`): one drawing for the HSD and the ADHSI, per CMFD, with the range of the page shown. 320 lines are shared by the circles according to their size (gap to a true circle up to 0.0015 of half the screen), and each circle is cut at the edge of the map. It replaces the 16-line circles of `hsd.lua`.
- **ADHSI:** button OSS 25 `VIEW` changes between `SPLIT`, `ADI` (attitude only) and `HSI` (map only), separately for each CMFD. `RAD` (OSS 22/23) changes the range of the map in `SPLIT` and `HSI`. `DCLT` hides the rings and the extra waypoints.
- **HSD:** the DEP/CTR button (OSS 7) used a parameter that was never created and gave a Lua error; it now moves the centre of the map. Rings and waypoints stop at the line above the message area.
- **RWR tones** (`alarm_rwr.lua`), as asked by Pipo: they go on until the WARNING button is pressed, even if the threat ends. After that they return with a worse threat, or with a new one after 3 s without the last. DCS's `LockNewUS` was not heard (cause not found), so the lock tone is now our own `ToneRwrLock` (five 1 kHz pulses per second).
- **Checked outside the game:** all pages load, no repeated parent name, drawings of the three ADHSI views and of the HSD, 21 circles at once, tones in sequence.
- **To check in DCS:** the three views, the HSD page back in its place, DEP/CTR, the lock tone and the WARNING button.
- **Result:** all confirmed in DCS by Pipo on 2026-12-25 ("everything works"). Goes in `v1.5.0`.
