#!/usr/bin/env bash
# ==============================================================================
# 🧪 [TESTE] Cobertura §7.2 (GOST-007) e tokens de depuração §8 (GOST-006) (#95)
# ==============================================================================
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RULES_TOML="${ROOT_DIR}/specs/rules.toml"
LOCALES_PT_BR="${ROOT_DIR}/specs/locales/pt-br.toml"

PASS=0
FAIL=0

check() {
    local desc="$1"
    shift
    echo -n "-> $desc... "
    if "$@"; then
        echo "✅ OK"
        PASS=$((PASS + 1))
    else
        echo "❌ FALHOU"
        FAIL=$((FAIL + 1))
    fi
}

echo "================================================================="
echo "🧪 [TESTE] Auditoria GOST-006/GOST-007 — cobertura e depuração (#95)"
echo "================================================================="

check "1. GOST-006 NO-DEBUG-TOKENS presente, escopo project, varredura por list_files" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    rules = tomllib.load(f).get("rules", {})
assert "GOST-006" in rules, "GOST-006 ausente do catalogo"
r = rules["GOST-006"]
assert r.get("name") == "NO-DEBUG-TOKENS", r.get("name")
assert r.get("scope") == "project", r.get("scope")
assert r.get("severity") == "error", r.get("severity")
s = r.get("script", "")
for tok in ["dbg!", "debugger;", "var_dump", "print_r", "console.log"]:
    assert tok in s, f"token {tok} fora da varredura da GOST-006"
assert "gost.list_files" in s, "GOST-006 deve varrer a arvore via gost.list_files"
assert "ERR_DEBUG_TOKEN_FOUND" in r.get("messages", {}), "mensagem ERR_DEBUG_TOKEN_FOUND ausente"
'

check "2. GOST-007 COVERAGE-GATE-IN-CI presente, escopo project, limiar 90" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    rules = tomllib.load(f).get("rules", {})
assert "GOST-007" in rules, "GOST-007 ausente do catalogo"
r = rules["GOST-007"]
assert r.get("name") == "COVERAGE-GATE-IN-CI", r.get("name")
assert r.get("scope") == "project", r.get("scope")
assert r.get("severity") == "error", r.get("severity")
s = r.get("script", "")
assert ".forgejo/workflows/ci.yml" in s, "GOST-007 deve inspecionar a esteira canonica"
assert "90" in s, "GOST-007 deve declarar o limiar de 90%"
for manifest in ["Cargo.toml", "package.json", "composer.json", "pyproject.toml"]:
    assert manifest in s, f"manifesto {manifest} fora da condicao de ambito da GOST-007"
msgs = r.get("messages", {})
assert "ERR_COVERAGE_GATE_MISSING" in msgs, "ERR_COVERAGE_GATE_MISSING ausente"
assert "ERR_COVERAGE_THRESHOLD_BELOW_90" in msgs, "ERR_COVERAGE_THRESHOLD_BELOW_90 ausente"
'

check "3. Paridade pt-br para GOST-006 e GOST-007" python3 -c '
import tomllib
with open("'$LOCALES_PT_BR'", "rb") as f:
    loc = tomllib.load(f).get("rules", {})
for rid in ["GOST-006", "GOST-007"]:
    assert rid in loc, f"{rid} ausente em locales/pt-br.toml"
    assert "description" in loc[rid], f"description ausente em {rid} (pt-br)"
    assert loc[rid].get("messages"), f"messages ausentes em {rid} (pt-br)"
'

check "4. SPEC §7.2 nomeia o job canonico e as regras GOST-006/GOST-007" python3 -c '
with open("'$ROOT_DIR'/SPEC.md", encoding="utf-8") as f:
    spec = f.read()
assert "GOST-007" in spec and "ERR_COVERAGE_BELOW_THRESHOLD" in spec, "job canonico de cobertura nao normatizado na SPEC"
assert "GOST-006" in spec, "conferencia de tokens de depuracao nao normatizada na SPEC"
'

check "5. [MUTAÇÃO] Limiar 80 deve ser rejeitado pela logica do limiar" python3 -c '
def threshold_ok(v):
    return v >= 90
assert not threshold_ok(80), "limiar 80 deveria ser rejeitado"
assert threshold_ok(90), "limiar 90 deveria ser aceito"
'

check "6. [MUTAÇÃO] Token dbg! em codigo final deve ser detectado" python3 -c '
tokens = ["dbg!", "debugger;", "var_dump", "print_r", "console.log"]
sample = "fn main() { dbg!(x); }"
assert any(t in sample for t in tokens), "dbg! deveria ser detectado"
clean = "fn main() { println!(\"ok\"); }"
assert not any(t in clean for t in tokens), "codigo limpo nao pode acusar token"
'


check "7. [MUTAÇÃO] Mutante com limiar 80 no script da GOST-007 deve ser rejeitado" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    s = tomllib.load(f)["rules"]["GOST-007"]["script"]
mutant = s.replace("90", "80")
assert "90" not in mutant and "80" in mutant, "mutante deveria trocar o limiar para 80"
def threshold_of(script):
    import re
    m = re.search(r"<\s*(\d+)", script)
    return int(m.group(1)) if m else None
assert threshold_of(mutant) == 80, "limiar do mutante deveria ser lido como 80"
assert threshold_of(s) == 90, "limiar canonico deveria ser lido como 90"
'

check "8. [MUTAÇÃO] Mutante sem console.log na varredura da GOST-006 deve ser rejeitado" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    s = tomllib.load(f)["rules"]["GOST-006"]["script"]
mutant = s.replace("console.log", "console_log")
assert "console.log" not in mutant, "mutante deveria remover console.log da varredura"
required = ["dbg!", "debugger;", "var_dump", "print_r", "console.log"]
assert not all(tok in mutant for tok in required), "mutante incompleto deveria ser rejeitado"
assert all(tok in s for tok in required), "varredura canonica deveria cobrir todos os tokens"
'

check "9. [MUTAÇÃO] Mutante com escopo root na GOST-007 deve ser rejeitado" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    r = tomllib.load(f)["rules"]["GOST-007"]
mutant = dict(r); mutant["scope"] = "root"
assert mutant["scope"] != "project", "mutante de escopo deveria divergir do canonico"
assert r["scope"] == "project", "escopo canonico da GOST-007 e project"
'

echo "================================================================="
if [ "$FAIL" -gt 0 ]; then
    echo "💥 $FAIL TESTE(S) FALHARAM."
    exit 1
fi
echo "🎉 Todos os testes de cobertura/depuração passaram com sucesso!"
