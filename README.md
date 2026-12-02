# NOVABOX — installation

> ⚠️ **Machine volontairement vulnérable.** À utiliser **uniquement** sur un réseau isolé
> (host-only) et dans un cadre **autorisé** (cours, lab personnel). Ne jamais l'exposer à
> Internet. Exploiter un système sans autorisation est illégal.

## Prérequis

- **VirtualBox** ([lien](https://www.virtualbox.org/)) **ou VMware** (Workstation / Fusion / Player)
- [Vagrant](https://www.vagrantup.com/)
- ~1 Go de RAM libre

> Sur **VirtualBox**, suivez les étapes ci-dessous (voie Vagrant, gratuite).
> Sur **VMware**, allez directement à la section [« Installation sur VMware »](#installation-sur-vmware).

## Étapes d'installation (VirtualBox)

1. **Cloner le dépôt**
   ```bash
   git clone https://github.com/elfayafi/novabox-lab.git
   ```
2. **Entrer dans le dossier**
   ```bash
   cd novabox-lab
   ```
3. **Construire et démarrer la VM**
   ```bash
   vagrant up
   ```
   (Au premier lancement, le téléchargement de l'image Ubuntu et l'installation prennent
   quelques minutes.)

4. **La cible est prête** sur l'adresse host-only **`192.168.56.120`**.

## Installation sur VMware

La box Vagrant par défaut n'existe pas pour VMware, et le plugin Vagrant VMware
est **payant**. Choisissez l'une des deux voies :

### Voie A — construction manuelle (gratuite, recommandée)

1. Créez une VM **Ubuntu Server 20.04** dans VMware (1 Go de RAM, 1 CPU).
2. Carte réseau en **Host-only** (réseau isolé, sans accès à l'école/Internet).
   Gardez temporairement une carte NAT le temps de l'installation des paquets.
3. Copiez le fichier `provision.sh` de ce dépôt dans la VM, puis lancez-le en root :
   ```bash
   sudo bash provision.sh
   ```
4. Notez l'adresse **host-only** de la VM (`ip a`) — c'est elle que vous scannez.
   Après l'install, vous pouvez **retirer la carte NAT** pour l'isoler totalement.

### Voie B — Vagrant + plugin VMware (payant)

Si vous possédez le plugin HashiCorp :
```bash
vagrant plugin install vagrant-vmware-desktop     # plugin payant
# + VMware Utility : https://developer.hashicorp.com/vagrant/install/vmware
git clone https://github.com/elfayafi/novabox-lab.git
cd novabox-lab
vagrant up --provider=vmware_desktop
```
La cible est accessible sur **`192.168.56.120`** (host-only).

## Vérifier que ça marche

```bash
ping -c1 192.168.56.120
nmap -sV 192.168.56.120     # doit montrer 22 (ssh) et 80 (http)
```
(Sur VMware en voie A, remplacez `192.168.56.120` par l'IP host-only de votre VM.)

## Éteindre / supprimer

```bash
vagrant halt         # éteindre la VM
vagrant destroy -f   # supprimer la VM
```

---
Licence MIT — fourni à des fins éducatives, sans garantie.
