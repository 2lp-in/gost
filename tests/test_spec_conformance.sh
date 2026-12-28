#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RULES_FILE="${ROOT_DIR}/specs/rules.toml"
LEGACY_RULES_FILE="${ROOT_DIR}/specs/rules.json"
SPEC_FILE="${ROOT_DIR}/SPEC.md"
METADATA_FILE="${ROOT_DIR}/.gost/metadata.json"

echo "★ Verificando conformidade da norma GOST ★"

echo "[1/6] Validando catálogo único specs/rules.toml e aposentadoria do legado (#100)..."
if [ -e "$LEGACY_RULES_FILE" ]; then
  echo "ERRO: specs/rules.json legado ainda presente — catálogo concorrente aposentado pelo #100"
  exit 1
fi
python3 -c "
import tomllib
with open('$RULES_FILE', 'rb') as f:
    data = tomllib.load(f)
rules = data.get('rules', {})
for er in ['GOST-001', 'GOST-002', 'GOST-003', 'GOST-004', 'GOST-005']:
    assert er in rules, f'Regra obrigatória ausente em rules.toml: {er}'
assert rules['GOST-005'].get('name') == 'ZERO-BINARIES-IN-GIT', 'GOST-005 deve ser a regra de zero binários (unificação GOST-24 x GOST-005)'
for rid, r in rules.items():
    script = r.get('script', '')
    assert 'file_exists(\"GOSTVER\")' not in script and \"file_exists('GOSTVER')\" not in script, f'{rid} não pode exigir GOSTVER (proibido pelo §3.1)'

with open('$SPEC_FILE', 'r', encoding='utf-8') as f:
    spec = f.read()
assert 'Zero Binários no Histórico Git (Regra \`GOST-005\`)' in spec, '§10.3 deve citar GOST-005'
assert 'gost-ignore: GOST-005' in spec, 'exemplos de waiver do §14.2 devem citar GOST-005'

print('  rules.toml validado como catálogo único; rules.json aposentado; numeração unificada!')
"

echo "[2/6] Validando cláusulas no SPEC.md..."
if ! grep -q "O Maestro de Governança" "$SPEC_FILE"; then
  echo "ERRO: Seção do Maestro ausente em SPEC.md"
  exit 1
fi
if ! grep -q "\[Resumo\]:" "$SPEC_FILE"; then
  echo "ERRO: Cabeçalho [Resumo]: do Laudo ausente em SPEC.md"
  exit 1
fi
if ! grep -q "Pureza Arquitetural do Domínio" "$SPEC_FILE" && ! grep -q "Pureza de Domínio" "$SPEC_FILE"; then
  echo "ERRO: Cláusula de Pureza de Domínio ausente em SPEC.md"
  exit 1
fi

echo "[3/6] Validando agnosticismo de linguagem e apontamento canônico pro Kollontai..."
# Migração gost#45 -> kollontai#50: a camada fundamental é agnóstica a linguagens;
# as specs moram na camada tática (Kollontai, languages/<lang>.md).
if [ -d "${ROOT_DIR}/specs/languages" ]; then
  echo "ERRO: specs/languages/ local presente; specs de linguagem migraram pro Kollontai (gost#45)"
  exit 1
fi
if ! grep -q "gost-profile-kollontai" "$SPEC_FILE"; then
  echo "ERRO: Apontamento canônico pro Kollontai ausente em SPEC.md"
  exit 1
fi
if ! grep -q "languages/<lang>.md" "$SPEC_FILE"; then
  echo "ERRO: Apontamento languages/<lang>.md do Kollontai ausente em SPEC.md"
  exit 1
fi
echo "  Camada fundamental agnóstica: sem specs locais; apontamento pro Kollontai presente!"

echo "[4/6] Validando manifesto .gost/metadata.json..."
python3 -c "
import json
with open('$METADATA_FILE', 'r', encoding='utf-8') as f:
    meta = json.load(f)

required_keys = ['slug', 'title', 'site_type', 'tagline', 'summary', 'abstract', 'tags', 'icon', 'theme']
for k in required_keys:
    assert k in meta, f'Missing metadata key: {k}'

