# Instruções para IAs Trabalhando neste Repositório (A-29B Super Tucano by Pipo)

> **Identidade do Projeto:** Este repositório (`peniku/a-29b-BR`) é o módulo A-29B Super Tucano para DCS World **by Pipo**, baseado no projeto original iniciado por **Luiz Renault** ([`luizrenault/a-29b-community`](https://github.com/luizrenault/a-29b-community)). Sempre reconheça e referencie estas modificações como **by Pipo**, mantendo os créditos ao projeto original.

> **REGRA OBRIGATÓRIA — SINCRONIZAÇÃO COM O GITHUB (TRABALHO COLABORATIVO):**
> Mais de uma pessoa trabalha neste repositório (`peniku` e `FellOmega-Rep`). **SEMPRE**, antes de iniciar qualquer análise, edição, build de `.EDM`/texturas ou commit:
> 1. Execute `git fetch origin` e verifique `git status -sb` e `git log HEAD..origin/main --oneline` (e `git branch -a`) para conferir se o repositório local está exatamente igual ao `origin/main` no GitHub.
> 2. Se houver commits novos no GitHub (especialmente em arquivos binários como `.EDM`, `.dll`, `.png`/`.dds`), **PARE e avise o usuário** para sincronizar (`git pull`) antes de mexer em qualquer arquivo, evitando conflitos ou sobrescrever o trabalho do outro colaborador.

> **REGRA OBRIGATÓRIA — BRANCHES:**
> 1. Nunca faça commit direto na `main`. Cada tarefa tem a sua branch, criada a partir da `main` atualizada: `pipo/<tarefa>` ou `fellomega/<tarefa>`.
> 2. Se houver alterações sem commit, avise o usuário antes de trocar de branch. Nunca use stash, reset ou descarte sem ele pedir.
> 3. Antes de trocar de branch, confirme que o DCS está fechado: a branch aberta é a que o jogo carrega.
> 4. Antes de alterar `.EDM`, texturas ou `.dll`, confira se outra branch ou pull request aberto mexe no mesmo arquivo. Se mexer, PARE e avise.
> 5. Depois do teste aprovado no DCS, e quando o usuário pedir, envie a branch e abra um pull request em inglês para a `main`.

> **REGRA OBRIGATÓRIA:** Antes de fazer qualquer análise, sugestão ou alteração neste projeto, **LEIA PRIMEIRO**:
> - [`FM_INVESTIGATION.md`](./FM_INVESTIGATION.md) — tudo sobre o Flight Model (`A29B_EFM.dll`, `FM/config.lua`, `A-29B.lua`, testes no DCS).
> - [`COCKPIT_3D_TEXTURES.md`](./COCKPIT_3D_TEXTURES.md) — tudo sobre o 3D (`Cockpit_A-29B.EDM`) e melhorias de texturas/PBR do cockpit.

## Regras de Documentação Contínua (Local + GitHub)
1. **Idioma no GitHub (OBRIGATÓRIO — English Only):** A partir de agora, **TODAS as GitHub Issues, comentários em issues, Pull Requests, Release Notes e mensagens de commit enviados ao GitHub DEVEM ser escritos em inglês (English)**! (A conversa no chat com o usuário continua em português, salvo pedido em contrário.)
2. **Tudo o que for descoberto, testado, alterado ou revertido DEVE ser registrado** em `FM_INVESTIGATION.md` (para Flight Model) ou `COCKPIT_3D_TEXTURES.md` (para 3D e texturas).
3. **SEMPRE documentar tudo no GitHub:** toda correção, descoberta ou ajuste relevante deve ser commitada na branch da tarefa, enviada para `origin` (`peniku/a-29b-BR`) e integrada à `main` por pull request (quando o usuário pedir), e registrada como comentário (ou fechamento) na respectiva GitHub Issue (`gh issue comment` / `gh issue close`), **sempre em inglês**.
4. Nunca assuma que a `bin/avSimplest.dll` tem código-fonte disponível aqui — o projeto original foi abandonado pelo autor e só existem os binários compilados e os arquivos Lua.
5. Registre sempre:
   - O objetivo do teste/mudança.
   - Quais arquivos e linhas foram alterados.
   - O resultado observado pelo usuário no DCS World.
   - Próximos passos ou decisão de manter/reverter.
6. **Manter o `README.md` sempre atualizado (OBRIGATÓRIO):** A cada nova release ou melhoria relevante publicada, **SEMPRE atualizar** (em inglês) a seção `## Summary of Improvements (by Pipo)` (incluindo o link de `Latest Release` e a versão exata de cada melhoria) e o `# Changelog` no `README.md`.

## Armadilhas Conhecidas (O que NUNCA fazer — Evitar Travamento em `Spawn Objects`)
1. **EFM (`FM/src/A29B_EFM.cpp`):** NUNCA exportar callbacks opcionais fora do `ED_FM_Template` oficial sem teste isolado (`ed_fm_make_balance`, `ed_fm_wind_vector_field_*`, `ed_fm_LERX_vortex_update`, `ed_fm_pop/push_simulation_event`). Exportá-los causou travamento em 100% de 1 núcleo de CPU em `Spawn Objects` no DCS 2.9.
2. **Patch binário em `Cockpit/Shape/Cockpit_A-29B.EDM` (precaução — suspeita não confirmada):** Evitar alterar `itype` de `uint8` (`0`) para `uint16` (`1`) (ex.: no nó `[38] Front glass`) ou aplicar subdivisão excessiva (Nível 2 / `1.098 -> 19.040` tris). *Nota:* essa causa **não foi isolada** (outras malhas já usam `uint16` e travamentos intermitentes em `Spawn Objects` ocorreram depois sem mudar `itype` — ver Issue #15 e #17), mas mantemos a regra por precaução. **Sempre validar antes no `ModelViewer2.exe`** e manter `Cockpit_A-29B.EDM.bak`.
3. **Indicadores Lua (`Cockpit/Scripts/Indicator/Indicator_defs.lua`, `HUD/symbology_defs.lua`, `CMFD_init_COMMON.lua`, `HUD_page_init.lua`, `UFCP_page_init.lua`, `BFI/init.lua`):**
   - NUNCA usar `CreateElement "ceStringSLine"` com fontes `ceTexPolyFont` (como `font_CMFD`, `a29b_font_hud`, `font_Arial`). Sempre usar `ceStringSLine` apenas para fontes `ceSLineFont` (`font_stroke_HUD*`) e `ceStringPoly` para o restante.
   - **NUNCA declarar múltiplos `page_subsets` paralelos** nos indicadores da `avSimplest.dll` (`CMFD`, `HUD`, `UFCP`, `BFI`): no DCS 2.9 MT, `ccIndicator::initPages` carrega múltiplos `page_subsets` em threads paralelas simultaneamente e gera race condition em `CockpitBase.dll!fictional_value::operator=` (loop infinito em `Spawn Objects` — provado por captura de pilha ao vivo na Issue #15!). Sempre manter 1 único `page_subset` sequencial (`*_ALL.lua`).

