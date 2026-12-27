# Mapa de Cobertura Mecânica da Norma — cláusula × mecanismo

> **Natureza:** documento permanente de auditoria deste repositório (membro 1 do agregador gost#90; ticket desta auditoria: gost#92).
> Não é texto normativo e não substitui a SPEC de nenhuma camada: é o retrato, cláusula por cláusula, de **qual mecanismo mecânico executa cada cláusula** — ou da ausência dele.
>
> **Fontes da auditoria:** SPEC da GOST 3.3.0 (este repo), SPEC da GOSPLAN 1.3.0, perfis Kollontai 2.5.0 e Lilya 2.5.0 (cadeia da cascata de 2026-12), catálogos `rules.toml` das quatro camadas, guardas do cccp (`governance`, `ddtdd`, `hook_runner`, `lua_rules`, `release`, `profile`), motor lunokhod (`engine.rs`) e workflows de CI dos repos normativos e de produto exemplares.
>
> **Linha de base:** auditoria executada em 2026-12-19 sobre as versões então vigentes (GOST 3.2.0, GOSPLAN 1.1.0, Kollontai 2.4.0, Lilya 2.4.0); publicada neste repo em 2026-12-27, com a atualização de estado ao fim do Resumo. As tabelas registram a linha de base; o que mudou depois dela está nomeado na atualização, sem reescrever o retrato original.
>
> **Como ler:** *Mecanismo atual* = regra de catálogo (avaliável pelo lunokhod), guarda do cccp, check de CI canônica/exemplar, ou **NADA**.
> *Verificabilidade* = **Mecânica** (máquina decide sem interpretar intenção) ou **Julgamento** (exige leitura humana/agente).
> *Lacuna?* = **Sim** (mecânica sem mecanismo), **Parcial** (mecanismo cobre só parte da cláusula), **Não**.
> Linhas marcadas *(agrupado)* fundem cláusulas textuais menores da mesma seção, conforme o escopo da auditoria.

## Resumo (contagens)

- **Unidades de cláusula mapeadas (linhas das tabelas):** 149
- **Com algum mecanismo (catálogo, cccp, CI ou combinação):** 111
- **Com NADA:** 38
- **Mecanizáveis sem regra/mecanismo completo (Lacuna = Sim ou Parcial):** 104
- **Regras de catálogo existentes:** 44 — GOST 5 (`.gost/rules.toml` ≡ `specs/rules.toml`), GOSPLAN 12 (`rules.toml` da raiz), Kollontai 18, Lilya 9.
  - ⚠️ **Correção ao pressuposto do agregador:** a GOSPLAN **tem** catálogo — 12 regras no `rules.toml` da raiz do repo `gosplan`. O que ela não tem é `.gost/rules.toml` compilado (`.gost/` só tem `delivery.toml` e `metadata.json`). O lunokhod carrega `rules.toml` da raiz como um dos caminhos (`engine.rs:413-420`), mas o fluxo de cascata/`assemble` distribui `.gost/rules.toml` — a GOSPLAN está fora desse caminho.
  - ⚠️ **Catálogos compilados defasados:** em Kollontai e Lilya, o `.gost/rules.toml` difere do `rules.toml` da raiz: no compilado, **todas** as regras constam `error`; na raiz, as reclassificações da diretriz de severidades (GOST §17) já rebaixaram várias para `warn` (ex.: KOLLONTAI-001/002/005/011/014/015, LILYA-002/006). Quem avalia pelo `.gost/` avalia severidade velha.
  - ⚠️ **Artefato legado concorrente:** `gost/specs/rules.json` (v2.0.0) declara 22 checks nomeados (`GOST-01-LICENSE` … `GOST-27-DDD`) que **não são** o formato do lunokhod (TOML+Lua) e **não são executados** por ele; o `cccp profile assemble` inclusive apaga `rules.json` (`profile.rs:898`). A numeração dele (GOST-01…27, dois dígitos) é incompatível com a do catálogo vigente (GOST-001…005) e com a da SPEC (§10.3 cita `GOST-24`, §3.2 cita `GOST-26`, §12 cita `GOST-27`, governança cita `GOST-25`). Ele chega a **exigir** `GOSTVER` na raiz — arquivo que a SPEC §3.1 **proíbe**. É a violação do §2.4 (unicidade canônica) dentro do próprio repo da norma.
  - ⚠️ **O portão de conformidade da CI é opcional na prática:** nos workflows dos repos normativos, o passo é `if command -v cccp; then cccp check --strict; fi` seguido de `echo "…passed"` — **sem o binário, a esteira fica verde sem avaliar regra nenhuma**. E em repo de produto (lauda, `.forgejo` e `.github`), **não há** `cccp check`/lunokhod: só fmt/clippy/testes do projeto.
- **Achado crítico (não é lacuna, é anti-mecanismo):** existe um canal de dispensa **sem auditoria** — `cccp config disable <regras>` grava `DISABLED_RULES=` em `.gost/config` (`cccp/src/main.rs:935`, `lua_rules.rs:69`) e o lunokhod **honra** o desligamento (`engine.rs:561`, status `Skip`). Não exige ticket, motivo, nem autoria humana — enquanto o waiver canônico (§14.2) exige ticket + motivo ≥20 caracteres e **proíbe agente de IA de criar/editar waiver**. Pior: a diretiva canônica `gost-ignore:` **não é interpretada** nem pelo lunokhod nem pelo cccp (grep sem ocorrências no código de avaliação) — o waiver auditado não tem mecanismo, e o mecanismo que existe não é auditado.

---

## Atualização de publicação (2026-12-27)

Estado conferido ao publicar este mapa como documento permanente (gost#92). As tabelas acima são a linha de base de 2026-12-19; o que mudou desde então:

- **Família 1 (waiver/bypass) avançou:** a regra **GOST-006** (`WAIVER-TICKET-REFERENCE-REQUIRED`, escopo `project`) foi implementada no catálogo compilado do avaliador (lunokhod#23): waiver em `custom_rules.json` ou diretiva `gost-ignore:` sem referência a ticket e motivo passou a ser inexistente perante o motor. Restam da família: gost#93 (§14.2 nomeia o mecanismo e a proibição de bypass por agente, neste repo), lunokhod#34 (motor recusa bypass de agente) e cccp#223 (`config disable` exige o mesmo rito) — enquanto esses não fecham, o canal `DISABLED_RULES` segue sendo o anti-mecanismo descrito no Resumo.
- **Família 4 (versão/artefato) avançou na cláusula:** o bump canônico foi incorporado ao §4.1 (gost#89, com `ERR_BUMP_PUSH`); a regra executável correspondente é o gost#91, ainda aberto.
- **Conversões abertas a partir das 9 famílias** (membros do agregador gost#90): gost#93, gost#94, gost#95, gost#96, gost#97, gost#98, gost#100, gosplan#29, gosplan#30, gosplan#31, kollontai#41, kollontai#42, lilya#38, lunokhod#34, cccp#223, cccp#224 — o estado vivo de cada um é o da forja; este mapa é a origem, não o acompanhamento.
- **Prova de vermelho (§5.3/GOSPLAN-012):** a forma shell da spec-207 já existe no código-fonte do cccp, mas **não** no binário instalado (v3.2.2) — bloqueio provado ao vivo no ciclo do gost#94 em 2026-12-27 e já ticketado (cccp#236, lunokhod#38). Para projeto shell, a prova segue, na prática, só-Rust.
- **Cascata nova:** as quatro camadas foram republicadas (GOST 3.3.0, GOSPLAN 1.3.0, Kollontai 2.5.0, Lilya 2.5.0); a recontagem de regras pós-cascata e pós-conversões é trabalho do laudo consolidado do agregador gost#90, não deste mapa.

**Contagem final desta auditoria (linha de base):** 149 unidades de cláusula mapeadas nas quatro camadas — 111 com algum mecanismo (regra de catálogo, guarda do cccp, check de CI ou combinação), 38 com **NADA**, e 104 mecanizáveis sem mecanismo completo (lacuna Sim ou Parcial). Catálogos executáveis na linha de base: 44 regras (GOST 5, GOSPLAN 12, Kollontai 18, Lilya 9).

## 1. GOST (fundamental; linha de base 3.2.0) — catálogo: GOST-001..005

| Cláusula | Mecanismo atual | Verificabilidade | Lacuna? |
|---|---|---|---|
| GOST-001 — `.gost/profile.toml` existe e não-vazio (§3) | Catálogo GOST-001 (`root`, error) — só existência/conteúdo não-vazio | Mecânica | Parcial |
| GOST-002 — `LICENSE` na raiz (§3) | Catálogo GOST-002 — só existência/não-vazio; menor permissividade (§3.1) e tipologia (§3.2) fora | Mecânica | Parcial |
| GOST-003 — `VERSION` é SemVer 2.0 (§4.1) | Catálogo GOST-003 — só sintaxe do arquivo isolado | Mecânica | Parcial |
| GOST-004 — `README.md` na raiz (§3) | Catálogo GOST-004 — só existência/não-vazio; teto de 50 linhas é KOLLONTAI-001 | Mecânica | Parcial |
| GOST-005 ≡ GOST-24 — zero binários no git (§10.3) | Catálogo GOST-005 (`git-history`) — extensões `.apk/.exe/.so/.bin/.dll/.dylib`; a SPEC §10.3 também veda ELF, `.tar.gz/.zip/.deb/.rpm` (fora da lista) | Mecânica | Parcial |
| GOST-006 — Waivers auditados: ticket + motivo ≥20, IA proibida de criar/editar (§14.2) | **NADA** no motor (sem parsing de `gost-ignore:`/`custom_rules.json` no lunokhod/cccp); existe o anti-mecanismo `DISABLED_RULES` sem ticket/motivo (ver Resumo) | Mecânica | Sim |
| GOST-25 — Remotes: `origin` único de push, espelhos `pushurl=no_push`, quarentena `inbox/*` (§15) | cccp `governance.rs`: `enforce_mirror_pushurl_safety` (só roda no `inbox accept`), `cmd_inbox_*`, `cmd_epic_*`; + GOSPLAN-011 (parcial) | Mecânica | Parcial |
| GOST-26 — `.gost/metadata.json` SSOT: schema, limites de tamanho, filtro anti-jargão (§3.2) | Regra de outra camada: LILYA-007 (schema); limites/anti-jargão sem regra no catálogo TOML (só no legado `rules.json`) | Mecânica | Parcial |
| GOST-27 — Domínio puro: zero I/O no core, portas, fakes em memória, mesma suíte de contrato (§12) | Regra de outra camada: KOLLONTAI-003 (zero I/O em `src/domain/`); fakes/suíte de contrato fora | Mecânica (I/O) / Julgamento (fakes) | Parcial |
| §2.1 — Tríade fechada: sem `-dev`, sem `latest`, sem prefixo `v` nas declarações; cascata ao mudar norma superior *(agrupado)* | LILYA-001 cobre só o prefixo `v` no `VERSION`; pinagem da tríade no `profile.toml` sem regra | Mecânica | Parcial |
| §2.2 — Contrato `UPGRADE.md`: frontmatter (`replaces`, `valid_since`, `breaking`), 4 seções, cadeia linear | cccp `profile.rs`: `ERR_UPGRADE_BELOW_VALID_SINCE` (só o piso, no resolvedor); existência/frontmatter/seções só em testes locais dos repos de perfil (`test_upgrade_md_spec.sh`), não em catálogo | Mecânica | Parcial |
| §2.3 — Fail-fast: hard fail com `ERR_*`, caminho violado, ponteiro normativo; sem fallback ad-hoc *(agrupado)* | cccp materializa em parte (famílias `ERR_*`); é meta-princípio de desenho das ferramentas | Julgamento | Não |
| §2.4 — Unicidade canônica: um padrão por responsabilidade, precedência Local > XDG > Sistema sem mescla, uma forma longa por flag *(agrupado)* | LILYA-006 cobre um caso (extensão do compose); o restante sem regra — e o próprio repo da GOST viola com `rules.json` × `rules.toml` | Mecânica (conflitos detectáveis) / Julgamento (desenho de CLI) | Sim |
| §2.5 — Frontmatter canônico de documento normativo (7 campos + `inherits_from`) | **NADA** em catálogo/cccp/CI canônica (há testes locais no repo `gost` sobre a própria SPEC, sem generalização) | Mecânica | Sim |
| §2.6 — Arquétipos de porte: teste mecânico Daikaju→Yoju→Honju, exigências por porte, promoção só por ticket de reenquadramento *(agrupado)* | **NADA** (porte nem é campo validado de `profile.toml`/`metadata.json`) | Julgamento (enquadramento) / Mecânica (declaração e promoção) | Parcial |
| §3.3–3.5 — Satélites `LICENSE-MEDIA/-LOGO/-APACHE`, mapeamento obrigatório no README, anti-boilerplate *(agrupado)* | KOLLONTAI-017 (matriz de licenciamento, parcial); mapeamento no README só no legado `rules.json` | Mecânica | Parcial |
| §3 — Anatomia mínima da raiz (13+ itens: `.gost/*`, LICENSE, VERSION, CHANGELOG, README, .gitignore, .editorconfig, site/, ci.yml…) | Catálogo cobre 4 itens (GOST-001/002/003/004); `metadata.json` via LILYA-007, `ci.yml` via GOSPLAN-009; CHANGELOG, `.gitignore`, `.editorconfig`, `site/index.html`, `delivery.toml` sem regra | Mecânica | Parcial |
| §3.1 — Proibição de poluição na raiz (`GOSTVER`, `.rules/`, `.prettierrc*`, `.eslintrc*`, `compose.yml`, `docker-compose.*`) | **NADA** no catálogo TOML (o legado `rules.json` tinha a lista — e exigia `GOSTVER` ao mesmo tempo) | Mecânica | Sim |
| §4.1 — Sincronia multi-arquivo: `VERSION` ≡ CHANGELOG ≡ `site/index.html` ≡ manifestos de pacote | **NADA** (GOST-003 é só sintaxe); lauda tem script local `sync-version-manifests.sh` (exemplar local, não mecanismo da norma) | Mecânica | Sim |
| §4.1 — Identidade do artefato distribuído: carimbo = versão canônica do commit, `versionCode` derivado/monotônico, proibido republicar sob a mesma versão, conferência na CI com fail | **NADA** canônico — é exatamente o objeto do gost#89/gost#91 (pendentes); lauda tem checks locais (`test-apk-metadata.sh`, job `version-bump`) | Mecânica | Sim |
| §4.2 — `CHANGELOG.md` Keep-a-Changelog (categorias Added/Changed/Deprecated/Removed/Fixed/Security) | **NADA** | Mecânica | Sim |
| §5.1 cl.1 — 9 fases em ordem, fase inferida pelo Maestro, nunca informada | cccp `ddtdd.rs` (`infer_next_phase`, guardas de fase) + GOSPLAN-002 | Mecânica | Não |
| §5.1 cl.2 — Zero código sem ticket aberto e doc prévia | GOSPLAN-001 + cccp `start` valida ticket na forja (`ERR_START_TICKET_NOT_FOUND/CLOSED/FORGE_UNREACHABLE`) | Mecânica | Não |
| §5.1 cl.3 — Fase 3 não toca `src/ lib/ bin/ tests/` | cccp `validate_phase_guards` (ddtdd.rs) | Mecânica | Não |
| §5.1 cl.4 — Formato de commit `(ref #<id> - ph<N>)` / `(closes #<id> - ph9)` | GOSPLAN-001/002 + cccp `format_phase_commit/format_close_commit` + hook `commit-msg` | Mecânica | Não |
| §5.1 cl.5 — Laudo ph9: corpo ≥80 caracteres com `[Resumo]/[Solução]/[Validação]` | cccp `validate_resolution_report` (≥80 chars, 3 cabeçalhos) — **diverge** do GOSPLAN-003 (4 seções incl. Decisões Recusadas, ≥15 linhas): o cccp **não** exige Decisões Recusadas nem 15 linhas | Mecânica | Parcial |
| §5.1 cl.6 — Fast-tracks: `docs` pula ph4–7; `chore` pula ph4 e ph7 | cccp `is_chore_commit`/`infer_next_phase_for_kind` (parcial; isenção de `docs` inferida por tipo) | Mecânica | Parcial |
| §5.1 cl.7 — Proibido commit direto na `main`; exceção `chore/ci/build` sem código (direto sem protection, ou branch curta + PR sem ticket com protection, vedada whitelist) | Hook `pre-push` do cccp + branch protection da forja (fora de catálogo/cccp/CI); nenhum dos dois distingue a exceção por tipo/conteúdo | Mecânica | Parcial |
| §5.1 cl.8 — Atomicidade: um ticket = uma entrega indivisível | **NADA** | Julgamento | Não |
| §5.1 cl.9 — Ticket macro: sem branch/commits diretos, anatomia do corpo (objetivo, fronteiras, lista viva, critério de pronto), fechamento só via tracker com laudo consolidado | **NADA** | Mecânica (commits `ref #macro`) / Julgamento (anatomia) | Sim |
| §5.1 cl.10 — Merge é ato exclusivo da forja; `cccp merge` recusado | cccp `ERR_MERGE_FORGE_ONLY` (governance.rs; cobre `merge`, `epic finish`, `inbox accept` na main) — só dentro do cccp; git manual está fora do alcance da ferramenta | Mecânica | Não |
| §5.2 — Branches: padrão `<tipo>/<id>-<slug>`, local-first (push só `--multidev`), permanentes autorizadas e seu ciclo de vida *(agrupado)* | GOSPLAN-004 (padrão, `git-history`) + cccp `canonical_branch_name`; auditoria de branches remotas/local-first sem regra | Mecânica | Parcial |
| §5.3 — Portão da Fase 4: prova de vermelho executável, repetida na CI; teste sem asserção não conta | cccp `ERR_RED_PROOF_*` (forte) + GOSPLAN-012 — **só para Rust** (`ERR_RED_PROOF_UNSUPPORTED` fora de Cargo); repetição na CI não é canônica | Mecânica | Parcial |
| §5.4 — Taxonomia: agregador obrigatório com ≥3 dependentes, secundário com `Pai: #<id>`, épico com CI/deploy próprios *(agrupado)* | **NADA** (vive na forja, fora do alcance de catálogo/cccp hoje) | Mecânica (contagem/referência) / Julgamento | Sim |
| §5.5 — Dia Zero: ordem forja → ticket #1 → `gossnab new`; `gn new` aborta sem ticket; conteúdo mínimo do #1 (descrição, porte, licença) | cccp `ERR_START_PARAMS` + validação de existência/estado do ticket no `start`; conteúdo do ticket #1 e a ordem completa sem verificação | Mecânica | Parcial |
| §6.1 — Git manual e ferramentas ad-hoc proibidos; só ferramentas normatizadas *(agrupado)* | **NADA** (indetectável pela ferramenta que é preterida); KOLLONTAI-018 (hooks) é adjacente | Julgamento | Não |
| §6.2 — Contrato de subcomandos do Maestro (`start/status/commit/mutate/hygiene/close/push/release/gost…`) *(agrupado)* | LILYA-008/009 (pós-build: `--help`, `--version`); superfície completa sem suíte de contrato canônica | Mecânica | Parcial |
| §6.3 — Vocabulário de comandos para agentes de IA (DCPD/DCP/PLAN/TDD/AUDIT/FIX/RELEASE) | **NADA** | Julgamento | Não |
| §7.1 — Taxonomia de testes (unitário/funcional/integração/E2E) *(agrupado)* | **NADA** | Julgamento | Não |
| §7.2 — Cobertura ≥90% (meta 100% no domínio), aferida **na esteira** como bloqueio; teste sem asserção não conta | **NADA** canônico — nenhum catálogo, nenhuma guarda, e a CI exemplar (lauda) roda `cargo test` **sem** limiar de cobertura | Mecânica | Sim |
| §7.3 + §5.3 — Mutação restrita ao diff; Fase 7 obrigatória p/ `fix` e domínio | cccp `ERR_PHASE7_REQUIRED`/`phase7_required` (a obrigatoriedade); a restrição ao diff do `mutate` sem conferência encontrada | Mecânica | Parcial |
| §8.1 — Zero warnings (`-D warnings`); sem tokens de depuração em código final | KOLLONTAI-004 (escopo `ci`) + CI real dos projetos (ex.: lauda `clippy -- -D warnings`); tokens de depuração (`dbg!`, `dd()`…) sem regra | Mecânica | Parcial |
| §8.2 — Formatação determinística `--check`; `.editorconfig` obrigatório | KOLLONTAI-005 (warn, `ci`) + CI real (ex.: `cargo fmt --check`); existência/conteúdo do `.editorconfig` sem regra | Mecânica | Parcial |
| §9.1 — `APP_TYPE`/`site_type` declarado (web/hybrid/binary/manifesto) | LILYA-007 (schema do metadata, onde `site_type` vive) — parcial | Mecânica | Parcial |
| §9.2 — SSOT em Markdown; README ≤ 50 linhas | KOLLONTAI-001 (warn, teto do README); duplicação em HTML sem regra própria (GOSPLAN-006 é adjacente) | Mecânica | Parcial |
| §9.3 — Banner OG 1200×630, safe zone, meta tags em sincronia com metadata | KOLLONTAI-002 (warn, dimensões); sincronia `og:title/og:description` × metadata sem regra | Mecânica | Parcial |
| §9.4 — Rodapé canônico em duas linhas | Texto operacional na Lilya §3; nenhuma regra de catálogo nomeada para o rodapé (LILYA-002 é conteúdo identitário, parcial) | Mecânica | Parcial |
| §9.5 — Headers de segurança em `site/_headers`/`wrangler.jsonc` | KOLLONTAI-006 | Mecânica | Não |
| §10.1 — Um arquivo por caminho; `.github` só checks, sem segredos, com guarda `github.server_url`; publicação só por serviços de casa | GOSPLAN-009 cobre (raso) o arquivo da forja; guarda do espelho, ausência de segredos e de passos de publicação sem regra | Mecânica | Parcial |
| §10.1 — Hermeticidade: proibido instalar/baixar em runtime; ferramenta se resolve na imagem `gost-ci` | GOSPLAN-009 (`CI-HERMETIC-PIPELINE`) — pelo nome/descrição; profundidade do script não auditada linha a linha | Mecânica | Parcial |
| §10.2 — Filas `test/build/deploy`, posteriores com `needs: [test]`; release só na esteira | **NADA** | Mecânica | Sim |
| §10.4 — Distribuição produtor–curador, retenção por canal, tolerância zero a link quebrado com issue automática *(agrupado)* | **NADA** nos mecanismos auditados (comportamento de Gossnab/Kombinat, fora de catálogo/cccp/CI) | Julgamento / infra | Não |
| §10.5 — Repos normativos publicam **só em tag `v*`**; tag ≡ `VERSION`; snapshot `site/<versão>/` curado no rito de release | CI real dos 4 repos normativos: job `deploy-site` com `if: startsWith(github.ref, 'refs/tags/v')` — sim, nos exemplares; paridade tag × `VERSION` não conferida no workflow | Mecânica | Parcial |
| §10.6 — Publicação dupla: `dev` só no registro da casa, estável só por tag no crates.io, sem beta manual, Kombinat publica o SHA testado, release recusa dependência `dev` | cccp `release.rs`: `ERR_DUAL_PUBLISH_PRERELEASE_IN_STABLE`, `ERR_RELEASE_DEV_DEPENDENCY`, `ERR_DUAL_PUBLISH_CONFLICTING_DECLARATION`, `ERR_DUAL_PUBLISH_MANIFEST_INVALID` — guardas reais no rito; executor/cascata são processo | Mecânica (rito) / Julgamento (processo) | Parcial |
| §10.6.1 — Nomes no crates.io: prefixo `gost-` na toolchain, binário **não** renomeia (`[[bin]]`) | cccp `release.rs` trata `public-name` na cópia de release (parcial); conferência do `[[bin]]` sem regra | Mecânica | Parcial |
| §10.7 — Pacotes públicos com leitura anônima; imagens de CI no GHCR, não em registro local | **NADA** (configuração de registro/infra; nenhum dos mecanismos auditados confere) | Mecânica | Sim |
| §10.8 — Artefatos compilados: CI externa compila no commit verde, release no GitHub, Kombinat redistribui *(agrupado)* | **NADA** canônico (jobs locais por repo, ex.: lauda) | Mecânica / infra | Parcial |
| §11.1 — Paridade de chaves nas 10 línguas canônicas | KOLLONTAI-013 (paridade entre as línguas **listadas** — não necessariamente as 10 canônicas) | Mecânica | Parcial |
| §11.2 — RTL: `dir="rtl"` e propriedades lógicas CSS | KOLLONTAI-014 (warn) | Mecânica | Não |
| §13.1 — XDG completo, `NO_COLOR`, proibido `~/.app` solto | **NADA** no catálogo TOML (só no legado `rules.json`, não executado) | Mecânica | Sim |
| §13.2 — OCI/Compose: `compose.yaml`, multi-stage, não-root, healthcheck, sem `:latest`, sem Watchtower | KOLLONTAI-007/008/009 (não-root e healthcheck); `:latest`, Watchtower e multi-stage sem regra | Mecânica | Parcial |
| §14.1 — `.gost/profile.toml`: `url/version/languages/locales`, herança só por URL versionada | GOST-001 só confere existência/não-vazio do arquivo | Mecânica | Parcial |
| §16 — Taxonomia de escopos (`commit-msg/project/pre-push/git-history/post-build`) | Motor: lunokhod `engine.rs` implementa filtro por escopo; cccp delega via `lua_rules.rs` | Mecânica | Não |
| §17 — Severidades em camadas: `error` estrutural, `warn` forma, vedado rebaixar regra herdada | Catálogos declaram severidade; **ninguém confere** a classificação nem o rebaixamento — e os `.gost/rules.toml` compilados de Kollontai/Lilya já divergem da raiz reclassificada | Mecânica | Parcial |

## 2. GOSPLAN (estratégica; linha de base 1.1.0) — catálogo: GOSPLAN-001..012 em `rules.toml` da raiz (sem `.gost/rules.toml`)

| Cláusula | Mecanismo atual | Verificabilidade | Lacuna? |
|---|---|---|---|
| GOSPLAN-001 — Referência obrigatória a ticket ativo (`commit-msg`) | Catálogo GOSPLAN-001 — só roda onde o caminho commit-msg roda (hook/Maestro); commit por git puro não é interceptado | Mecânica | Parcial |
| GOSPLAN-002 — Disciplina de fases `- ph<n>` (`commit-msg`) | Catálogo GOSPLAN-002 + cccp (inferência/guards) | Mecânica | Não |
| GOSPLAN-003 — Laudo ph9: 4 seções, ≥15 linhas (`commit-msg`) | Catálogo GOSPLAN-003 — mas o cccp valida outra coisa (≥80 chars, 3 seções, sem Decisões Recusadas): as duas fontes do mesmo portão divergem | Mecânica | Parcial |
| GOSPLAN-004 — Branch dedicada `type/<id>-desc` (`git-history`) | Catálogo GOSPLAN-004 + cccp `canonical_branch_name` | Mecânica | Não |
| GOSPLAN-005 — Sem specs efêmeras em `docs/specs/` (`project`) | Catálogo GOSPLAN-005 | Mecânica | Não |
| GOSPLAN-006 — Topologia `docs/user` × `docs/dev`, SSOT, sem duplicar em `site/` (`project`) | Catálogo GOSPLAN-006 (profundidade do script não auditada) | Mecânica | Parcial |
| GOSPLAN-007 — Vitrine `site/` obrigatória (`project`) | Catálogo GOSPLAN-007 | Mecânica | Não |
| GOSPLAN-008 — Banner institucional presente (`project`, warn) | Catálogo GOSPLAN-008 | Mecânica | Não |
| GOSPLAN-009 — Esteira única hermética `.forgejo/workflows/ci.yml` (`project`) | Catálogo GOSPLAN-009 (presença/forma do arquivo; hermeticidade profunda ver GOST §10.1) | Mecânica | Parcial |
| GOSPLAN-010 — Topologia multilíngue `/<lang>/` (`project`, warn) | Catálogo GOSPLAN-010 | Mecânica | Não |
| GOSPLAN-011 — Forja única, espelhos sem push, quarentena `inbox/` (`project`) | Catálogo GOSPLAN-011 + cccp `governance.rs` (parcial, no `inbox accept`) | Mecânica | Parcial |
| GOSPLAN-012 — Portão da prova de vermelho (`git-history`) | Catálogo GOSPLAN-012 + cccp `ERR_RED_PROOF_*` (execução só Rust) | Mecânica | Parcial |
| §2 — Regra de Ouro, totalidade prévia: plano inteiro vira tickets **antes** da 1ª linha; proibido ticket ad-hoc no percurso | **NADA** (GOSPLAN-001 confere o commit, não o plano) | Mecânica (timestamps forja × 1º commit) | Sim |
| §3.1 — Ciclo completo: 9 fases para `feat/fix/perf/refactor` *(agrupado)* | GOSPLAN-001/002/003/004/012 + cccp ddtdd | Mecânica | Não |
| §3.2 — Ciclo curto `docs/style`: fases 1, 2, 3, 8, 9 | cccp (inferência por tipo, parcial); catálogo não distingue o ciclo curto | Mecânica | Parcial |
| §3.3 — Ciclo chore: sem fases intermediárias, fecha `(closes #<id>)` ou `(closes #<id> - chore)`; exceção sem ticket delimitada | cccp `is_chore_commit` (parcial) | Mecânica | Parcial |
| §3.4 — Vinculação ciclo × escopos de regras *(agrupado)* | Motor lunokhod (filtro de escopo) | Mecânica | Não |
| §3.5 — Rito estratégico dos tipos de ticket (lista viva do agregador etc.) *(agrupado)* | **NADA** | Julgamento / Mecânica (lista viva) | Parcial |
| §3.6 — Porte na estratégia (remete à GOST §2.6, sem divergir) *(agrupado)* | **NADA** (idem GOST §2.6) | Julgamento / Mecânica | Parcial |
| §3.7 — Épicos: decomposição total antes do código, canal alpha, consolidação *(agrupado)* | cccp `cmd_epic_*` (branch); decomposição/canal sem mecanismo | Mecânica / Julgamento | Parcial |
| §4 — Dia Zero estratégico: forja → ticket #1 → `gossnab new` que aborta sem ticket | cccp `ERR_START_*` (parcial; o `gossnab new` em si não foi auditado neste mapa) | Mecânica | Parcial |
| §5 — Conteinerização universal de serviços; daemon nativo no host proibido; só o Gossnab com porta pública; rede interna unidirecional | **NADA** nos mecanismos auditados (infra/topologia, fora de catálogo/cccp/CI de repo) | Mecânica (scan de topologia) / Julgamento | Sim |
| §6 — Provedor: OpenAPI 3.1 type-first em `docs/openapi.yaml`, gerado/validado nos testes de integração | KOLLONTAI-010 (existência de `docs/openapi.yaml` ou `docs/external/`, "OpenAPI 3.x") — não confere 3.1, type-first nem o invariante nos testes | Mecânica | Parcial |
| §6 — Consumidor: snapshot em `docs/external/<provedor>.yaml` + deserialização estrita (`deny_unknown_fields`) | **NADA** | Mecânica | Sim |
| §7 — Documentação: topologia, referência unidirecional dev→user, SSOT *(agrupado)* | GOSPLAN-006 (parcial; direção da referência é o ponto fraco) | Mecânica / Julgamento | Parcial |
| §8 — Vitrine e banner obrigatórios *(agrupado)* | GOSPLAN-007/008 | Mecânica | Não |
| §9 — Pipeline único hermético; topologia multilíngue; quarentena de remotos *(agrupado)* | GOSPLAN-009/010/011 | Mecânica | Parcial |

## 3. Kollontai (tática; linha de base 2.4.0) — catálogo: KOLLONTAI-001..018

| Cláusula | Mecanismo atual | Verificabilidade | Lacuna? |
|---|---|---|---|
| KOLLONTAI-001 — README ≤ 50 linhas (`project`, warn) | Catálogo KOLLONTAI-001 | Mecânica | Não |
| KOLLONTAI-002 — Banner 1200×630 com safe zone (`project`, warn) | Catálogo KOLLONTAI-002 | Mecânica | Não |
| KOLLONTAI-003 — Pureza de domínio, zero I/O (`project`) | Catálogo KOLLONTAI-003 (= GOST-27) | Mecânica | Não |
| KOLLONTAI-004 — Zero warnings (`ci`) | Catálogo KOLLONTAI-004 + CI real dos projetos — a regra de escopo `ci` não roda sozinha: quem executa é o job de cada repo | Mecânica | Parcial |
| KOLLONTAI-005 — `fmt --check` determinístico (`ci`, warn) | Catálogo KOLLONTAI-005 + CI real dos projetos (idem 004) | Mecânica | Parcial |
| KOLLONTAI-006 — Headers de segurança do site (`project`) | Catálogo KOLLONTAI-006 | Mecânica | Não |
| KOLLONTAI-007 — Compose com `user: "1000:1000"` (`project`) | Catálogo KOLLONTAI-007 | Mecânica | Não |
| KOLLONTAI-008 — Compose com `healthcheck:` (`project`) | Catálogo KOLLONTAI-008 | Mecânica | Não |
| KOLLONTAI-009 — Dockerfile com `USER 1000:1000` (`project`) | Catálogo KOLLONTAI-009 | Mecânica | Não |
| KOLLONTAI-010 — Contrato OpenAPI presente (`project`) | Catálogo KOLLONTAI-010 (existência; ver GOSPLAN §6 para o que falta) | Mecânica | Parcial |
| KOLLONTAI-011 — Termos proibidos (`docs`, warn) | Catálogo KOLLONTAI-011 | Mecânica | Não |
| KOLLONTAI-012 — Smoke test pós-build sem SIGSEGV/panic (`post-build`) | Catálogo KOLLONTAI-012 — só onde há etapa post-build executando o lunokhod sobre o artefato | Mecânica | Parcial |
| KOLLONTAI-013 — Paridade de chaves i18n (`project`) | Catálogo KOLLONTAI-013 | Mecânica | Não |
| KOLLONTAI-014 — RTL/propriedades lógicas (`project`, warn) | Catálogo KOLLONTAI-014 | Mecânica | Não |
| KOLLONTAI-015 — Fallback `en` no roteador do site (`project`, warn) | Catálogo KOLLONTAI-015 | Mecânica | Não |
| KOLLONTAI-016 — Sem dependências por caminho (`project`) | Catálogo KOLLONTAI-016 | Mecânica | Não |
| KOLLONTAI-017 — Matriz de licenciamento (`project`) | Catálogo KOLLONTAI-017 | Mecânica | Parcial |
| KOLLONTAI-018 — Hooks do git gerenciados pelo Maestro (`project`) | Catálogo KOLLONTAI-018 — mas hooks instalados não impedem o bypass (ver GOSPLAN-001 e o `DISABLED_RULES`) | Mecânica | Parcial |
| §1.1 — Contrato de comandos do Maestro Local (`start/status/commit/…`) *(agrupado)* | cccp é a implementação; conformidade do contrato só via LILYA-008/009 e testes do repo do perfil | Mecânica | Parcial |
| §1.2 — Contrato da ferramenta de forja/abastecimento (`new`, `ticket *`, `divan`, `catalog`) *(agrupado)* | **NADA** em catálogo (implementação no gossnab, sem suíte de contrato canônica auditada) | Mecânica | Parcial |
| §1.3 — Contrato do validador (`check/test/eval`, exit 0/1) *(agrupado)* | lunokhod implementa `check` com escopos; suíte de contrato do contrato, não | Mecânica | Parcial |
| §1.4 — Contrato de CD (`ingest/dispatch/purge`, SHA-256) *(agrupado)* | **NADA** nos mecanismos auditados (Kombinat) | Julgamento / infra | Não |
| §1.5 — Contrato do controlador de fronteira *(agrupado)* | cccp `cmd_inbox_*` (parcial) | Mecânica | Parcial |
| §2 — Forja primária é autoridade; espelho é passivo *(agrupado)* | GOSPLAN-011 + LILYA-003 + cccp pushurl (parcial) | Mecânica | Parcial |
| §3 — Toolchain pinada (matriz homologada) e Dioxus 0.8 como framework canônico *(agrupado)* | **NADA** em catálogo (versões vivem nos manifestos de cada repo, sem conferência de pinagem) | Mecânica | Sim |
| §4 — Auto-atualização XDG, `config.env`, canais e persistência dev/nightly, manifesto de distribuição *(agrupado)* | Testes locais do repo do perfil (`test_updater_contract.sh`, `test_distribution_channels_spec.sh`) — não são catálogo nem CI canônica dos produtos | Mecânica | Parcial |
| §5.1 — Arquivo de checks `.github/workflows/ci.yml` canônico | **NADA** (idem GOST §10.1) | Mecânica | Sim |
| §5.2 — Publicação em casa, por serviços, não por workflow *(agrupado)* | **NADA** nos mecanismos auditados (Gossnab/Kombinat) | Julgamento / infra | Não |
| §5.3 — Notificação `repository_dispatch` com schema de payload *(agrupado)* | **NADA** | Mecânica | Sim |
| §5.4 — Idempotência de publicação e pre-delete de aliases mutáveis *(agrupado)* | **NADA** nos mecanismos auditados | Mecânica / infra | Parcial |
| §5.5 — Workflow canônico de artefatos compilados *(agrupado)* | **NADA** canônico (jobs locais por repo) | Mecânica | Parcial |
| §6.1 — Roteador estático do site `doc` *(agrupado)* | KOLLONTAI-015 (fallback, parcial) | Mecânica | Parcial |
| §6.2 — Geração determinística do banner *(agrupado)* | KOLLONTAI-002 (dimensões; determinismo da geração, não) | Mecânica | Parcial |
| §6.3 — Template do rodapé em duas linhas *(agrupado)* | **NADA** em catálogo Kollontai (texto vive na Lilya §3) | Mecânica | Parcial |
| §7 — `.gost/profile.toml` declarativo e catálogo dinâmico *(agrupado)* | GOST-001 (existência) | Mecânica | Parcial |
| §8 — Conteinerização tática (Dockerfile/compose) *(agrupado)* | KOLLONTAI-007/008/009 | Mecânica | Não |
| §9 — Smoke tests pós-compilação *(agrupado)* | KOLLONTAI-012 (parcial, ver acima) | Mecânica | Parcial |
| §11 — Especificações de linguagem em `languages/` *(agrupado)* | Testes locais do repo do perfil (`test_languages_spec.sh`); adoção por repo sem regra | Julgamento / Mecânica | Parcial |

## 4. Lilya (operacional; linha de base 2.4.0) — catálogo: LILYA-001..009

| Cláusula | Mecanismo atual | Verificabilidade | Lacuna? |
|---|---|---|---|
| LILYA-001 — `VERSION` sem prefixo `v` (`project`) | Catálogo LILYA-001 | Mecânica | Não |
| LILYA-002 — Afirmação de identidade transfeminista (`project`, warn) | Catálogo LILYA-002 | Mecânica | Não |
| LILYA-003 — Forja canônica `gambi.2lp.in` declarada no `.cccprc` (`project`) | Catálogo LILYA-003 | Mecânica | Não |
| LILYA-004 — `.cccprc` presente na raiz (`project`) | Catálogo LILYA-004 | Mecânica | Não |
| LILYA-005 — Proibidos manifestos estáticos `catalog.json`/`kombinat.toml` (`project`) | Catálogo LILYA-005 | Mecânica | Não |
| LILYA-006 — Só `compose.yaml` (`.yml`/`docker-compose.yml` proibidos) (`project`, warn) | Catálogo LILYA-006 | Mecânica | Não |
| LILYA-007 — Schema do `.gost/metadata.json` (`project`) | Catálogo LILYA-007 (= GOST-26, parcial: schema sim, limites/anti-jargão não confirmados) | Mecânica | Parcial |
| LILYA-008 — `--help` informativo pós-build (`post-build`) | Catálogo LILYA-008 — só onde o post-build roda | Mecânica | Parcial |
| LILYA-009 — `--version` ≡ `VERSION` pós-build (`post-build`) | Catálogo LILYA-009 — idem | Mecânica | Parcial |
| §1 — Tabela de binários concretos da fábrica (amarração operacional) *(agrupado)* | **NADA** (conformidade operacional; LILYA-008/009 cobrem CLI genericamente) | Julgamento / Mecânica | Parcial |
| §2 — Parâmetros canônicos do `.cccprc` além da forja *(agrupado)* | LILYA-003/004 (forja e presença; demais parâmetros, não) | Mecânica | Parcial |
| §2 — Push mirrors duplos e topologia de repos *(agrupado)* | GOSPLAN-011 + cccp pushurl (parcial) | Mecânica | Parcial |
| §2 — Allowlist estrita de rede na esteira (`ci.yml`) | **NADA** | Mecânica | Sim |
| §3 — Rodapé: estrutura HTML, regras de renderização, matriz de tradução em 10 línguas *(agrupado)* | **NADA** em catálogo (LILYA-002 é adjacente) | Mecânica | Sim |
| §4 — Publicação na borda: `wrangler.jsonc`, bundle Dioxus (`Dioxus.toml`) *(agrupado)* | **NADA** | Mecânica | Parcial |
| §5 — Distribuição pela Banca/R2 e catálogo *(agrupado)* | **NADA** nos mecanismos auditados | Julgamento / infra | Não |
| §6 — Segregação Gambi (CI) × Kombinat (CD), webhooks e loop de reconciliação do Gossnab, registries `git.2lp.in` *(agrupado)* | Testes locais do repo do perfil (`test_kombinat_orchestration_spec.sh`, `test_registries_spec.sh`) — especificam o perfil, não auditam os serviços | Julgamento / infra | Parcial |
| §7 — CD em obizero/obione/obitwo: orquestração, healthcheck, conteinerização universal, topologia de rede *(agrupado)* | KOLLONTAI-008 (healthcheck em compose, parcial); topologia/deploy sem mecanismo | Mecânica / infra | Parcial |
| §8 — `.gost/profile.toml` e fluxo do Dia Zero com compilação em cascata *(agrupado)* | GOST-001 (existência) + cccp `assemble` | Mecânica | Parcial |
| §9 — Conformidade CLI pós-build *(agrupado)* | LILYA-008/009 | Mecânica | Parcial |

---

## Famílias de lacunas candidatas a tickets de conversão (ordem de risco)

> Risco = o que uma agente rebelde (ou apenas apressada) furaria primeiro, com menor chance de detecção.

1. **Dispensa sem auditoria (`DISABLED_RULES`) × waiver canônico sem mecanismo (GOST §14.2 / GOST-006).** `cccp config disable` desliga qualquer regra sem ticket, motivo ou autoria, e o lunokhod obedece (`Skip`); a diretiva auditada `gost-ignore:` nem é lida pelo motor. É a chave-mestra silenciosa de todo o resto do mapa: converter qualquer regra sem fechar isto é decorativo. Família: implementar waiver auditado no motor (ticket+motivo, recusa de autoria de agente) e remover/exigir o mesmo rito no `DISABLED_RULES`.
2. **Portões do ciclo que só existem dentro do caminho feliz (GOSPLAN-001/002/003, GOST §5.1/§6.1).** Regras `commit-msg` e guardas do cccp só disparam via hook/Maestro; git puro não é interceptado, e a CI canônica não audita `git-history` de fases/laudos por PR. Somam-se a divergência do laudo (GOST: ≥80 chars/3 seções × GOSPLAN-003: ≥15 linhas/4 seções × cccp: o primeiro) e a taxonomia de tickets (§5.4: agregador ≥3, `Pai: #`, lista viva) sem mecanismo nenhum.
3. **Cobertura e qualidade sem portão (GOST §7.2, §7.3, §8).** Cobertura ≥90% aferida na esteira não tem regra, guarda nem job canônico; prova de vermelho executável só existe para Rust; tokens de depuração sem regra. É o furo por onde entra código "verde" sem prova.
4. **Versão e artefato (GOST §4.1, §4.2, §10.5).** Sincronia multi-arquivo, identidade do artefato/`versionCode`, paridade tag × `VERSION` e formato do CHANGELOG — tudo sem regra (o caso do bump é o gost#89/gost#91, ainda pendente). A própria SPEC registra republicação sob a mesma versão em três produtos.
5. **Esteira como texto, não como AST (GOST §10.1/§10.2, GOSPLAN-009, Kollontai §5).** Guarda `github.server_url`, ausência de segredos/publicação no espelho, hermeticidade profunda, `needs: [test]`, allowlist de rede da Lilya §2 e o portão `cccp check` que passa verde sem binário — tudo conferível por AST de YAML, quase nada conferido.
6. **Anatomia e metadados rasos (GOST-001/002/004, §3, §3.1, §14.1, §2.5).** Os catálogos conferem existência, não conteúdo: `profile.toml` (tríade, `languages/locales`), frontmatter normativo, poluição na raiz, `.editorconfig`, CHANGELOG. Conversão barata e mecânica — bom segundo lote, depois das famílias 1–5.
7. **Fronteira e operação (GOST §15, GOSPLAN §5, Lilya §6/§7).** `no_push` só é aplicado como efeito colateral do `inbox accept`; conteinerização universal de serviços, rede unidirecional e topologia de deploy não têm auditoria nenhuma. Exige mecanismo novo (auditoria de topologia/infra), não só regra de repo.
8. **Contratos e pinagens (GOSPLAN §6, Kollontai §3, GOST §13.1).** Snapshot de consumidor + `deny_unknown_fields`, OpenAPI 3.1 type-first de verdade, toolchain pinada (Dioxus 0.8), XDG/`NO_COLOR` — mecânicos, de risco médio, hoje inteiramente no honor system.
9. **Higiene dos próprios catálogos (transversal).** `.gost/rules.toml` compilados defasados em severidade (Kollontai/Lilya), GOSPLAN sem `.gost/rules.toml`, `rules.json` legado concorrente e autocontraditório no repo da GOST, numeração GOST-005 × GOST-24 para a mesma regra. Sem sanear isto, cada conversão nova nasce sobre base ambígua.

---

## Registro de publicação

Publicado em 2026-12-27 pelo ciclo do gost#92 (membro 1 do agregador gost#90), como documento permanente deste repositório. Atualizações de estado posteriores a esta publicação vivem na seção *Atualização de publicação* deste documento e no agregador gost#90 — as tabelas da linha de base não são reescritas.
