#!/usr/bin/env bash
set -euo pipefail
# Keepalived executes this locally on each peer. A nonzero exit means the
# local proxy is not serving and this peer must not own the VIP.
systemctl is-active --quiet haproxy
ss -H -lnt 'sport = :7443' | grep -q LISTEN
