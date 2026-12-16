#!/bin/bash
# Draait op alle drie de VMs.
set -euo pipefail

echo ">> /etc/hosts bijwerken"
# Vagrant zet de hostnaam op 127.0.x.1; dat breekt later de Oracle-listener.
sed -i "/^127\..*$(hostname -s)/d" /etc/hosts
sed -i '/dglab\.local/d' /etc/hosts
echo "${DGLAB_HOSTS}" >> /etc/hosts

echo ">> Tijdzone en basispakketten"
timedatectl set-timezone Europe/Amsterdam
dnf -y -q install chrony vim-enhanced unzip tar bash-completion
systemctl enable --now chronyd

echo ">> Klaar: $(hostname)"
