#!/bin/bash
# Draait alleen op de control-VM: Ansible installeren en een SSH-sleutel maken.
set -euo pipefail

echo ">> Ansible en git installeren"
if ! dnf -y -q install ansible-core git; then
  dnf -y -q install oracle-epel-release-el8
  dnf -y -q install ansible git
fi

echo ">> SSH-sleutel voor Ansible maken"
sudo -u vagrant bash -c '[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -q -t ed25519 -N "" -f ~/.ssh/id_ed25519'
mkdir -p /vagrant/.dglab
cp /home/vagrant/.ssh/id_ed25519.pub /vagrant/.dglab/control.pub

cat > /home/vagrant/.ssh/config <<'EOF'
Host primary standby *.dglab.local 192.168.56.*
  StrictHostKeyChecking accept-new
EOF
chown vagrant:vagrant /home/vagrant/.ssh/config
chmod 600 /home/vagrant/.ssh/config

echo ">> Ansible-map koppelen"
ln -sfn /vagrant/ansible /home/vagrant/ansible
grep -q ANSIBLE_CONFIG /home/vagrant/.bashrc || \
  echo 'export ANSIBLE_CONFIG=/vagrant/ansible/ansible.cfg' >> /home/vagrant/.bashrc

echo ">> Control-VM klaar"
