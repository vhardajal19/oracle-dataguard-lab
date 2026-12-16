# DG-lab: Oracle Data Guard 19c met Vagrant en Ansible

Drie Oracle Linux 8-VMs in VirtualBox, gebouwd met één commando:

| VM      | IP-adres       | Geheugen | Rol                                    |
|---------|----------------|----------|----------------------------------------|
| control | 192.168.56.10  | 1,5 GB   | Ansible-controller, later FSFO-observer |
| primary | 192.168.56.11  | 6 GB     | Primaire database                       |
| standby | 192.168.56.12  | 6 GB     | Physical standby                        |

De VMs zijn bewust kaal. Alles wat met Oracle te maken heeft, bouw je zelf met Ansible-playbooks in `ansible/`.

## 1. Eenmalig installeren op je laptop (Windows)

1. **VirtualBox** (7.x): https://www.virtualbox.org/wiki/Downloads
2. **Vagrant**: https://developer.hashicorp.com/vagrant/install
3. **Git for Windows**: https://git-scm.com/download/win

Controleer in **Taakbeheer → Prestaties → CPU** dat er "Virtualisatie: Ingeschakeld" staat.

## 2. Geheugen aanpassen aan je laptop

Open `Vagrantfile` en pas `mem:` aan (in MB):

| RAM laptop | primary / standby | control |
|------------|-------------------|---------|
| 16 GB      | 4096              | 1024    |
| 24 GB      | 6144              | 1536    |
| 32 GB+     | 8192              | 2048    |

Reken op ongeveer **100 GB vrije schijfruimte**.

## 3. Bouwen

Open PowerShell in deze map en voer uit:

```powershell
vagrant up
```

De eerste keer duurt dit een tijdje, omdat Vagrant het Oracle Linux 8-image downloadt. Daarna:

```powershell
vagrant ssh control
```

En test in de control-VM of Ansible beide databaseservers kan bereiken:

```bash
ansible dbservers -m ping
ansible-playbook ~/ansible/00-prereqs.yml
```

Zie je twee keer `SUCCESS` en daarna een playbook zonder fouten? Dan staat je lab klaar.

## 4. Handige commando's

| Commando                         | Wat het doet                                       |
|----------------------------------|----------------------------------------------------|
| `vagrant status`                 | Laat zien welke VMs draaien                         |
| `vagrant halt`                   | Alle VMs netjes uitzetten                           |
| `vagrant up`                     | Alle VMs weer starten                               |
| `vagrant ssh primary`            | Inloggen op een VM                                  |
| `vagrant snapshot save basis`    | Snapshot maken (doe dit vóór elke failover-oefening) |
| `vagrant snapshot restore basis` | Terug naar de snapshot                              |
| `vagrant destroy -f`             | Alles weggooien en opnieuw beginnen                 |

## 5. Volgende stappen (fase 2)

1. Download Oracle Database 19c (`LINUX.X64_193000_db_home.zip`) van oracle.com met je eigen Oracle-account en zet het in `software/`. In de VMs staat het dan in `/vagrant/software`.
2. Schrijf de volgende playbooks:
   - `01-install-software.yml`: Oracle-software installeren op beide servers
   - `02-create-primary.yml`: database aanmaken op primary (archivelog, force logging, standby redo logs)
   - `03-create-standby.yml`: standby maken met RMAN `DUPLICATE ... FOR STANDBY FROM ACTIVE DATABASE`
   - `04-broker.yml`: Data Guard Broker instellen met DGMGRL
3. Houd per oefening bij welke commando's je gebruikte en wat je zag (switchover, failover, reinstate, FSFO, Active Data Guard, standby opnieuw opbouwen).

> **Let op bij 19c op Oracle Linux 8:** de basisversie 19.3 kent OL8 niet goed. Zet `export CV_ASSUME_DISTID=OEL7.8` vóór `runInstaller`, of installeer meteen met een recente Release Update.

## Problemen oplossen

- **VMs starten niet of zijn heel traag:** Hyper-V, WSL2 of "Memory integrity" in Windows kan VirtualBox hinderen. Vaak helpt het om Hyper-V uit te zetten.
- **`/bin/bash^M: bad interpreter`:** de `.sh`-bestanden hebben Windows-regeleindes gekregen. Sla ze op met LF-regeleindes (in VS Code rechtsonder `CRLF` → `LF`).
- **`ansible dbservers -m ping` geeft "Permission denied":** draai `vagrant provision primary standby` vanuit PowerShell.
- **Fout over gedeelde map (`vboxsf`):** installeer de Vagrant-plugin `vagrant plugin install vagrant-vbguest` en probeer opnieuw.
