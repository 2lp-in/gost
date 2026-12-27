# GOST-013 — EDITORCONFIG-CONTENT

## Severidade
`ERROR` (Bloqueante)

## Escopo
`project`

## Descrição do Requisito
O `.editorconfig` da raiz deve declarar, na seção `[*]`, `charset = utf-8`, `end_of_line = lf`, `insert_final_newline = true` e `trim_trailing_whitespace = true` (§8.2). Existência sem o conteúdo canônico não basta.

## Caso Prático de Erro
O motor de governança emite `[FAIL] GOST-013` com `ERR_EDITORCONFIG_MISSING` quando o arquivo não existe, ou `ERR_EDITORCONFIG_KEY_MISSING` quando uma chave canônica está ausente ou divergente na seção `[*]`.

## Como Resolver
1. Crie ou complete o `.editorconfig` com as chaves canônicas do §8.2.
2. Re-execute o comando de verificação para certificar-se da conformidade.

## Desativação Declarativa
Somente pelo rito de waiver auditado do §14.2 (`gost-ignore` com ticket e motivo, ou `custom_rules.json`).
