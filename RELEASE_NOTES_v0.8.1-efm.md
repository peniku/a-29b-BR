# A-29B Super Tucano — Versão do Pipo (DCS World) — Release `v0.8.1-efm`

> **Versão do Pipo — Novo Flight Model 6-DOF Independente (`A29B_EFM.dll`)**
> *Baseado no projeto comunitário original iniciado por **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).*

---

## O que foi feito e corrigido nesta versão

### 1. Novo External Flight Model (EFM) 6-DOF em C++ (`bin/A29B_EFM.dll`)
O projeto original utilizava a `bin/avSimplest.dll` (código-fonte C++ fechado/abandonado) tanto para os aviônicos quanto para um Flight Model simplificado (`ExternalSFM`).

Nesta versão, **desacoplamos completamente o Flight Model dos aviônicos**:
- **`bin/avSimplest.dll`** permanece carregada intacta **apenas para os aviônicos** (HUD, CMFDs, FLIR, ILS, sistema de armamentos e rádios).
- **`bin/A29B_EFM.dll`** (código-fonte aberto em `FM/src/A29B_EFM.cpp`, compilado contra a API oficial do DCS World 2.9) assume toda a física de voo 6-DOF.

### 2. Correção do giro no próprio eixo ao usar o Rudder (Yaw Spin)
- **Problema anterior:** Ao aplicar rudder, o avião entrava em rotação contínua em torno do próprio eixo devido a momento de inércia em yaw superdimensionado (`Iyy = 40.927 kg·m²`), estabilidade direcional fraca e falta de amortecimento aerodinâmico em guinada frente ao *prop-wash*.
- **Correção aplicada:**
  - Modelagem completa lateral-direcional na `A29B_EFM.dll`: estabilidade direcional realista (`Cn_beta = 0.155`), forte amortecimento de taxa de guinada (`Cn_r = -0.48`), autoridade equilibrada de leme (`Cn_dr = 0.060`), acoplamento natural diedro yaw-roll (`Cl_beta = -0.095`) e *prop-wash* fisicamente limitado na cauda.
  - Momentos de inércia corrigidos em `FM/config.lua` de `{14056, 40927, 30700}` para **`{5800, 14500, 11500}`** (proporcionais ao peso vazio real de 3.356 kg do Super Tucano).

### 3. Correção do "travamento no ar" na subida vertical / estol ("Modo Drone")
- **Problema anterior:** Ao subir verticalmente em linha reta (ou no ápice de um looping), a aeronave "congelava" / pairava no ar antes de começar a cair, devido a singularidades de ângulos de Euler / velocidade zero no `ExternalSFM` e empuxo estático constante de `17.000 N` em `0 KCAS`.
- **Correção aplicada:**
  - Aerodinâmica **100% vetorial em eixos do corpo** — imune a *gimbal lock* em ±90° de pitch e sem travamento ou `NaN` quando `V -> 0`.
  - Modelo contínuo **360° de estol e pós-estol** com quebra de sustentação suave (~15,5° limpo / ~14° com flaps) e momento natural de picada (*pitch-down*) para recuperação realista.
  - Propulsão turboélice **PT6A-68C (1.600 shp)** baseada em potência e curva de eficiência da hélice (~11,9 kN estático máximo, `T/W ≈ 0,31`), com spool, Ng (`64,6%` idle → `100%` máx.), Np (`1.200` → `2.000 RPM`), T5 e consumo sincronizados com o EICAS do cockpit.

### 4. Correções de Trem de Pouso, Sistemas e Estabilidade no Carregamento
- **Assimetria do trem de pouso corrigida (`FM/config.lua`):** o trem principal direito tinha metade do amortecimento de compressão (`/2.0`) e raio de roda diferente (`0.53` vs `0.563` do esquerdo) — ambos igualados.
- **Sistemas integrados na `A29B_EFM.dll`:** trem de pouso, flaps, freio aerodinâmico, freios diferenciais + parking brake, Nose Wheel Steering (NWS) com atenuação por velocidade, trim 3 eixos, efeito solo, piloto automático básico (Attitude / Altitude Hold) e telemetria `ed_fm_debug_watch` (`Ctrl+Pause`).
- **Compatibilidade DCS 2.9:** removidos callbacks opcionais que causavam travamento em `Spawn Objects`, validado em voo no DCS 2.9 (`dt = 0.006s`).

### 5. Documentação Técnica e Código-Fonte Aberto do EFM
- `FM/src/A29B_EFM.cpp` — Código-fonte C++ completo do novo EFM.
- `FM/src/build.ps1` — Script PowerShell para recompilar `bin/A29B_EFM.dll` em 1 comando (via `zig c++`).
- `FM/src/test_physics.cpp` — Suíte de testes físicos offline (rudder, subida vertical e motor PT6A-68C).
- `FM_INVESTIGATION.md` e `AGENTS.md` — Base de conhecimento técnica contínua para desenvolvedores e IAs.

---

## Como Instalar (Testadores)

1. Baixe o arquivo **`A-29B-v0.8.1-efm.zip`** nos *Assets* desta Release.
2. Extraia a pasta **`A-29B`** dentro de:
   ```text
   Saved Games\DCS\Mods\aircraft\
   ```
   *(Caminho final esperado: `Saved Games\DCS\Mods\aircraft\A-29B\entry.lua`)*
3. Se já tinha uma versão antiga do A-29B instalada, **remova ou faça backup da pasta antiga** antes de extrair.
4. Na primeira vez que carregar uma missão com o A-29B, o DCS pode levar 1–2 minutos compilando shaders do cockpit (`fxo`); nas próximas vezes carrega em segundos.

---

## O que testar e reportar

- **Rudder em cruzeiro:** dê pedal forte e solte — verifique se a guinada estabiliza sem girar no eixo.
- **Subida vertical (90°) e estol:** suba até zerar velocidade e verifique se cai naturalmente sem travar no ar.
- **Sensibilidade geral:** taxa de rolagem, autoridade de pitch, velocidade máxima/cruzeiro, decolagem, pouso e taxi/freios.
- **Dica:** pressione **`Ctrl + Pause`** no DCS para exibir a telemetria `A29B_EFM` no canto superior esquerdo (KCAS, AoA, AoS, Ng, TQ, Empuxo, taxas `wx/wy/wz`).
