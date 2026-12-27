# GOST-008 — CANONICAL-VERSION-BUMP-JOB

## Severidade
`ERROR` (Bloqueante)

## Escopo
`project`

## Descrição do Requisito
Regra executável da cláusula canônica do bump (GOST §4.1, ticket gost#89;
ticket desta regra: gost#91). Nos repositórios que distribuem artefato —
identificados mecanicamente pela presença de um manifesto de pacote
(`Cargo.toml`, `package.json`, `composer.json`, `DESCRIPTION`,
`pyproject.toml` ou `build.gradle`/`build.gradle.kts`) — a esteira deve
conter o job canônico `version-bump` e o portão de publicação:

1. Existe um job `version-bump` em algum workflow
   (`.forgejo/workflows/` ou `.github/workflows/`).
2. O workflow do job entrega o bump por branch curta
   `chore/version-bump-*` seguida de PR (a rota do PR curto, §5.1).
3. A guarda anti-laço do job é sobre o HEAD `chore(version):` — o texto
   `chore(version):` consta do workflow.
4. `[skip ci]` **não** é o mecanismo anti-laço: a presença da sequência
   `[skip ci]` no workflow do bump é violação (Decisão Recusada do
   gost#89: o anti-laço mora na guarda do job, não na mensagem).
5. O workflow referencia o código `ERR_BUMP_PUSH` (§2.3): qualquer
   recusa ou falha ao entregar o bump falha a esteira com esse código.
6. O job de publicação confere artefato × `VERSION` como **portão**:
   no workflow que publica, a leitura de `VERSION` e uma falha dura
   (`exit 1`) aparecem **antes** do primeiro passo de upload/publicação;
   conferência como aviso, ou depois do upload, é violação.

Repositório sem manifesto de pacote não distribui artefato versionado
por esta cláusula (sites normativos publicam pelo rito de tag, §10.5) e
a regra não se aplica: retorna conformidade sem erro.

## Caso Prático de Erro
O motor de governança emite `[FAIL] GOST-008` com um dos códigos:

- `ERR_BUMP_JOB_MISSING` — nenhum workflow define o job `version-bump`.
- `ERR_BUMP_BRANCH_PATTERN` — o workflow do bump não referencia a
  branch curta `chore/version-bump-`.
- `ERR_BUMP_LOOP_GUARD` — o workflow não contém a guarda `chore(version):`.
- `ERR_BUMP_SKIP_CI` — o workflow contém `[skip ci]`.
- `ERR_BUMP_PUSH_MISSING` — o workflow não referencia `ERR_BUMP_PUSH`.
- `ERR_PUBLISH_GATE_MISSING` — o workflow de publicação não confere
  `VERSION` com falha dura antes do primeiro upload/publicação.

## Como Resolver
1. Adicione à esteira o job `version-bump` canônico (referência provada:
   lauda#233/#236/#237, com as correções da cláusula do gost#89).
2. Entregue o bump por branch `chore/version-bump-<NNN>` + PR; nada de
   push direto na `main` protegida nem de whitelist/bypass.
3. Troque qualquer anti-laço por `[skip ci]` pela guarda sobre o HEAD
   `chore(version):`.
4. Faça toda falha de entrega do bump sair com `ERR_BUMP_PUSH`,
   nomeando repo, versão esperada e etapa que recusou.
5. No job de publicação, confira o carimbo do artefato contra o
   `VERSION` do commit e falhe (`exit 1`) **antes** de qualquer upload.
6. Re-execute o comando de verificação para validar a conformidade.

## Desativação Declarativa
Somente pelo mecanismo de waivers auditados (§14.2), com ticket e
motivo; agente de IA é proibido de criar ou editar waiver.

## Numeração

Esta regra foi especificada inicialmente como GOST-006 (ph3 do gost#91)
e renumerada para **GOST-008** na ph6, pela régua da Lumen de
2026-12-27: quem já ocupa um número o mantém, e a regra nova é quem
renumera. Na conferência, GOST-006 já era a regra
`WAIVER-TICKET-REFERENCE-REQUIRED` no catálogo compilado do avaliador
(lunokhod) e `NO-DEBUG-TOKENS` na branch aberta do gost#95, e
GOST-007 era `COVERAGE-GATE-IN-CI` na mesma branch — restando
GOST-008 como o próximo número livre do catálogo.
