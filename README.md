# NOVABOX — installation

> ⚠️ **Machine volontairement vulnérable.** À utiliser **uniquement** sur un réseau isolé
> (host-only) et dans un cadre **autorisé** (cours, lab personnel). Ne jamais l'exposer à
> Internet. Exploiter un système sans autorisation est illégal.

## Prérequis

- [VirtualBox](https://www.virtualbox.org/)
- [Vagrant](https://www.vagrantup.com/)
- ~1 Go de RAM libre

## Étapes d'installation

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

## Vérifier que ça marche

```bash
ping -c1 192.168.56.120
nmap -sV 192.168.56.120     # doit montrer 22 (ssh) et 80 (http)
```

## Éteindre / supprimer

```bash
vagrant halt         # éteindre la VM
vagrant destroy -f   # supprimer la VM
```

---
Licence MIT — fourni à des fins éducatives, sans garantie.
