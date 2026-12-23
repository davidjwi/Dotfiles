#!/usr/bin/env bash
# Limits outbound traffic to GitHub, package registries and model APIs.
# Runs at every container start; run it again with sudo if a site's IPs change.
#
# Projects can allow more hosts in devcontainer.json, then rebuild:
#   "containerEnv": { "FIREWALL_EXTRA_DOMAINS": "proxy.golang.org sum.golang.org" }
#
# Rules match IP addresses, so other sites on the same CDN addresses as an
# allowed host are reachable too.
set -euo pipefail

DOMAINS=(
  # Claude: API and login
  api.anthropic.com claude.ai platform.claude.com console.anthropic.com
  # Packages and tool versions
  registry.npmjs.org nodejs.org pypi.org files.pythonhosted.org
  mise.jdx.dev mise-versions.jdx.dev
  tuf-repo-cdn.sigstore.dev   # lets mise verify download signatures
  # VS Code server and extensions
  update.code.visualstudio.com vscode.download.prss.microsoft.com
  marketplace.visualstudio.com
)

# Read from PID 1 (owned by root), not our own environment, so a process in the
# container can't add hosts by setting the variable and re-running this script.
extra=$(tr '\0' '\n' < /proc/1/environ | sed -n 's/^FIREWALL_EXTRA_DOMAINS=//p')
read -ra EXTRA <<< "$extra"

lockdown() {  # fail closed: a broken setup must not leave the network open
  echo "ERROR: firewall setup failed; blocking outbound traffic" >&2
  iptables -P OUTPUT DROP; iptables -F OUTPUT
  ip6tables -P OUTPUT DROP; ip6tables -F OUTPUT
  exit 1
}
trap lockdown ERR

# Build the new allowlist beside the live one, then swap them.
ipset create -exist allowed hash:net
ipset create -exist allowed-new hash:net
ipset flush allowed-new

meta=$(curl -fsS --retry 3 --max-time 20 https://api.github.com/meta)
ranges=$(jq -er '(.web + .api + .git)[] | select(contains(":") | not)' <<< "$meta")
while read -r cidr; do ipset add -exist allowed-new "$cidr"; done <<< "$ranges"

for domain in "${DOMAINS[@]}" "${EXTRA[@]}"; do
  ips=$(getent ahostsv4 "$domain" | awk '{print $1}' | sort -u || true)
  [ -n "$ips" ] || { echo "WARNING: can't resolve $domain; it stays blocked" >&2; continue; }
  while read -r ip; do ipset add -exist allowed-new "$ip"; done <<< "$ips"
done

ipset swap allowed-new allowed
ipset destroy allowed-new

dns_rules=$(awk '$1 == "nameserver" && $2 !~ /:/ {
  print "-A OUTPUT -d " $2 " -p udp --dport 53 -j ACCEPT"
  print "-A OUTPUT -d " $2 " -p tcp --dport 53 -j ACCEPT" }' /etc/resolv.conf)
# Directly attached networks, so Compose services such as databases work.
local_rules=$(ip -4 route show scope link | awk '$1 ~ /\// {
  print "-A OUTPUT -d " $1 " -j ACCEPT"
  print "-A INPUT -s " $1 " -j ACCEPT" }')

# Replaces only the filter table; Docker's own DNS rules live in nat.
iptables-restore <<RULES
*filter
:INPUT DROP [0:0]
:FORWARD DROP [0:0]
:OUTPUT DROP [0:0]
-A INPUT -i lo -j ACCEPT
-A OUTPUT -o lo -j ACCEPT
-A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
-A OUTPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
$dns_rules
$local_rules
-A OUTPUT -m set --match-set allowed dst -j ACCEPT
-A OUTPUT -j REJECT --reject-with icmp-admin-prohibited
COMMIT
RULES

ip6tables-restore <<'RULES'
*filter
:INPUT DROP [0:0]
:FORWARD DROP [0:0]
:OUTPUT DROP [0:0]
-A INPUT -i lo -j ACCEPT
-A OUTPUT -o lo -j ACCEPT
-A OUTPUT -j REJECT
COMMIT
RULES

if curl -s --max-time 5 -o /dev/null https://example.com; then
  echo "example.com is reachable but should be blocked" >&2
  lockdown
fi
curl -fsS --max-time 10 -o /dev/null https://api.github.com/zen
echo "Firewall is on: $(ipset list allowed | grep -c '^[0-9]') allowed addresses and ranges"
