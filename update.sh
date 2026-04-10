#!/usr/bin/env bash

check_bash_version() {
  if [ "${BASH_VERSINFO[0]}" -lt 4 ]; then
    echo "Error: bash 4+ required (you have ${BASH_VERSION})."
    echo "  macOS: brew install bash"
    echo "  Others: install bash via your package manager"
    exit 1
  fi
}

detect_os() {
  if [ -f /etc/os-release ]; then
    ID=$(awk -F= '/^ID=/{gsub(/"/, "", $2); print $2}' /etc/os-release)
    case "$ID" in
    cachyos) echo "cachyos" ;;
    esac
  elif [ "$(uname)" = "Darwin" ]; then
    echo "macos"
  else
    echo "unknown"
  fi
}

init() {
  OS=$(detect_os)
}

update_packages() {
  echo -ne "Updating packages..."
  case "$OS" in
  macos)
    if ! command -v brew >/dev/null 2>&1; then
      echo "Homebrew not installed"
      exit 1
    else
      sudo softwareupdate --install --all
      brew update
      brew upgrade
    fi
    ;;
  cachyos)
    echo ""
    # Install paru (AUR helper) if not present
    if ! command -v paru >/dev/null 2>&1; then
      echo "paru not installed"
      exit 1
    else
      paru -Syu
    fi
    ;;
  *)
    echo -ne "skipping (unsupported OS)"
    ;;
  esac
  echo ""
}

main() {
  update_packages
}

check_bash_version
init
main "$@"
