# Instruções para IAs Trabalhando neste Repositório (A-29B Super Tucano DCS)

> **REGRA OBRIGATÓRIA:** Antes de fazer qualquer análise, sugestão ou alteração neste projeto, **LEIA PRIMEIRO**:
> - [`FM_INVESTIGATION.md`](./FM_INVESTIGATION.md) — tudo sobre o Flight Model (`A29B_EFM.dll`, `FM/config.lua`, `A-29B.lua`, testes no DCS).
> - [`COCKPIT_3D_TEXTURES.md`](./COCKPIT_3D_TEXTURES.md) — tudo sobre o 3D (`Cockpit_A-29B.EDM`) e melhorias de texturas/PBR do cockpit.

## Regras de Documentação Contínua
1. **Tudo o que for descoberto, testado, alterado ou revertido DEVE ser registrado** em `FM_INVESTIGATION.md` (para Flight Model) ou `COCKPIT_3D_TEXTURES.md` (para 3D e texturas).
2. Nunca assuma que a `bin/avSimplest.dll` tem código-fonte disponível aqui — o projeto original foi abandonado pelo autor e só existem os binários compilados e os arquivos Lua.
3. Registre sempre:
   - O objetivo do teste/mudança.
   - Quais arquivos e linhas foram alterados.
   - O resultado observado pelo usuário no DCS World.
   - Próximos passos ou decisão de manter/reverter.

## Armadilhas Conhecidas (O que NUNCA fazer — Evitar Travamento em `Spawn Objects`)
1. **EFM (`FM/src/A29B_EFM.cpp`):** NUNCA exportar callbacks opcionais fora do `ED_FM_Template` oficial sem teste isolado (`ed_fm_make_balance`, `ed_fm_wind_vector_field_*`, `ed_fm_LERX_vortex_update`, `ed_fm_pop/push_simulation_event`). Exportá-los causou travamento em 100% de 1 núcleo de CPU em `Spawn Objects` no DCS 2.9.
2. **Patch binário em `Cockpit/Shape/Cockpit_A-29B.EDM`:** Alterar buffers de vértices/índices diretamente no `.EDM` (especialmente trocar `itype` de `uint8` para `uint16` ou expandir `1.098 -> 19.040` triângulos) causou crash `ACCESS_VIOLATION` / travamento em `Spawn Objects` (`CockpitBase.dll -> ccIndicatorPage::load`). **Sempre validar qualquer `.EDM` modificado no `ModelViewer2.exe` e manter `Cockpit_A-29B.EDM.bak` antes de publicar em Release.**

