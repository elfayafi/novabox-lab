# WEBSRV — installation (2ᵉ VM)

> ⚠️ **Machine volontairement vulnérable.** À utiliser **uniquement** sur un réseau isolé
> (host-only) et dans un cadre **autorisé** (cours, lab personnel). Ne jamais l'exposer à
> Internet. Exploiter un système sans autorisation est illégal.

Deuxième cible du lab : un petit serveur web. **Objectif** — obtenir un shell **Meterpreter**
sur la machine avec Metasploit, puis récupérer les flags (`NEXA{...}`), jusqu'à **root**.
La méthode d'exploitation fait partie de l'exercice : elle n'est pas donnée ici.

## Prérequis

- **VirtualBox** ([lien](https://www.virtualbox.org/)) **ou VMware** (Workstation / Fusion / Player)
- [Vagrant](https://www.vagrantup.com/)
- ~1 Go de RAM libre

## Étapes d'installation (VirtualBox)

1. **Cloner le dépôt** (si pas déjà fait)
   ```bash
   git clone https://github.com/elfayafi/novabox-lab.git
   ```
2. **Entrer dans le dossier de cette VM**
   ```bash
   cd novabox-lab/websrv
   ```
3. **Choisir ton adresse** (dans le sous-réseau host-only de ta Kali)
   Sur **Kali** :
   ```bash
   hostname -I      # ex. 192.168.56.10  ->  sous-réseau 192.168.56.0/24
   ```
   Prends une IP libre du **même /24** (par défaut `192.168.56.121`). Pour une autre :
   ```bash
   WEBSRV_IP=192.168.X.121 vagrant up
   ```
   (ou édite la ligne `WEBSRV_IP = ...` en haut du `Vagrantfile`).
4. **Construire et démarrer la VM**
   ```bash
   vagrant up
   ```
5. **La cible est prête** sur l'adresse host-only choisie (par défaut **`192.168.56.121`**).

## Installation sur VMware

Le plugin Vagrant VMware est **payant**. Deux voies :

- **Voie A — manuelle (gratuite, recommandée)** : créer une VM **Ubuntu Server 20.04**
  (1 Go RAM), réseau **host-only**, copier `provision.sh` dans la VM puis :
  ```bash
  sudo bash provision.sh
  ```
  (garder une carte NAT le temps de l'install, puis la retirer pour isoler).
- **Voie B — plugin payant** : `vagrant up --provider=vmware_desktop`.

## Vérifier que ça marche

```bash
ping -c1 192.168.56.121
nmap -sV 192.168.56.121     # doit montrer 80 (http)
```
(Sur VMware voie A, remplacez par l'IP host-only relevée avec `ip a`.)

## Éteindre / supprimer

```bash
vagrant halt         # éteindre
vagrant destroy -f   # supprimer
```

---
Licence MIT — fourni à des fins éducatives, sans garantie.
