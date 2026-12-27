# GOST-007 — COVERAGE-GATE-IN-CI

## Severidade
`ERROR` (Bloqueante)

## Escopo
`project`

## Descrição do Requisito
Todo repositório com manifesto de código (`Cargo.toml`, `package.json`, `composer.json` ou `pyproject.toml`) deve declarar na esteira hermética (`.forgejo/workflows/ci.yml`) um job `coverage` com limiar legível por máquina de no mínimo `90%` (§7.2). A aferição numérica é ato da esteira remota, nunca do fluxo local. Repositórios sem manifesto de código estão fora do âmbito desta regra.

## Caso Prático de Erro
O motor de governança emite `[FAIL] GOST-007` com `ERR_COVERAGE_GATE_MISSING` quando o repositório tem `Cargo.toml` mas a esteira não declara job de cobertura, ou `ERR_COVERAGE_THRESHOLD_BELOW_90` quando o limiar declarado é inferior a 90.

## Como Resolver
1. Adicione o job `coverage` à esteira, com `needs: [test]` e a ferramenta de cobertura pré-instalada na imagem do runner (sem instalação em runtime, §10.1).
2. Declare o limiar de forma legível por máquina (`COVERAGE_MIN: "90"` ou `--fail-under=90` / `--min-coverage 90`) e falhe com `ERR_COVERAGE_BELOW_THRESHOLD` abaixo dele.
3. Re-execute o comando de verificação para certificar-se da conformidade.

## Desativação Declarativa
Somente pelo rito de waiver auditado do §14.2 (`gost-ignore` com ticket e motivo, ou `custom_rules.json`).
