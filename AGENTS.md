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
