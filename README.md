# NOVABOX — cible de CTF auto-construite

> ### ⚠️ Machine volontairement vulnérable
> NOVABOX se construit **volontairement vulnérable** pour l'entraînement à la sécurité
> offensive/défensive. **Ne l'exposez jamais à Internet ni à un réseau de production.**
> À utiliser **uniquement** sur un réseau isolé (host-only), dans un cadre **autorisé**
> (cours, lab personnel). Exploiter un système sans autorisation est illégal.

Kit « infrastructure-as-code » : à partir d'une Ubuntu 20.04 propre, un script de provisioning
construit automatiquement une cible de type *boot-to-root* avec une chaîne d'attaque en plusieurs
étapes et des *flags* au format `NEXA{...}`.

L'intérêt par rapport à une box toute faite : **vous la construisez vous-même**, donc son chemin
n'existe dans aucun *walkthrough* en ligne, et vous pouvez changer les flags et les mots de passe.

## Prérequis

- [VirtualBox](https://www.virtualbox.org/)
- [Vagrant](https://www.vagrantup.com/)
- ~1 Go de RAM libre

## Construire la cible

```bash
git clone https://github.com/elfayafi/novabox-lab.git
cd novabox-lab
vagrant up
```

- **IP de la cible (host-only) : `192.168.56.120`** — l'adresse que l'attaquant scanne.
  Pour la changer : `NOVABOX_IP=192.168.56.130 vagrant up` (ou éditez le `Vagrantfile`).
- Nom affiché dans VirtualBox : **NOVABOX**.

### Isolement complet (recommandé)
Vagrant ajoute une carte NAT (sortie Internet) nécessaire à l'installation. **Après le build**,
pour une isolation totale : VirtualBox → NOVABOX → Réseau → **désactiver la Carte 1 (NAT)**.
La cible n'est alors joignable que par le host-only `192.168.56.120`.

## Vérifier (1 min)

```bash
nmap -sV 192.168.56.120        # 22 (ssh) et 80 (http)
curl -s http://192.168.56.120/ # page NovaCorp
```

## Flags et mots de passe

**Aucune valeur n'est en clair dans ce dépôt.** Les flags (`NEXA{...}`) et les mots de passe sont
**générés aléatoirement à chaque build**, donc différents sur chaque machine. L'administrateur de
la cible les récupère ensuite **sur la VM uniquement** (lecture root) :

```bash
vagrant ssh -c 'sudo cat /root/NOVABOX-FLAGS.txt'
```

Pour fixer vos propres valeurs plutôt que l'aléatoire :

```bash
FLAG1="NEXA{...}" FLAG5="NEXA{...}" JDUPONT_PASS="..." vagrant up
# déjà construite ?  vagrant provision
```

## Réinitialiser entre deux sessions

```bash
vagrant snapshot save clean      # fige l'état propre après le build
vagrant snapshot restore clean   # remet à zéro
# ou :  vagrant destroy -f && vagrant up
```

## Build sans Vagrant

1. VM **Ubuntu Server 20.04**, carte **host-only**.
2. Copier `provision.sh` dans la VM.
3. `sudo bash provision.sh`

---

> **Note pédagogique.** Ce dépôt sert à *construire* la cible. Le défi consiste à **attaquer la VM
> en marche** (par son IP), pas à lire ce code source. La solution et les flags ne sont pas inclus
> dans ce dépôt. Pour un challenge noté, ne distribuez aux participants que l'**adresse IP** de la
> cible — pas ce dépôt.

## Licence

MIT — voir [LICENSE](LICENSE). Fourni **à des fins éducatives**, sans aucune garantie.