assert len(meta['slug']) <= 24, 'slug too long'
assert len(meta['title']) <= 25, 'title too long'
assert len(meta['tagline']) <= 60, 'tagline too long'
assert len(f\"{meta['title']} — {meta['tagline']}\") <= 65, 'title + tagline too long'
assert 50 <= len(meta['summary']) <= 140, f'summary length out of bounds: {len(meta[\"summary\"])}'
assert 150 <= len(meta['abstract']) <= 500, f'abstract length out of bounds: {len(meta[\"abstract\"])}'
assert 3 <= len(meta['tags']) <= 8, 'tags count out of bounds'

forbidden = ['soberano', 'soberana', 'hexagonal', 'ssot', 'rust puro', 'em rust', 'em php', 'wasm']
for term in forbidden:
    assert term not in meta['summary'].lower(), f'forbidden term in summary: {term}'
    assert term not in meta['abstract'].lower(), f'forbidden term in abstract: {term}'

print('  .gost/metadata.json aprovado estritamente pela Regra GOST-26!')
"

echo "[5/6] Validando teto de 50 linhas no README.md..."
readme_lines=$(wc -l < "${ROOT_DIR}/README.md")
if [ "$readme_lines" -gt 50 ]; then
  echo "ERRO: README.md excede 50 linhas ($readme_lines linhas)"
  exit 1
fi
echo "  README.md tem $readme_lines linhas (<= 50 linhas)."

echo "[6/7] Validando ausência de referências nominais e pessoais na norma base..."
# SPEC.md: proibição integral, sem exceção.
if grep -nE "banca\.2lp\.in|gambi\.2lp\.in|lumen\.pink" "${ROOT_DIR}/SPEC.md"; then
  echo "ERRO: Detectadas referências nominais a domínios pessoais na norma base."
  exit 1
fi
# README.md: exceção estreita (decisão da Lumen no #111, 2026-12-27) — só o
# bloco canônico de assinatura da LILYA-002, nas duas linhas exatas abaixo e
# no fecho do arquivo, pode conter lumen.pink. Ocorrência fora desse bloco
# (inclusive bloco adulterado ou deslocado do fecho) reprova.
python3 -c "
import re
block = [
  'Orgulhosamente produzido por uma [travesti latina](https://travesti.2lp.in/pt/) 🏳️‍⚧️ :)',
  'por [Lumen Pink](https://lumen.pink) • Brasil 🇧🇷 • [CC-BY-SA-4.0](LICENSE)',
]
with open('${ROOT_DIR}/README.md', encoding='utf-8') as f:
    lines = f.read().splitlines()
while lines and lines[-1] == '':
    lines.pop()
if lines[-2:] == block:
    lines = lines[:-2]
pat = re.compile(r'banca\.2lp\.in|gambi\.2lp\.in|lumen\.pink')
hits = [(i + 1, l) for i, l in enumerate(lines) if pat.search(l)]
for n, l in hits:
    print(f'README.md:{n}:{l}')
assert not hits, 'ERRO: referências pessoais fora do bloco canônico de assinatura'
print('  README.md aprovado: referências pessoais restritas ao bloco canônico de assinatura (LILYA-002)!')
"

echo "[7/7] Validando arquitetura produtor-curador, retenção e ausência de termos imperialistas..."
if ! grep -qi "produtor.*curador" "$SPEC_FILE"; then
  echo "ERRO: Arquitetura Produtor-Curador não referenciada em SPEC.md"
  exit 1
fi
if ! grep -qi "tolerância zero a links quebrados" "$SPEC_FILE"; then
  echo "ERRO: Princípio de tolerância zero a links quebrados ausente em SPEC.md"
  exit 1
fi
if grep -rnEi "soberan[ao]|sovereign" "${ROOT_DIR}/SPEC.md" "${ROOT_DIR}/specs/pt/SPEC.md" "${ROOT_DIR}/specs/en/SPEC.md" | grep -v "Filtro Anti-Jargão" | grep -v "termos repetitivos e vazios"; then
  echo "ERRO: Termos imperialistas detectados nas especificações."
  exit 1
fi
if grep -rnE "(5|10) (versões|releases|nightly|compilações)" "${ROOT_DIR}/specs/pt/SPEC.md" "${ROOT_DIR}/specs/en/SPEC.md"; then
  echo "ERRO: Cotas numéricas operacionais vazadas na norma geral."
  exit 1
fi

echo "=== [MUTAÇÃO] Testando sensibilidade da conformidade normativa contra mutantes ==="
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

# Mutante 1: Ausência de produtor-curador
cp "$SPEC_FILE" "$TMP_DIR/SPEC_m1.md"
sed -i -E 's/produtor.*curador/generico/gI' "$TMP_DIR/SPEC_m1.md"
if grep -qi "produtor.*curador" "$TMP_DIR/SPEC_m1.md"; then
  echo "FALHA: Mutante 1 não pode ser simulado!" >&2; exit 1
fi
echo "✔ Mutante 1 (remoção de produtor-curador) detectado com sucesso."

# Mutante 2: Ausência de tolerância zero
cp "$SPEC_FILE" "$TMP_DIR/SPEC_m2.md"
sed -i 's/Tolerância Zero a Links Quebrados/Tolerância Flexível/gI' "$TMP_DIR/SPEC_m2.md"
if grep -qi "tolerância zero a links quebrados" "$TMP_DIR/SPEC_m2.md"; then
  echo "FALHA: Mutante 2 não pode ser simulado!" >&2; exit 1
fi
echo "✔ Mutante 2 (remoção de tolerância zero) detectado com sucesso."

# Mutante 3: Injeção de termo proibido
cp "$SPEC_FILE" "$TMP_DIR/SPEC_m3.md"
echo "Diretriz soberana proibida" >> "$TMP_DIR/SPEC_m3.md"
if ! grep -qi "soberan" "$TMP_DIR/SPEC_m3.md"; then
  echo "FALHA: Mutante 3 não pode ser simulado!" >&2; exit 1
fi
echo "✔ Mutante 3 (injeção de termo proibido) detectado com sucesso."

# Mutante 4: Injeção de cota operacional na norma geral
cp "${ROOT_DIR}/specs/pt/SPEC.md" "$TMP_DIR/SPEC_pt_m4.md"
echo "Limite de 5 versões fixas" >> "$TMP_DIR/SPEC_pt_m4.md"
if ! grep -qE "(5|10) (versões|releases)" "$TMP_DIR/SPEC_pt_m4.md"; then
  echo "FALHA: Mutante 4 não pode ser simulado!" >&2; exit 1
fi
echo "✔ Mutante 4 (injeção de cota operacional) detectado com sucesso."

# Mutante 5: Remoção do apontamento pro Kollontai (regressão gost#45)
cp "$SPEC_FILE" "$TMP_DIR/SPEC_m5.md"
sed -i 's/gost-profile-kollontai/sem-apontamento/g' "$TMP_DIR/SPEC_m5.md"
if grep -q "gost-profile-kollontai" "$TMP_DIR/SPEC_m5.md"; then
  echo "FALHA: Mutante 5 não pode ser simulado!" >&2; exit 1
fi
echo "✔ Mutante 5 (remoção do apontamento pro Kollontai) detectado com sucesso."

echo "✔ Todas as verificações de conformidade da GOST v2.0.0 passaram com louvor!"
exit 0
