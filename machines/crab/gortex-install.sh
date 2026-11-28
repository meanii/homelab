#!/usr/bin/env bash
# Installs gortex (code-intelligence MCP server, github.com/zzet/gortex) for the
# current user: binary in ~/.local/bin, MCP server + skills for every detected
# coding agent (no hooks, telemetry off), daemon as a systemd user service.
# The release is checked against checksums.txt, whose cosign signature is
# verified with the cosign container image (cosign is not installed on crab).
# Run as anil, no sudo: bash gortex-install.sh   (GORTEX_VERSION=vX.Y.Z to pin)
set -euo pipefail
VERSION=${GORTEX_VERSION:-v0.64.11}
ASSET=gortex_linux_amd64.tar.gz
COSIGN=gcr.io/projectsigstore/cosign:v2.4.1

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
chmod 755 "$tmp"   # rootless Docker maps uids, the cosign container must read the files
gh release download "$VERSION" -R zzet/gortex -D "$tmp" \
  -p "$ASSET" -p checksums.txt -p checksums.txt.sig -p checksums.txt.pem
chmod 644 "$tmp"/*
docker run --rm -v "$tmp":/w:ro -w /w "$COSIGN" verify-blob \
  --certificate checksums.txt.pem --signature checksums.txt.sig \
  --certificate-identity-regexp 'https://github\.com/zzet/gortex/\.github/workflows/.+@refs/tags/v.+' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com checksums.txt
(cd "$tmp" && grep " $ASSET\$" checksums.txt | sha256sum -c -)
tar -xzf "$tmp/$ASSET" -C "$tmp" gortex
install -m 755 "$tmp/gortex" ~/.local/bin/gortex
gortex version

# User-level agent config: MCP server, skills, CLAUDE.md rule block. No hooks.
gortex install -y --no-hooks --no-telemetry

# The unit sends stdout/stderr to ~/.gortex/cache/, which gortex does not create;
# without it systemd fails with status 209/STDOUT.
mkdir -p ~/.gortex/cache
gortex daemon install-service
systemctl --user restart com.zzet.gortex.service
gortex daemon service-status
