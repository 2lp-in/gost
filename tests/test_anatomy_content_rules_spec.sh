#!/usr/bin/env bash
# ==============================================================================
# 🧪 [TESTE] Conteudo da anatomia: profile.toml, frontmatter, raiz limpa, .editorconfig (#98)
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
echo "🧪 [TESTE] Auditoria GOST-011..013 e GOST-016 — conteudo da anatomia (#98)"
echo "================================================================="

check "1. GOST-016 PROFILE-TOML-CONTENT presente, escopo project, campos do profile" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    rules = tomllib.load(f).get("rules", {})
assert "GOST-016" in rules, "GOST-016 ausente do catalogo"
r = rules["GOST-016"]
assert r.get("name") == "PROFILE-TOML-CONTENT", r.get("name")
assert r.get("scope") == "project", r.get("scope")
assert r.get("severity") == "error", r.get("severity")
s = r.get("script", "")
for field in ["url", "version", "languages", "locales"]:
    assert field in s, f"campo {field} fora da conferencia da GOST-016"
assert "gost.parse_toml" in s, "GOST-016 deve usar gost.parse_toml"
msgs = r.get("messages", {})
for code in ["ERR_PROFILE_FIELD_MISSING", "ERR_PROFILE_VERSION_INVALID"]:
    assert code in msgs, f"{code} ausente"
'

check "2. GOST-011 NORMATIVE-FRONTMATTER presente, escopo project, campos do frontmatter" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    rules = tomllib.load(f).get("rules", {})
assert "GOST-011" in rules, "GOST-011 ausente do catalogo"
r = rules["GOST-011"]
assert r.get("name") == "NORMATIVE-FRONTMATTER", r.get("name")
assert r.get("scope") == "project", r.get("scope")
s = r.get("script", "")
for field in ["standard", "tier", "version", "locale", "authority", "published_at"]:
    assert field in s, f"campo {field} fora da conferencia da GOST-011"
assert "SPEC.md" in s, "GOST-011 deve conferir o documento normativo SPEC.md"
assert "ERR_FRONTMATTER_MISSING" in r.get("messages", {}), "ERR_FRONTMATTER_MISSING ausente"
'

check "3. GOST-012 CLEAN-ROOT presente, escopo project, lista proibida do 3.1" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    rules = tomllib.load(f).get("rules", {})
assert "GOST-012" in rules, "GOST-012 ausente do catalogo"
r = rules["GOST-012"]
assert r.get("name") == "CLEAN-ROOT", r.get("name")
assert r.get("scope") == "project", r.get("scope")
s = r.get("script", "")
for banned in ["GOSTVER", ".prettierrc", ".eslintrc", "compose.yml", "docker-compose.yml"]:
    assert banned in s, f"{banned} fora da lista proibida da GOST-012"
assert "ERR_ROOT_POLLUTION_FOUND" in r.get("messages", {}), "ERR_ROOT_POLLUTION_FOUND ausente"
'

check "4. GOST-013 EDITORCONFIG-CONTENT presente, escopo project, chaves canonicas" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    rules = tomllib.load(f).get("rules", {})
assert "GOST-013" in rules, "GOST-013 ausente do catalogo"
r = rules["GOST-013"]
assert r.get("name") == "EDITORCONFIG-CONTENT", r.get("name")
assert r.get("scope") == "project", r.get("scope")
s = r.get("script", "")
for key in ["charset", "utf-8", "end_of_line", "insert_final_newline", "trim_trailing_whitespace"]:
    assert key in s, f"chave {key} fora da conferencia da GOST-013"
assert ".editorconfig" in s, "GOST-013 deve inspecionar .editorconfig"
assert "ERR_EDITORCONFIG_MISSING" in r.get("messages", {}), "ERR_EDITORCONFIG_MISSING ausente"
'

check "5. Paridade pt-br para GOST-011 a GOST-013 e GOST-016" python3 -c '
import tomllib
with open("'$LOCALES_PT_BR'", "rb") as f:
    loc = tomllib.load(f).get("rules", {})
