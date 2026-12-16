# -*- mode: ruby -*-
# vi: set ft=ruby :
#
# DG-lab: drie Oracle Linux 8-VMs voor een Oracle Data Guard 19c-lab
#   control  - Ansible-controller (en later de FSFO-observer)
#   primary  - primaire database
#   standby  - physical standby
#
# Pas het geheugen hieronder aan je laptop aan (zie README.md).

BOX     = "oraclelinux/8"
BOX_URL = "https://oracle.github.io/vagrant-projects/boxes/oraclelinux/8.json"

VMS = [
  { name: "control", ip: "192.168.56.10", mem: 2048, cpus: 1, role: "control" },
  { name: "primary", ip: "192.168.56.11", mem: 8192, cpus: 2, role: "db" },
  { name: "standby", ip: "192.168.56.12", mem: 8192, cpus: 2, role: "db" },
]

Vagrant.configure("2") do |config|
  config.vm.box              = BOX
  config.vm.box_url          = BOX_URL
  config.vm.box_check_update = false

  hosts = VMS.map { |v| "#{v[:ip]} #{v[:name]}.dglab.local #{v[:name]}" }.join("\n")

  # De VMs worden in deze volgorde gebouwd: control eerst, want die maakt de SSH-sleutel.
  VMS.each do |vm|
    config.vm.define vm[:name] do |node|
      node.vm.hostname = "#{vm[:name]}.dglab.local"
      node.vm.network "private_network", ip: vm[:ip]

      node.vm.provider "virtualbox" do |vb|
        vb.name   = "dglab-#{vm[:name]}"
        vb.memory = vm[:mem]
        vb.cpus   = vm[:cpus]
      end

      node.vm.provision "shell", path: "scripts/common.sh", env: { "DGLAB_HOSTS" => hosts }
      node.vm.provision "shell", path: "scripts/#{vm[:role]}.sh"
    end
  end
end
