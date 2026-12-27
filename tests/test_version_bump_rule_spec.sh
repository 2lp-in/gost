#!/usr/bin/env bash
# ==============================================================================
# 🧪 [TESTE] Regra GOST-008 — job version-bump canônico, ERR_BUMP_PUSH e
#    portão de publicação (gost#91, §4.1)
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
echo "🧪 [TESTE] Auditoria da regra GOST-008 (gost#91)"
echo "================================================================="

check "1. GOST-008 existe no catálogo-fonte com nome/escopo/severidade canônicos" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    rules = tomllib.load(f).get("rules", {})
assert "GOST-008" in rules, "GOST-008 ausente de specs/rules.toml"
r = rules["GOST-008"]
assert r["name"] == "CANONICAL-VERSION-BUMP-JOB", r["name"]
assert r["severity"] == "error", r["severity"]
assert r["scope"] == "project", r["scope"]
assert "https://gost.2lp.in/3.3.0/rules/GOST-008" == r["docs_url"], r["docs_url"]
'

check "2. Script da GOST-008 cobre os seis critérios do ticket" python3 -c '
import tomllib
with open("'$RULES_TOML'", "rb") as f:
    rules = tomllib.load(f).get("rules", {})
s = rules["GOST-008"]["script"]
for needle in ["version-bump", "chore/version-bump-", "chore(version):",
               "[skip ci]", "ERR_BUMP_PUSH", "VERSION", "exit 1",
               "Cargo.toml", "package.json"]:
    assert needle in s, f"script da GOST-008 sem o criterio: {needle}"
msgs = rules["GOST-008"]["messages"]
for code in ["ERR_BUMP_JOB_MISSING", "ERR_BUMP_BRANCH_PATTERN",
             "ERR_BUMP_LOOP_GUARD", "ERR_BUMP_SKIP_CI",
             "ERR_BUMP_PUSH_MISSING", "ERR_PUBLISH_GATE_MISSING"]:
    assert code in msgs, f"mensagem ausente: {code}"
    assert code in s, f"script nao emite: {code}"
'

check "3. Catálogo compilado .gost/rules.toml idêntico ao fonte" cmp -s "$RULES_TOML" "$COMPILED_TOML"

check "4. Locale pt-br tem descrição e mensagens da GOST-008" python3 -c '
import tomllib
with open("'$LOCALES_PT_BR'", "rb") as f:
    loc = tomllib.load(f).get("rules", {})
assert "GOST-008" in loc, "GOST-008 ausente em locales/pt-br.toml"
assert "description" in loc["GOST-008"]
for code in ["ERR_BUMP_JOB_MISSING", "ERR_BUMP_PUSH_MISSING", "ERR_PUBLISH_GATE_MISSING"]:
    assert code in loc["GOST-008"]["messages"], f"mensagem pt-br ausente: {code}"
'

# --- Fixtures funcionais avaliados pelo motor real (lunokhod) -----------------
LUNOKHOD_BIN="$(command -v lunokhod || true)"

make_fixture() {
    local dir="$1"
    mkdir -p "$dir/.gost" "$dir/.forgejo/workflows"
    cp "$RULES_TOML" "$dir/.gost/rules.toml"
    printf 'name = "fixture"\n' > "$dir/.gost/profile.toml"
    printf 'GNU GENERAL PUBLIC LICENSE\n' > "$dir/LICENSE"
    printf '1.2.3\n' > "$dir/VERSION"
    printf '# Fixture\n' > "$dir/README.md"
    printf '# Changelog\n\n## [1.2.3] - 2026-12-27\n\n### Fixed\n- x\n' > "$dir/CHANGELOG.md"
}

wf_conforme() {
    cat <<'YAML'
name: CI
on:
  push:
    branches: [main]
jobs:
  publish:
    runs-on: ubuntu-latest
    steps:
      - name: "Portão artefato x VERSION"
        run: |
          V="$(cat VERSION)"
          if [ "$V" != "1.2.3" ]; then echo "ERR_PUBLISH_VERSION_DIVERGENCE" >&2; exit 1; fi
      - name: "Upload do artefato"
        run: cccp package upload dist
  version-bump:
    runs-on: ubuntu-latest
    if: "!contains(github.event.head_commit.message, 'chore(version):')"
    steps:
      - name: "Entregar bump por PR curto"
        run: |
          git checkout -b "chore/version-bump-123"
          git commit -m "chore(version): bump"
          # Falha de entrega: ERR_BUMP_PUSH (gost SS4.1)
          git push forge "chore/version-bump-123" || { echo "ERR_BUMP_PUSH" >&2; exit 1; }
YAML
}

run_fixture() {
    # $1 = dir, $2 = PASS|FAIL esperado para GOST-008
    local dir="$1" want="$2" out
    out="$("$LUNOKHOD_BIN" check -d "$dir" 2>&1 || true)"
    if [ "$want" = "PASS" ]; then
        grep -q "PASS] GOST-008" <<<"$out"
    else
        grep -q "FAIL] GOST-008" <<<"$out"
    fi
}

if [ -n "$LUNOKHOD_BIN" ]; then
    TMP_FX="$(mktemp -d)"
    trap 'rm -rf "$TMP_FX"' EXIT

    make_fixture "$TMP_FX/ok"
    printf '[package]\nname = "fixture"\nversion = "1.2.3"\n' > "$TMP_FX/ok/Cargo.toml"
    wf_conforme > "$TMP_FX/ok/.forgejo/workflows/ci.yml"
    check "5. [FUNCIONAL] repo distribuidor conforme passa na GOST-008" run_fixture "$TMP_FX/ok" PASS

    make_fixture "$TMP_FX/sem-bump"
    printf '[package]\nname = "fixture"\nversion = "1.2.3"\n' > "$TMP_FX/sem-bump/Cargo.toml"
    printf 'name: CI\njobs:\n  test:\n    runs-on: ubuntu-latest\n    steps:\n      - run: echo ok\n' > "$TMP_FX/sem-bump/.forgejo/workflows/ci.yml"
    check "6. [FUNCIONAL] repo distribuidor sem job version-bump falha na GOST-008" run_fixture "$TMP_FX/sem-bump" FAIL

    make_fixture "$TMP_FX/skip-ci"
    printf '[package]\nname = "fixture"\nversion = "1.2.3"\n' > "$TMP_FX/skip-ci/Cargo.toml"
    wf_conforme | sed 's/git push forge/git push forge # [skip ci]/' > "$TMP_FX/skip-ci/.forgejo/workflows/ci.yml"
    check "7. [FUNCIONAL] [skip ci] no workflow do bump falha na GOST-008" run_fixture "$TMP_FX/skip-ci" FAIL

    make_fixture "$TMP_FX/sem-manifesto"
    wf_conforme > "$TMP_FX/sem-manifesto/.forgejo/workflows/ci.yml"
    check "8. [FUNCIONAL] repo sem manifesto de pacote: regra não se aplica (PASS)" run_fixture "$TMP_FX/sem-manifesto" PASS
else
    echo "-> lunokhod ausente do PATH; fixtures funcionais pulados (checks 5-8)"
fi

echo "================================================================="
if [ "$FAIL" -gt 0 ]; then
    echo "💥 $FAIL TESTE(S) FALHARAM."
    exit 1
fi
echo "🎉 Todos os testes da regra GOST-008 passaram com sucesso!"
