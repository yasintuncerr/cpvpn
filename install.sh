#!/bin/zsh
# cpvpn kurulumu:
#  1) cpvpn'i ~/.local/bin altına kurar
#  2) Check Point servisini şifresiz başlatabilmek için dar kapsamlı bir sudoers kuralı ekler
#  3) Check Point arayüzünün otomatik açılmasını kapatır (--keep-gui ile atlanır)
#  4) config varsa arka plan watch servisini kurar
set -e

REPO_DIR="${0:A:h}"
PREFIX="${PREFIX:-$HOME/.local/bin}"
SUDOERS_FILE="/etc/sudoers.d/cpvpn"
KEEP_GUI=0
[[ "${1:-}" == "--keep-gui" ]] && KEEP_GUI=1

[[ -x "/Library/Application Support/Checkpoint/Endpoint Connect/trac" ]] \
  || { echo "Check Point Endpoint Security VPN kurulu değil."; exit 1; }

echo "==> cpvpn -> $PREFIX/cpvpn"
mkdir -p "$PREFIX"
install -m 755 "$REPO_DIR/bin/cpvpn" "$PREFIX/cpvpn"
[[ ":$PATH:" == *":$PREFIX:"* ]] || echo "   UYARI: $PREFIX PATH içinde değil"

echo "==> sudoers kuralı: $SUDOERS_FILE (sudo şifresi istenecek)"
tmp="$(mktemp)"
sed "s/__USER__/$USER/g" "$REPO_DIR/sudoers/cpvpn" > "$tmp"
if sudo visudo -cf "$tmp" >/dev/null; then
  sudo install -m 440 -o root -g wheel "$tmp" "$SUDOERS_FILE"
else
  echo "   sudoers doğrulaması başarısız, atlandı"
fi
rm -f "$tmp"

if (( ! KEEP_GUI )); then
  echo "==> Check Point arayüzü otomatik açılışı kapatılıyor"
  "$PREFIX/cpvpn" gui off
fi

if [[ -f "$HOME/.config/cpvpn/config" ]]; then
  echo "==> watch servisi kuruluyor"
  "$PREFIX/cpvpn" install-agent
  "$PREFIX/cpvpn" connect || true
else
  echo
  echo "Sonraki adım:"
  echo "  cpvpn setup && cpvpn install-agent && cpvpn connect"
fi
echo "Tamam. Durum için: cpvpn status"
