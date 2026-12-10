#!/usr/bin/env bash
# Prepara a base e instala o Hermes. A configuração interativa fica no runbook.
set -euo pipefail

case "${1:---check}" in
  --check|--install) mode="${1:---check}" ;;
  --help|-h) printf 'Uso: %s [--check | --install]\n' "$0"; exit 0 ;;
  *) printf 'Opção inválida. Use --help.\n' >&2; exit 2 ;;
esac
if (( $# > 1 )); then
  printf 'Forneça apenas uma opção. Use --help.\n' >&2
  exit 2
fi

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

. /etc/os-release
[[ "$ID" == ubuntu && "$VERSION_ID" == 24.04 ]] || fail 'Use Ubuntu 24.04 LTS.'
[[ "$(uname -m)" == x86_64 ]] || fail 'Use uma VM x86_64.'
(( EUID != 0 )) || fail 'Execute com a conta do operador, com acesso a sudo.'
command -v sudo >/dev/null || fail 'Instale sudo e configure a conta do operador.'
command -v uv >/dev/null || fail 'Disponibilize uv 0.12.3 no PATH do operador.'
uv --version | awk '$1 == "uv" && $2 == "0.12.3" { found=1 } END { exit !found }' ||
  fail 'A versão esperada de uv é 0.12.3.'

source_dir="$HOME/.local/src/hermes-agent"
upstream=https://github.com/NousResearch/hermes-agent.git
revision=d923a5eb487a17c0a68801bba9ef0f56c81040a8
if [[ -e "$source_dir" ]]; then
  command -v git >/dev/null || fail 'Git é necessário para conferir o checkout existente.'
  [[ -e "$source_dir/.git" ]] || fail 'O destino existente não é um checkout Hermes.'
  [[ "$(git -C "$source_dir" remote get-url origin)" == "$upstream" ]] ||
    fail 'A origem do checkout existente diverge do baseline.'
  [[ -z "$(git -C "$source_dir" status --porcelain)" ]] ||
    fail 'Há alterações locais no checkout Hermes.'
fi

printf 'VM: %s\nCheckout: %s\nRevisão: %s\n' "$(hostname)" "$source_dir" "$revision"
if [[ "$mode" == --check ]]; then
  printf 'Pré-verificação concluída.\n'
  exit 0
fi

sudo -v
sudo apt-get update
sudo apt-get install -y ca-certificates curl git jq python3 python3-venv openssh-client
install -d -m 0755 "$HOME/.local/src"
if [[ ! -e "$source_dir" ]]; then
  git clone "$upstream" "$source_dir"
fi
if ! git -C "$source_dir" cat-file -e "$revision^{commit}"; then
  git -C "$source_dir" fetch origin "$revision"
fi
git -C "$source_dir" checkout --detach "$revision"
uv python install 3.14.7
uv sync --project "$source_dir" --locked --python 3.14.7 --no-dev \
  --extra telegram --extra stt-whisper
"$source_dir/.venv/bin/python" --version
"$source_dir/.venv/bin/hermes" gateway --help
printf 'Base instalada. Continue na configuração do gateway descrita no runbook.\n'
