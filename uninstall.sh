#!/bin/zsh
# cpvpn'i kaldırır ve Check Point arayüzünü eski haline getirir.
# Kayıtlı ayar (~/.config/cpvpn) ve Keychain şifresi için: --purge
PREFIX="${PREFIX:-$HOME/.local/bin}"

"$PREFIX/cpvpn" uninstall-agent 2>/dev/null
"$PREFIX/cpvpn" gui on 2>/dev/null
sudo rm -f /etc/sudoers.d/cpvpn
rm -f "$PREFIX/cpvpn"

if [[ "${1:-}" == "--purge" ]]; then
  if [[ -f "$HOME/.config/cpvpn/config" ]]; then
    source "$HOME/.config/cpvpn/config"
    security delete-generic-password -s cpvpn -a "$VPN_USER" >/dev/null 2>&1
  fi
  rm -rf "$HOME/.config/cpvpn"
fi
echo "cpvpn kaldırıldı."
