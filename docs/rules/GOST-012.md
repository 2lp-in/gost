# GOST-012 — CLEAN-ROOT

## Severidade
`ERROR` (Bloqueante)

## Escopo
`project`

## Descrição do Requisito
A raiz do repositório não pode conter arquivos legados ou avulsos proibidos pelo §3.1: `GOSTVER`, `.rules/`, `.prettierrc`, `.prettierrc.json`, `.eslintrc`, `.eslintrc.js`, `compose.yml`, `docker-compose.yml`, `docker-compose.yaml`.

## Caso Prático de Erro
O motor de governança emite `[FAIL] GOST-012` com `ERR_ROOT_POLLUTION_FOUND` quando qualquer arquivo da lista proibida aparece na raiz.

## Como Resolver
1. Remova o arquivo apontado da raiz (ou migre a configuração para o subdiretório canônico, ex.: `compose.yaml`).
2. Re-execute o comando de verificação para certificar-se da conformidade.

## Desativação Declarativa
Somente pelo rito de waiver auditado do §14.2 (`gost-ignore` com ticket e motivo, ou `custom_rules.json`).
