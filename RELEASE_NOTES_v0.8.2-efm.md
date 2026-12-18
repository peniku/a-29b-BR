# A-29B Super Tucano (DCS World) — Release `v0.8.2-efm`

> **Versão de testes comunitária — Correção de sensibilidade dos comandos no EFM + Suavização 3D do arco do canopy**

---

## O que mudou desde a `v0.8.1-efm`

### 1. Flight Model (`bin/A29B_EFM.dll`) — Correção de Sensibilidade Excessiva nos Comandos (Issue #7)
- **Problema na `v0.8.1-efm`:** As derivadas aerodinâmicas (`Cm_de`, `Cl_da`, `Cn_dr`) eram multiplicadas diretamente pelo input `[-1..+1]` sem multiplicar pelo ângulo físico de deflexão das superfícies em radianos (~20°), resultando em **3x–4x autoridade excessiva** (ex.: taxa de rolagem teórica de `427°/s` a 250 KCAS).
- **Correções aplicadas (`FM/src/A29B_EFM.cpp`, `bin/A29B_EFM.dll`):**
  - **Deflexões físicas reais em radianos:** profundor `±20°`, aileron `±20°`, leme `±25°`.
  - **Atuadores com limite de taxa (*rate-limited*):** inspirados no EFM do `A-4E-C` (`5.5/s` pitch/yaw, `7.0/s` roll), eliminando trancos bruscos no manche.
  - **Atenuação por pressão dinâmica (*q-limiting*):** acima de ~165 KCAS, as superfícies endurecem progressivamente (até `-42%` em pitch / `-45%` em leme a 300 KCAS), simulando comandos mecânicos reais.
  - **Amortecimento filtrado de $\dot{\alpha}$ (`Cm_adot = -6.0`) e $\dot{\beta}$ (`Cn_bdot = +0.08`):** nariz mais firme e sem *porpoising* (com supressão em solo abaixo de 25 m/s).
  - **Rotação de momentos *Stability → Body axes*** (clamped `±45°`).
- **Resultados offline (8/8 PASS):**
  - Taxa de rolagem a 250 KCAS reduzida de `427°/s` para **`131,6°/s`** (realista para o A-29B).
  - Rudder cheio + solto: derrapagem controlada de `-12,7°`, amortecendo limpo para `|wy| = 0,02°/s` e `|beta| = 0,16°`.
  - Subida vertical (+90°) e motor PT6A-68C/EICAS preservados (`0 NaNs`, `Ng 64,6% -> 99,9%`, `11.886 N`).

### 2. Cockpit 3D (`Cockpit/Shape/Cockpit_A-29B.EDM`) — Suavização Cirúrgica do Arco do Canopy, Para-Brisa e Vidro (Issue #2)
- **Problema anterior:** A moldura do canopy tinha apenas `1.098` triângulos, deixando o arco superior bem "quadriculado"/facetado visto do assento do piloto.
- **Correção aplicada (Blender 4.5 Catmull-Clark nível 2 + *smart edge crease* + recálculo de normais suaves e tangentes MikkTSpace):**
  - **`BX_LOD_100` (arco/moldura móvel do canopy):** `1.098` → **`19.040` triângulos**
  - **`External` (moldura do para-brisa + bordas do cockpit):** `646` → **`11.328` triângulos**
  - **`BY_LOD_100` (vidro do canopy):** `596` → **`10.320` triângulos**
  - **`Front glass` (vidro do para-brisa):** `42` → **`848` triângulos**
- **Integridade preservada:** Todo o restante do `Cockpit_A-29B.EDM` (materiais, animações, conectores de HUD/CMFD/UFCP, botões clicáveis `PNT_*`, painel, assento e controles) permaneceu **100% idêntico bit-a-bit** ao original.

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
- **[Issue #2 (3D Canopy)](https://github.com/peniku/a-29b-BR/issues/2):** Acabamento curvo do arco superior do canopy, encaixe dos espelhos, transparência do vidro e animação de abrir/fechar o canopy.
