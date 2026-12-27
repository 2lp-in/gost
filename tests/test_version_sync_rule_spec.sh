#!/usr/bin/env bash
# ==============================================================================
# 🧪 [TESTE] Regra GOST-010 — sincronia VERSION × manifestos × CHANGELOG
#    e paridade tag × VERSION (gost#96, §4.1/§4.2)
# ==============================================================================
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RULES_TOML="${ROOT_DIR}/specs/rules.toml"
COMPILED_TOML="${ROOT_DIR}/.gost/rules.toml"
LOCALES_PT_BR="${ROOT_DIR}/specs/locales/pt-br.toml"

PASS=0
FAIL=0

check() {
    local desc="$1"
    shift
    echo -n "-> $desc... "
    if "$@" >/dev/null 2>&1; then
        echo "✅ OK"
        PASS=$((PASS + 1))
    else
        echo "❌ FALHOU"
        FAIL=$((FAIL + 1))
    fi
}

echo "================================================================="
echo "🧪 [TESTE] Auditoria da regra GOST-010 (gost#96)"
echo "================================================================="

check "1. GOST-010 existe no catálogo-fonte com nome/escopo/severidade canônicos" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    rules = tomllib.load(f).get("rules", {})
assert "GOST-010" in rules, "GOST-010 ausente de specs/rules.toml"
r = rules["GOST-010"]
assert r["name"] == "VERSION-MANIFEST-CHANGELOG-SYNC", r["name"]
assert r["severity"] == "error", r["severity"]
assert r["scope"] == "project", r["scope"]
assert "https://gost.2lp.in/3.3.0/rules/GOST-010" == r["docs_url"], r["docs_url"]
'

check "2. Script da GOST-010 cobre os critérios do ticket" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    rules = tomllib.load(f).get("rules", {})
s = rules["GOST-010"]["script"]
for needle in ["VERSION", "Cargo.toml", "package.json", "pyproject.toml",
               "CHANGELOG.md", "refs/tags", "packed-refs"]:
    assert needle in s, f"script da GOST-010 sem o criterio: {needle}"
msgs = rules["GOST-010"]["messages"]
for code in ["ERR_SYNC_VERSION_INVALID", "ERR_SYNC_MANIFEST_DIVERGENCE",
             "ERR_SYNC_CHANGELOG_FORMAT", "ERR_SYNC_CHANGELOG_DIVERGENCE",
             "ERR_SYNC_TAG_DIVERGENCE"]:
    assert code in msgs, f"mensagem ausente: {code}"
    assert code in s, f"script nao emite: {code}"
'

check "3. Catálogo compilado .gost/rules.toml idêntico ao fonte" cmp -s "$RULES_TOML" "$COMPILED_TOML"

check "4. Locale pt-br tem descrição e mensagens da GOST-010" python3 -c '
import tomllib
with open("'$LOCALES_PT_BR'", "rb") as f:
    loc = tomllib.load(f).get("rules", {})
assert "GOST-010" in loc, "GOST-010 ausente em locales/pt-br.toml"
assert "description" in loc["GOST-010"]
for code in ["ERR_SYNC_MANIFEST_DIVERGENCE", "ERR_SYNC_TAG_DIVERGENCE"]:
    assert code in loc["GOST-010"]["messages"], f"mensagem pt-br ausente: {code}"
'

# --- Fixtures funcionais avaliados pelo motor real (lunokhod) -----------------
LUNOKHOD_BIN="$(command -v lunokhod || true)"

make_fixture() {
    local dir="$1"
    mkdir -p "$dir/.gost" "$dir/.git/refs/tags"
    cp "$RULES_TOML" "$dir/.gost/rules.toml"
    printf 'name = "fixture"\n' > "$dir/.gost/profile.toml"
    printf 'GNU GENERAL PUBLIC LICENSE\n' > "$dir/LICENSE"
    printf '1.2.3\n' > "$dir/VERSION"
    printf '# Fixture\n' > "$dir/README.md"
    printf '# Changelog\n\n## [1.2.3] - 2026-12-27\n\n### Fixed\n- x\n' > "$dir/CHANGELOG.md"
    printf '[package]\nname = "fixture"\nversion = "1.2.3"\n' > "$dir/Cargo.toml"
    : > "$dir/.git/refs/tags/v1.2.3"
}

run_fixture() {
    # $1 = dir, $2 = PASS|FAIL esperado para GOST-010
    local dir="$1" want="$2" out
    out="$("$LUNOKHOD_BIN" check -d "$dir" 2>&1 || true)"
    if [ "$want" = "PASS" ]; then
        grep -q "PASS] GOST-010" <<<"$out"
    else
        grep -q "FAIL] GOST-010" <<<"$out"
    fi
}

if [ -n "$LUNOKHOD_BIN" ]; then
    TMP_FX="$(mktemp -d)"
    trap 'rm -rf "$TMP_FX"' EXIT

    make_fixture "$TMP_FX/ok"
    check "5. [FUNCIONAL] repo em sincronia total passa na GOST-010" run_fixture "$TMP_FX/ok" PASS

    make_fixture "$TMP_FX/manifesto-divergente"
    sed -i 's/version = "1.2.3"/version = "9.9.9"/' "$TMP_FX/manifesto-divergente/Cargo.toml"
    check "6. [FUNCIONAL] manifesto divergente do VERSION falha na GOST-010" run_fixture "$TMP_FX/manifesto-divergente" FAIL

    make_fixture "$TMP_FX/changelog-divergente"
    sed -i 's/## \[1.2.3\]/## [1.2.2]/' "$TMP_FX/changelog-divergente/CHANGELOG.md"
    check "7. [FUNCIONAL] CHANGELOG divergente do VERSION falha na GOST-010" run_fixture "$TMP_FX/changelog-divergente" FAIL

    make_fixture "$TMP_FX/tag-a-frente"
    : > "$TMP_FX/tag-a-frente/.git/refs/tags/v1.2.4"
    check "8. [FUNCIONAL] tag de release à frente do VERSION falha na GOST-010" run_fixture "$TMP_FX/tag-a-frente" FAIL
else
    echo "-> lunokhod ausente do PATH; fixtures funcionais pulados (checks 5-8)"
fi

echo "================================================================="
if [ "$FAIL" -gt 0 ]; then
    echo "💥 $FAIL TESTE(S) FALHARAM."
    exit 1
fi
echo "🎉 Todos os testes da regra GOST-010 passaram com sucesso!"
