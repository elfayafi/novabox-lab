#!/usr/bin/env bash
# =====================================================================
#  NOVABOX — construction d'une VM vulnérable pour le CTF du TP12 (NEXA)
#  USAGE PÉDAGOGIQUE EN LABORATOIRE ISOLÉ ET AUTORISÉ UNIQUEMENT.
#  Machine volontairement vulnérable : ne jamais l'exposer à Internet
#  ni au réseau de l'école.
#
#  Lancé automatiquement par Vagrant, ou manuellement en root sur une
#  Ubuntu 20.04 neuve :   sudo bash provision.sh
# =====================================================================
set -euo pipefail
# --- Install 100% non-interactive (aucun prompt ne doit bloquer l'etudiant) ---
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a        # redemarre les services sans poser de question
export NEEDRESTART_SUSPEND=1     # desactive l'ecran violet "services a redemarrer"
APT_OPTS='-y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold'

# ---- Flags & mots de passe : AUCUNE valeur en clair dans ce dépôt ----
# Ils sont GÉNÉRÉS ALÉATOIREMENT à chaque build (uniques par machine). Le formateur
# les récupère ensuite dans /root/NOVABOX-FLAGS.txt (lisible root seulement).
# Pour fixer tes propres valeurs :  FLAG1="NEXA{...}" JDUPONT_PASS="..." vagrant up
rnd() { printf '%s' "$RANDOM$RANDOM$(date +%s%N)" | md5sum | cut -c1-10; }
FLAG1="${FLAG1:-NEXA{$(rnd)}}"   # étape 1 : recon web
FLAG2="${FLAG2:-NEXA{$(rnd)}}"   # étape 2 : énumération / répertoire caché
FLAG3="${FLAG3:-NEXA{$(rnd)}}"   # étape 3 : premier accès SSH
FLAG4="${FLAG4:-NEXA{$(rnd)}}"   # étape 4 : mouvement latéral
FLAG5="${FLAG5:-NEXA{$(rnd)}}"   # étape 5 : élévation root
JDUPONT_PASS="${JDUPONT_PASS:-$(rnd)$(rnd)}"
SVC_PASS="${SVC_PASS:-$(rnd)$(rnd)}"

echo "[*] 1/7 Paquets..."
apt-get update -y
apt-get install $APT_OPTS apache2 php libapache2-mod-php openssh-server sudo

echo "[*] 2/7 Site web + flag1 (dans un commentaire HTML)..."
rm -f /var/www/html/index.html
cat > /var/www/html/index.php <<PHP
<!doctype html>
<html lang="fr"><head><meta charset="utf-8"><title>NovaCorp — Intranet</title></head>
<body>
<h1>NovaCorp</h1>
<p>Portail interne de NovaCorp. Accès réservé au personnel.</p>
<p>Service en maintenance — merci de contacter l'équipe IT.</p>
<!-- DEV NOTE: une ancienne sauvegarde de dev n'a jamais été nettoyée sur ce serveur. A SUPPRIMER. -->
<!-- ${FLAG1} -->
</body></html>
PHP

# robots.txt : fausse piste (le /backup n'est PAS annoncé, il faut l'énumérer)
cat > /var/www/html/robots.txt <<'ROB'
User-agent: *
Disallow: /admin/
ROB

echo "[*] 3/7 Répertoire caché /backup (flag2 + fuite de creds)..."
mkdir -p /var/www/html/backup
# Sauvegarde oubliée : fuite du mot de passe SSH de jdupont
cat > /var/www/html/backup/config.php.bak <<CFG
<?php
// NovaCorp — configuration héritée (NE PAS DÉPLOYER)
\$DB_HOST = "localhost";
\$DB_NAME = "novacorp";
\$DB_USER = "nc_app";
\$DB_PASS = "app_db_old_pw";
// Compte d'intervention SSH (migration vers clé SSH à faire)
\$SSH_USER = "jdupont";
\$SSH_PASS = "${JDUPONT_PASS}";
CFG
echo "${FLAG2}" > /var/www/html/backup/flag.txt