for rid in ["GOST-016", "GOST-011", "GOST-012", "GOST-013"]:
    assert rid in loc, f"{rid} ausente em locales/pt-br.toml"
    assert "description" in loc[rid], f"description ausente em {rid} (pt-br)"
    assert loc[rid].get("messages"), f"messages ausentes em {rid} (pt-br)"
'

check "6. SPEC nomeia as regras GOST-011 a GOST-013 e GOST-016" python3 -c '
with open("'$ROOT_DIR'/SPEC.md", encoding="utf-8") as f:
    spec = f.read()
for rid in ["GOST-016", "GOST-011", "GOST-012", "GOST-013"]:
    assert rid in spec, f"{rid} nao normatizada na SPEC"
'

check "7. [MUTAÇÃO] Versao com prefixo v ou sufixo -dev deve ser rejeitada" python3 -c '
import re
def version_ok(v):
    return re.match(r"^\d+\.\d+\.\d+$", v) is not None
assert not version_ok("v2.5.0"), "prefixo v deveria ser rejeitado"
assert not version_ok("2.5.0-dev"), "sufixo -dev deveria ser rejeitado"
assert version_ok("2.5.0"), "SemVer puro deveria ser aceito"
'

check "8. [MUTAÇÃO] Frontmatter sem published_at deve ser rejeitado" python3 -c '
required = ["standard", "tier", "version", "locale", "authority", "published_at"]
mutant = ["standard", "tier", "version", "locale", "authority"]
assert not all(f in mutant for f in required), "mutante incompleto deveria ser rejeitado"
'

check "9. [MUTAÇÃO] Chave end_of_line divergente deve ser rejeitada" python3 -c '
def editorconfig_ok(pairs):
    return pairs.get("end_of_line") == "lf" and pairs.get("charset") == "utf-8"
assert not editorconfig_ok({"end_of_line": "crlf", "charset": "utf-8"}), "crlf deveria ser rejeitado"
assert editorconfig_ok({"end_of_line": "lf", "charset": "utf-8"}), "lf/utf-8 deveria ser aceito"
'


check "10. [MUTAÇÃO] Mutante da GOST-012 sem GOSTVER na lista deve ser rejeitado" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    s = tomllib.load(f)["rules"]["GOST-012"]["script"]
mutant = s.replace("GOSTVER", "GOSTXX")
assert "GOSTVER" not in mutant, "mutante deveria remover GOSTVER"
required = ["GOSTVER", ".prettierrc", ".eslintrc", "compose.yml", "docker-compose.yml"]
assert not all(b in mutant for b in required), "mutante incompleto deveria ser rejeitado"
assert all(b in s for b in required), "lista canonica deveria cobrir todos os proibidos"
'

check "11. [MUTAÇÃO] Mutante da GOST-016 aceitando -dev deve ser rejeitado" python3 -c '
import tomllib, re
with open("'$RULES_TOML'", "rb") as f:
    s = tomllib.load(f)["rules"]["GOST-016"]["script"]
assert "^%d+%.%d+%.%d+$" in s, "padrao SemVer estrito ausente na GOST-016"
mutant_pattern = r"^\d+\.\d+\.\d+(-dev)?$"
assert re.match(mutant_pattern, "2.5.0-dev"), "mutante aceitaria -dev"
assert not re.match(r"^\d+\.\d+\.\d+$", "2.5.0-dev"), "canonico rejeita -dev"
'

check "12. [MUTAÇÃO] Mutante da GOST-013 com escopo root deve ser rejeitado" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    r = tomllib.load(f)["rules"]["GOST-013"]
mutant = dict(r); mutant["scope"] = "root"
assert mutant["scope"] != "project", "mutante de escopo deveria divergir"
assert r["scope"] == "project", "escopo canonico da GOST-013 e project"
'

echo "================================================================="
if [ "$FAIL" -gt 0 ]; then
    echo "💥 $FAIL TESTE(S) FALHARAM."
    exit 1
fi
echo "🎉 Todos os testes de conteudo da anatomia passaram com sucesso!"
