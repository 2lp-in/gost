# GOST-009 — PHASE-HISTORY-AUDIT

## Severidade
`ERROR` (Bloqueante)

## Escopo
`git-history`

## Descrição do Requisito
Auditoria retroativa do histórico de commits, rodada pela CI sobre o pull request, que fecha o caminho de fora do Maestro: commits feitos com git puro, sem hook e sem o ciclo DD-TDD, passam a ser auditados mecanicamente. A regra examina os 50 commits mais recentes a partir do `HEAD` (a janela cobre os commits do PR e o histórico recente da `main`; o motor não expõe merge-base, e a janela é o escopo declarado da auditoria — histórico anterior à definição única do laudo não é reaberto por esta regra).

Para cada commit não-merge da janela, a regra exige:

1. **Referência a ticket** no cabeçalho, nas formas `(ref #<id> ...)` ou `(closes #<id> ...)`, admitida também a forma qualificada `(ref <dono>/<repo>#<id> ...)` que o próprio Maestro produz em remontagens de cascata.
2. **Disciplina de fase**: quando o cabeçalho traz marcador `- ph`, ele deve ser bem-formado — `(ref #<id> - ph<N>)` com `N` de 3 a 8, `(closes #<id> - ph9)`, ou o fecho de chore `(closes #<id> - chore)`.
3. **Laudo ph9 conforme a definição única** (a da GOSPLAN, regra GOSPLAN-003, que prevalece sobre a forma antiga do §5.1): todo commit `(closes #<id> - ph9)` deve trazer corpo com **no mínimo 15 linhas** e as **quatro seções** — `[Resumo]:`, `[Solução]:`, `[Decisões Recusadas]:` e `[Validação]:` (admitidos os equivalentes em inglês `[Summary]:`, `[Solution]:`, `[Rejected Decisions]:` e `[Validation]:`, como na GOSPLAN-003).

## Isenções declaradas
- **Commits de merge** (dois ou mais pais): o merge é ato exclusivo da forja (§5.1, cláusula 10); a auditoria recai sobre os commits da branch, não sobre o commit de integração.
- **Commits de release/bump da esteira** (`chore(release):`, `chore(version):`): produzidos pelo job canônico de bump (§4.1), sem ticket por desenho.

## Caso Prático de Erro
O motor de governança emite `[FAIL] GOST-009` com um dos códigos:
- `ERR_COMMIT_WITHOUT_TICKET_REF` — commit sem referência a ticket no cabeçalho;
- `ERR_PHASE_MARKER_INVALID` — marcador `- ph` fora das formas canônicas;
- `ERR_PHASE9_REPORT_TOO_SHORT` — laudo ph9 com menos de 15 linhas de corpo;
- `ERR_PHASE9_REPORT_SECTIONS_MISSING` — laudo ph9 sem uma das quatro seções da definição única.

## Como Resolver
1. Refaça o commit pelo Maestro (`cccp commit`/`cccp close`), que produz cabeçalho e laudo na forma canônica.
2. Em commit intermediário, use `(ref #<id> - ph<N>)`; no fechamento, `(closes #<id> - ph9)` com o laudo completo de quatro seções e pelo menos 15 linhas no corpo.
3. Re-execute a verificação (`cccp check --strict` ou a CI do PR) para certificar o histórico.

## Desativação Declarativa
Regras fundamentais de integridade não admitem desativação declarativa arbitrária; waiver segue o rito do §14.2 (ticket e motivo).

## Numeração

Esta regra foi especificada inicialmente como GOST-007 (ph3 do gost#94)
e renumerada para **GOST-009** na ph6, pela régua da Lumen de
2026-12-27: quem já ocupa um número o mantém, e a regra nova é quem
renumera. Na conferência, GOST-006 já era a regra
`WAIVER-TICKET-REFERENCE-REQUIRED` no catálogo compilado do avaliador
(lunokhod), GOST-006/GOST-007 eram `NO-DEBUG-TOKENS` e
`COVERAGE-GATE-IN-CI` na branch aberta do gost#95, e GOST-008 foi
adotada pela regra do bump canônico do gost#91 ao pousar primeiro —
restando GOST-009 como o próximo número livre do catálogo.
