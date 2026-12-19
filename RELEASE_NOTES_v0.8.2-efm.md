# A-29B Super Tucano — Versão do Pipo (DCS World) — Release `v0.8.2-efm`

> **Versão do Pipo — Correção de sensibilidade dos comandos no EFM (aprovada em voo no DCS 2.9)**
> *Baseado no projeto comunitário original iniciado por **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)).*

---

## O que mudou desde a `v0.8.1-efm`

### Flight Model (`bin/A29B_EFM.dll`) — Correção de Sensibilidade Excessiva nos Comandos (Issue #7)
- **Problema na `v0.8.1-efm`:** As derivadas aerodinâmicas (`Cm_de`, `Cl_da`, `Cn_dr`) eram multiplicadas diretamente pelo input `[-1..+1]` sem multiplicar pelo ângulo físico de deflexão das superfícies em radianos (~20°), resultando em **3x–4x autoridade excessiva** (ex.: taxa de rolagem teórica de `427°/s` a 250 KCAS).
- **Correções aplicadas (`FM/src/A29B_EFM.cpp`, `bin/A29B_EFM.dll`):**
  - **Deflexões físicas reais em radianos:** profundor `±20°`, aileron `±20°`, leme `±25°`.
  - **Atuadores com limite de taxa (*rate-limited*):** inspirados no EFM do `A-4E-C` (`5.5/s` pitch/yaw, `7.0/s` roll), eliminando trancos bruscos no manche.
  - **Atenuação por pressão dinâmica (*q-limiting*):** acima de ~165 KCAS, as superfícies endurecem progressivamente (até `-42%` em pitch / `-45%` em leme a 300 KCAS), simulando comandos mecânicos reais.
  - **Amortecimento filtrado de $\dot{\alpha}$ (`Cm_adot = -6.0`) e $\dot{\beta}$ (`Cn_bdot = +0.08`):** nariz mais firme e sem *porpoising* (com supressão em solo abaixo de 25 m/s).
  - **Rotação de momentos *Stability → Body axes*** (clamped `±45°`).
- **Resultados validados (offline 8/8 PASS + voo real no DCS 2.9):**
  - Taxa de rolagem a 250 KCAS reduzida de `427°/s` para **`131,6°/s`** (realista para o A-29B).
  - Rudder cheio + solto: derrapagem controlada de `-12,7°`, amortecendo limpo para `|wy| = 0,02°/s` e `|beta| = 0,16°`.
  - Subida vertical (+90°) e motor PT6A-68C/EICAS preservados (`0 NaNs`, `Ng 64,6% -> 99,9%`, `11.886 N`).

### Nota sobre o 3D do Canopy (Issue #2)
- O patch binário experimental em `Cockpit_A-29B.EDM` foi **revertido** nesta release após causar travamento/crash em `Spawn Objects` (`CockpitBase.dll`). Esta release inclui o `Cockpit_A-29B.EDM` original estável; a suavização 3D voltará a ser trabalhada na Issue #2 com validação prévia no `ModelViewer2`.

---

## Como Instalar (Testadores)

1. Baixe o arquivo **`A-29B-v0.8.2-efm.zip`** nos *Assets* desta Release.
2. **Apague a pasta antiga** `Saved Games\DCS\Mods\aircraft\A-29B` (se existir).
3. Extraia o conteúdo do `.zip` dentro de:
   ```text
   Saved Games\DCS\Mods\aircraft\
   ```
   *(Caminho final esperado: `Saved Games\DCS\Mods\aircraft\A-29B\entry.lua`)*

---

## O que testar e comentar nas Issues

- **[Issue #7 (Flight Model)](https://github.com/peniku/a-29b-BR/issues/7):** Sensibilidade de pitch/roll/rudder, estabilidade do nariz, velocidade de cruzeiro/estol e subida vertical (`Ctrl + Pause` exibe telemetria `A29B_EFM`).
