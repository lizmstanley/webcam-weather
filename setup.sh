#!/usr/bin/env bash

if ! [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
  echo "This script must be sourced, not executed directly."
  echo "Run 'source setup.sh' instead."
  exit 1
fi

pyenv_root="${PYENV_ROOT:-$HOME/.pyenv}"
if ! command -v pyenv >/dev/null 2>&1 && [ -x "$pyenv_root/bin/pyenv" ]; then
  export PATH="$pyenv_root/bin:$PATH"
fi
if ! command -v pyenv >/dev/null 2>&1; then
  if [ -e "$pyenv_root" ]; then
    echo "$pyenv_root exists but holds no pyenv. Fix or move it, then rerun setup."
    return 1
  fi
  echo "pyenv not found, installing..."
  curl -fsSL https://pyenv.run | bash || return 1
  export PATH="$pyenv_root/bin:$PATH"
fi

python_wanted="$(head -n 1 .python-version)"
pyenv install --skip-existing "$python_wanted" || return 1
python_bin="$(pyenv prefix "$python_wanted")/bin/python" || return 1
python_version="$("$python_bin" --version)" || return 1
if [ -e .venv ] && ! [ -f .venv/pyvenv.cfg ]; then
  echo ".venv exists but is not a virtual environment. Move it, then rerun setup."
  return 1
fi
if [ -e .venv ] && [ "$(.venv/bin/python --version 2>/dev/null)" != "$python_version" ]; then
  echo "Rebuilding .venv for $python_version"
  rm -rf ./.venv
fi
# .venv/bin/activate does not exist until the line below runs.
# shellcheck source=/dev/null
"$python_bin" -m venv ./.venv && source ./.venv/bin/activate || return 1
# Matches the Poetry version that wrote poetry.lock.
pip install --quiet 'poetry==2.5.3' || return 1
poetry install --no-root || return 1
if ! [ -f .env ]; then
  echo ".env file not found, copying sample.env to .env"
  cp sample.env .env
fi
echo "Setup complete. Make sure you edit the .env file with appropriate values."
