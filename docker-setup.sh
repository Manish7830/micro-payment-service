#!/usr/bin/env bash

set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run this script with sudo:"
  echo "sudo ./docker-setup.sh"
  exit 1
fi

echo "Updating package index..."
apt-get update -y

echo "Installing required packages..."
apt-get install -y ca-certificates curl gnupg

install -m 0755 -d /etc/apt/keyrings

echo "Adding Docker repository key..."
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  -o /etc/apt/keyrings/docker.asc

chmod a+r /etc/apt/keyrings/docker.asc

echo "Adding Docker repository..."
. /etc/os-release

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu ${VERSION_CODENAME} stable" \
  > /etc/apt/sources.list.d/docker.list

apt-get update -y

echo "Installing Docker Engine and Compose plugin..."
apt-get install -y \
  docker-ce \
  docker-ce-cli \
  containerd.io \
  docker-buildx-plugin \
  docker-compose-plugin

systemctl enable --now docker

TARGET_USER="${SUDO_USER:-$USER}"
usermod -aG docker "${TARGET_USER}"

echo
docker --version
docker compose version
echo
echo "Docker installation completed."
echo "Log out and log back in, or run: newgrp docker"