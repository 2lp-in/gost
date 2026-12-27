# GOST-014 — NO-DEBUG-TOKENS

## Severidade
`ERROR` (Bloqueante)

## Escopo
`project`

## Descrição do Requisito
Nenhum token de depuração (`dbg!`, `debugger;`, `var_dump`, `dd()`, `print_r`, `console.log`) pode permanecer em arquivo de código final (§8.1). A varredura cobre arquivos de código (`.rs`, `.js`, `.ts`, `.php`, `.sh`, `.py`) fora de diretórios e arquivos de teste, fixtures e do próprio catálogo de regras.

## Caso Prático de Erro
O motor de governança emite `[FAIL] GOST-014` com `ERR_DEBUG_TOKEN_FOUND` quando um arquivo de código contém, por exemplo, `dbg!(valor)` em Rust ou `var_dump($x);` em PHP esquecido após a depuração.

## Como Resolver
1. Remova o token de depuração do arquivo apontado na mensagem de erro.
2. Substitua a depuração improvisada por log estruturado do projeto, quando a observação for necessária em produção.
3. Re-execute o comando de verificação para certificar-se da conformidade.

## Desativação Declarativa
Somente pelo rito de waiver auditado do §14.2 (`gost-ignore` com ticket e motivo, ou `custom_rules.json`).
