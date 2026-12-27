# GOST-011 — NORMATIVE-FRONTMATTER

## Severidade
`ERROR` (Bloqueante)

## Escopo
`project`

## Descrição do Requisito
Todo documento normativo em Markdown deve abrir com frontmatter YAML declarando `standard`, `tier`, `version`, `locale`, `authority`, `published_at` e o bloco `inherits_from` com `base_url` canônica (§2.5).

## Caso Prático de Erro
O motor de governança emite `[FAIL] GOST-011` com `ERR_FRONTMATTER_MISSING` quando o documento não abre com frontmatter, ou `ERR_FRONTMATTER_FIELD_MISSING` quando um campo obrigatório está ausente.

## Como Resolver
1. Adicione o frontmatter YAML no topo do documento apontado.
2. Complete os campos obrigatórios do §2.5, em inglês.
3. Re-execute o comando de verificação para certificar-se da conformidade.

## Desativação Declarativa
Somente pelo rito de waiver auditado do §14.2 (`gost-ignore` com ticket e motivo, ou `custom_rules.json`).
