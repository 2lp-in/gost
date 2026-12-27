# GOST-010 — PROFILE-TOML-CONTENT

## Severidade
`ERROR` (Bloqueante)

## Escopo
`project`

## Descrição do Requisito
O `.gost/profile.toml` deve declarar `url`, `version`, `languages` e `locales` (§14.1), com `version` em SemVer sem prefixo `v` e sem sufixo `-dev`, e `url` apontando para o portal versionado do perfil. A GOST-001 confere só existência e não-vacuidade; esta regra confere o conteúdo.

## Caso Prático de Erro
O motor de governança emite `[FAIL] GOST-010` com `ERR_PROFILE_FIELD_MISSING` quando um dos quatro campos está ausente, `ERR_PROFILE_VERSION_INVALID` quando a versão foge do formato, ou `ERR_PROFILE_URL_INVALID` quando a URL não é a do portal versionado.

## Como Resolver
1. Complete o campo ausente no `.gost/profile.toml` apontado na mensagem.
2. Corrija a versão para SemVer puro (sem `v`, sem `-dev`) e a URL para a do portal do perfil.
3. Re-execute o comando de verificação para certificar-se da conformidade.

## Desativação Declarativa
Somente pelo rito de waiver auditado do §14.2 (`gost-ignore` com ticket e motivo, ou `custom_rules.json`).