# Lister le contenu de /backup une fois le dossier trouvé (indexing)
cat > /etc/apache2/conf-available/novabox.conf <<'CONF'
<Directory /var/www/html/backup>
    Options +Indexes
    AllowOverride None
    Require all granted
</Directory>
CONF
a2enconf novabox >/dev/null 2>&1 || true

echo "[*] 4/7 Comptes utilisateurs..."
id -u jdupont >/dev/null 2>&1 || useradd -m -s /bin/bash jdupont
echo "jdupont:${JDUPONT_PASS}" | chpasswd
id -u svc >/dev/null 2>&1 || useradd -m -s /bin/bash svc
echo "svc:${SVC_PASS}" | chpasswd

# flag3 : home de jdupont (lisible seulement après connexion SSH)
echo "${FLAG3}" > /home/jdupont/user.txt
chown jdupont:jdupont /home/jdupont/user.txt
chmod 600 /home/jdupont/user.txt

echo "[*] 5/7 Mouvement latéral : script de déploiement lisible par jdupont..."
# /opt/app/run.sh : lisible par le GROUPE jdupont (640), fuite du mdp de svc
mkdir -p /opt/app
cat > /opt/app/run.sh <<RUN
#!/bin/bash
# Script de déploiement NovaCorp (compte de service)
# TODO: sortir ce mot de passe du script (compte svc)
SVC_USER="svc"
SVC_PASS="${SVC_PASS}"
echo "Déploiement lancé par \$SVC_USER"
RUN
chown root:jdupont /opt/app/run.sh
chmod 640 /opt/app/run.sh

# flag4 : home de svc (lisible seulement après bascule sur svc)
echo "${FLAG4}" > /home/svc/user2.txt
chown svc:svc /home/svc/user2.txt
chmod 600 /home/svc/user2.txt

echo "[*] 6/7 Élévation : sudo NOPASSWD sur find pour svc (GTFOBins)..."
echo 'svc ALL=(root) NOPASSWD: /usr/bin/find' > /etc/sudoers.d/novabox-svc
chmod 440 /etc/sudoers.d/novabox-svc
visudo -cf /etc/sudoers.d/novabox-svc   # valide la syntaxe, échoue le build si erreur

# flag5 : /root (lisible seulement en root)
echo "${FLAG5}" > /root/root.txt
chmod 600 /root/root.txt
chown root:root /root/root.txt

echo "[*] 7/7 SSH par mot de passe + redémarrage des services..."
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
if ls /etc/ssh/sshd_config.d/*.conf >/dev/null 2>&1; then
  sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config.d/*.conf
fi
systemctl enable apache2 >/dev/null 2>&1 || true
systemctl restart apache2
systemctl restart ssh

# Récapitulatif confidentiel des valeurs de CETTE build (root seulement)
cat > /root/NOVABOX-FLAGS.txt <<EOF
NOVABOX — valeurs générées pour cette machine (CONFIDENTIEL — formateur)
flag1 (recon web)      : ${FLAG1}
flag2 (/backup)        : ${FLAG2}
flag3 (SSH jdupont)    : ${FLAG3}
flag4 (svc)            : ${FLAG4}
flag5 (root)           : ${FLAG5}
identifiant jdupont    : ${JDUPONT_PASS}
identifiant svc        : ${SVC_PASS}
EOF
chmod 600 /root/NOVABOX-FLAGS.txt

echo
echo "====================================================================="
echo " NOVABOX est prête. Chaîne : recon -> /backup -> SSH(jdupont)"
echo "                    -> svc -> sudo find -> root"
echo " Flags et identifiants GÉNÉRÉS ALÉATOIREMENT (absents du dépôt)."
echo " Récupère-les (root uniquement) :  sudo cat /root/NOVABOX-FLAGS.txt"
echo "   depuis l'hôte :  vagrant ssh -c 'sudo cat /root/NOVABOX-FLAGS.txt'"
echo "====================================================================="
