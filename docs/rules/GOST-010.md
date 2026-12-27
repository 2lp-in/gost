# GOST-010 — VERSION-MANIFEST-CHANGELOG-SYNC

## Severidade
`ERROR` (Bloqueante)

## Escopo
`project`

## Descrição do Requisito
Regra executável da sincronia dos arquivos de versão (GOST §4.1/§4.2;
ticket gost#96). Complementa a GOST-008 (job de bump e portão de
publicação, gost#91): aquela cobre o job; esta cobre a sincronia dos
arquivos. Em todo repositório com arquivo `VERSION`:

1. O `VERSION` contém uma versão SemVer 2.0.0 válida (sem prefixo `v`).
2. **Manifestos de pacote em sincronia**: quando presentes, o campo de
   versão de `Cargo.toml` (`package.version`), `package.json`
   (`version`) e `pyproject.toml` (`project.version`) é idêntico ao
   **núcleo de release** do `VERSION` (o SemVer puro, sem o sufixo
   `-dev`/metadados que o `VERSION` de trabalho carrega entre releases).
3. **CHANGELOG em sincronia**: o `CHANGELOG.md` segue o formato
   Keep a Changelog — contém ao menos um cabeçalho de release na forma
   `## [x.y.z]` — e o cabeçalho de release mais recente **não excede**
   o núcleo de release do `VERSION`: o CHANGELOG nunca está à frente
   do arquivo de versão. No selo da release, os dois coincidem; entre
   releases, o `VERSION` de trabalho pode estar à frente da última
   release registrada, nunca atrás.
4. **Paridade tag × VERSION**: quando o repositório tem tags de release
   (refs `v<x.y.z>` ou `<x.y.z>` em `.git/refs/tags/` ou em
   `.git/packed-refs`), toda tag é de release limpa (SemVer puro, sem
   sufixo `-dev` ou pré-release) e a maior tag SemVer **não excede** o
   `VERSION`: a tag nunca está à frente do arquivo de versão. No selo
   da release, tag e `VERSION` coincidem; entre releases, o `VERSION`
   de trabalho pode estar à frente da última tag, nunca atrás.
   Repositório sem nenhuma tag ainda não selou release e este item
   não se aplica.

## Caso Prático de Erro
O motor de governança emite `[FAIL] GOST-010` com um dos códigos:

- `ERR_SYNC_VERSION_INVALID` — `VERSION` ausente, vazio ou fora do SemVer.
- `ERR_SYNC_MANIFEST_DIVERGENCE` — manifesto de pacote com versão
  diferente do `VERSION`.
- `ERR_SYNC_CHANGELOG_FORMAT` — `CHANGELOG.md` ausente ou sem nenhum
  cabeçalho `## [x.y.z]` no formato Keep a Changelog.
- `ERR_SYNC_CHANGELOG_DIVERGENCE` — release mais recente do CHANGELOG
  à frente do núcleo de release do `VERSION`.
- `ERR_SYNC_TAG_DIVERGENCE` — tag de release suja (com sufixo de pré-release) ou maior tag de release à frente do `VERSION`.

## Como Resolver
1. Corrija o `VERSION` para a versão pretendida, em SemVer puro.
2. Atualize o campo de versão de cada manifesto de pacote presente
   para o mesmo valor (o bump canônico da GOST-008 faz isso pela esteira).
3. Registre a release no topo do `CHANGELOG.md` como `## [<VERSION>]`
   com a data, no formato Keep a Changelog.
4. Sele a tag de release somente sobre a versão limpa igual ao
   `VERSION` (tags são sempre de release limpa, nunca `-dev`), e
   nunca crie tag à frente do `VERSION`.
5. Re-execute o comando de verificação para validar a conformidade.

## Desativação Declarativa
Somente pelo mecanismo de waivers auditados (§14.2), com ticket e
motivo; agente de IA é proibido de criar ou editar waiver.

## Numeração

Número atribuído na criação, após conferência contra o catálogo
publicado (GOST-001…005), o catálogo compilado do avaliador
(GOST-006, regra de waiver) e as branches abertas da família
(GOST-006/GOST-007 na branch do gost#95; GOST-008 adotada pelo
gost#91; GOST-009 adotada pelo gost#94) — GOST-010 era o próximo
número livre, conforme a régua da Lumen de 2026-12-27.
