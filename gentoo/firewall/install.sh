#!/usr/bin/env bash
# As root: firewall on now and at every boot. Run again after editing rules.nft.
# Off again: systemctl disable nftables-load && nft flush ruleset
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ "$(id -u)" = 0 ] || { echo "run this as root" >&2; exit 1; }
command -v nft >/dev/null || emerge --ask --noreplace net-firewall/nftables
command -v nft >/dev/null || { echo "nftables is not installed, nothing changed" >&2; exit 1; }

nft -c -f "$here/rules.nft"   # stops here if the rules have a mistake
save=/var/lib/nftables/rules-save
[ ! -s "$save" ] || cmp -s "$here/rules.nft" "$save" || cp -a --backup=numbered "$save" "$save.orig"
install -Dm 600 "$here/rules.nft" "$save"

# LLMNR: old Windows name lookup, lets others on the network answer for any name
install -d -m 755 /etc/systemd/resolved.conf.d
printf '[Resolve]\nLLMNR=no\n' > /etc/systemd/resolved.conf.d/no-llmnr.conf
systemctl restart systemd-resolved

systemctl enable nftables-load.service
systemctl restart nftables-load.service
nft list chain inet filter input
echo "Done. The firewall is on."
