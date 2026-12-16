#!/bin/bash
# Draait op primary en standby. Bewust kaal: alles wat met Oracle te maken heeft
# doe je zelf met Ansible (zie ansible/00-prereqs.yml).
set -euo pipefail

echo ">> SSH-sleutel van control toevoegen"
KEY_FILE=/vagrant/.dglab/control.pub
AUTH=/home/vagrant/.ssh/authorized_keys
install -d -m 700 -o vagrant -g vagrant /home/vagrant/.ssh
touch "$AUTH"
if [ -f "$KEY_FILE" ]; then
  grep -qxF "$(cat "$KEY_FILE")" "$AUTH" || cat "$KEY_FILE" >> "$AUTH"
else
  echo "!! $KEY_FILE niet gevonden. Bouw eerst control: vagrant up control, daarna vagrant provision $(hostname -s)"
fi
chown vagrant:vagrant "$AUTH"
chmod 600 "$AUTH"

echo ">> $(hostname) klaar"
