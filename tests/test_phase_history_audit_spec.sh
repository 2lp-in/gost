#!/usr/bin/env bash
# ==============================================================================
# 🧪 [TESTE] Regra GOST-009 — auditoria git-history de fases e laudo ph9 (#94)
# ==============================================================================
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RULES_TOML="${ROOT_DIR}/specs/rules.toml"
COMPILED_TOML="${ROOT_DIR}/.gost/rules.toml"
LOCALES_PT_BR="${ROOT_DIR}/specs/locales/pt-br.toml"
RULE_DOC="${ROOT_DIR}/docs/rules/GOST-009.md"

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
echo "🧪 [TESTE] GOST-009 PHASE-HISTORY-AUDIT (#94)"
echo "================================================================="

check "1. GOST-009 presente em specs/rules.toml com escopo git-history" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    rules = tomllib.load(f).get("rules", {})
assert "GOST-009" in rules, "GOST-009 ausente de specs/rules.toml"
r = rules["GOST-009"]
assert r.get("name") == "PHASE-HISTORY-AUDIT", r.get("name")
assert r.get("scope") == "git-history", r.get("scope")
assert r.get("severity") == "error", r.get("severity")
s = r.get("script", "")
assert "gost.git_commits" in s, "script deve auditar o historico via gost.git_commits"
assert "gost.count_lines" in s, "script deve medir o corpo do laudo via gost.count_lines"
for code in ["ERR_COMMIT_WITHOUT_TICKET_REF", "ERR_PHASE_MARKER_INVALID", "ERR_PHASE9_REPORT_TOO_SHORT", "ERR_PHASE9_REPORT_SECTIONS_MISSING"]:
    assert code in s, f"codigo {code} ausente do script"
    assert code in r.get("messages", {}), f"mensagem de {code} ausente"
'

check "2. Paridade: GOST-009 identica em .gost/rules.toml (compilado)" python3 -c '
import tomllib
def load(p):
    with open(p, "rb") as f:
        return tomllib.load(f).get("rules", {})
src = load("'$RULES_TOML'").get("GOST-009")
comp = load("'$COMPILED_TOML'").get("GOST-009")
assert comp is not None, "GOST-009 ausente de .gost/rules.toml"
for k in ["name", "severity", "scope", "description", "script"]:
    assert src.get(k) == comp.get(k), f"campo {k} diverge entre specs/rules.toml e .gost/rules.toml"
'

check "3. Locale pt-br descreve a GOST-009" python3 -c '
import tomllib
with open("'$LOCALES_PT_BR'", "rb") as f:
    loc = tomllib.load(f).get("rules", {})
assert "GOST-009" in loc, "GOST-009 ausente de specs/locales/pt-br.toml"
assert "description" in loc["GOST-009"]
'

check "4. Documento docs/rules/GOST-009.md com secoes obrigatorias" python3 -c '
with open("'$RULE_DOC'", encoding="utf-8") as f:
    text = f.read()
for sec in ["## Severidade", "## Escopo", "## Caso Prático de Erro", "## Como Resolver"]:
    assert sec in text, f"secao {sec} ausente"
assert "git-history" in text
assert "GOSPLAN-003" in text, "doc deve citar a definicao unica do laudo (GOSPLAN-003)"
'

# --- Comportamento da auditoria (espelho da logica da regra) -----------------
check "5. Historico conforme e aceito; violacoes sao rejeitadas" python3 -c '
import re

def audit(commits):
    # espelho fiel da logica do script Lua da GOST-009
    for c in commits:
        header, body, parents = c["header"], c.get("body", ""), c.get("parents", [1])
        if len(parents) >= 2:
            continue
        if re.match(r"^chore\(release\):", header) or re.match(r"^chore\(version\):", header):
            continue
        is_ph9 = re.search(r"\(closes #\d+ - ph9\)", header) is not None
        has_ref = (re.search(r"\(ref #\d+", header) or re.search(r"\(closes #\d+", header)
                   or re.search(r"ref [\w.\-]+/[\w.\-]+#\d+", header))
        if not has_ref:
            return "ERR_COMMIT_WITHOUT_TICKET_REF"
        if "- ph" in header:
            ok = (re.search(r"\(ref #\d+ - ph[3-8]\)", header) or is_ph9
                  or re.search(r"\(closes #\d+ - chore\)", header))
            if not ok:
                return "ERR_PHASE_MARKER_INVALID"
        if is_ph9:
            lines = 0 if body == "" else len(body.splitlines())
            if lines < 15:
                return "ERR_PHASE9_REPORT_TOO_SHORT"
            def sec(*pats):
                return any(re.search(p, body) for p in pats)
            ok = (sec(r"\[Summary\]:", r"\[Resumo\]:") and sec(r"\[Solution\]:", r"\[Solu", )
                  and sec(r"\[Rejected Decisions\]:", r"Decis") and sec(r"\[Validation\]:", r"Valida"))
            if not ok:
                return "ERR_PHASE9_REPORT_SECTIONS_MISSING"
    return None

laudo = "\n".join(["[Resumo]:", "x", "[Solução]:", "x", "[Decisões Recusadas]:", "x", "[Validação]:", "x"] + ["linha"] * 10)
good = [
    {"header": "docs: algo (ref #94 - ph3)", "body": "", "parents": [1]},
    {"header": "feat: algo (closes #94 - ph9)", "body": laudo, "parents": [1]},
    {"header": "Merge pull request x", "body": "", "parents": [1, 2]},
    {"header": "chore(release): v1.7.3", "body": "", "parents": [1]},
    {"header": "chore: remontar (ref lumen/gost#55)", "body": "", "parents": [1]},
]
assert audit(good) is None, audit(good)
assert audit([{"header": "feat: sem ticket", "body": "", "parents": [1]}]) == "ERR_COMMIT_WITHOUT_TICKET_REF"
assert audit([{"header": "feat: fase errada (ref #9 - ph2)", "body": "", "parents": [1]}]) == "ERR_PHASE_MARKER_INVALID"
assert audit([{"header": "feat: fecha (closes #9 - ph9)", "body": "curto", "parents": [1]}]) == "ERR_PHASE9_REPORT_TOO_SHORT"
sem_secao = "\n".join(["[Resumo]:", "x", "[Solução]:", "x", "[Validação]:", "x"] + ["linha"] * 12)
assert audit([{"header": "feat: fecha (closes #9 - ph9)", "body": sem_secao, "parents": [1]}]) == "ERR_PHASE9_REPORT_SECTIONS_MISSING"
'

echo "================================================================="
if [ "$FAIL" -gt 0 ]; then
    echo "💥 $FAIL TESTE(S) FALHARAM."
    exit 1
fi
echo "🎉 Todos os testes da GOST-009 passaram!"
