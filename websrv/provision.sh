#!/usr/bin/env bash
# =====================================================================
#  WEBSRV — VM vulnerable n2 (NEXA) : faille d'UPLOAD PHP -> shell
#  Scenario Metasploit : msfvenom (php/meterpreter) -> upload -> multi/handler
#  USAGE PEDAGOGIQUE EN LABORATOIRE ISOLE ET AUTORISE UNIQUEMENT.
#  Machine volontairement vulnerable : ne jamais l'exposer a Internet.
#
#  Lance par Vagrant, ou a la main en root sur une Ubuntu 20.04 neuve :
#     sudo bash provision.sh
# =====================================================================
set -euo pipefail
# --- Install 100% non-interactive (aucun prompt ne doit bloquer l'etudiant) ---
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a
export NEEDRESTART_SUSPEND=1
APT_OPTS='-y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold'

# ---- Flags & mots de passe : AUCUNE valeur en clair dans ce depot ----
# Generes ALEATOIREMENT a chaque build. Le formateur les recupere ensuite
# dans /root/WEBSRV-FLAGS.txt (lisible root seulement).
rnd() { printf '%s' "$RANDOM$RANDOM$(date +%s%N)" | md5sum | cut -c1-10; }
FLAG1="${FLAG1:-NEXA{$(rnd)}}"   # recon web (commentaire HTML)
FLAG2="${FLAG2:-NEXA{$(rnd)}}"   # apres shell www-data (via upload)
FLAG3="${FLAG3:-NEXA{$(rnd)}}"   # apres privesc root

echo "[*] 1/5 Paquets..."
apt-get update -y
apt-get install $APT_OPTS apache2 php libapache2-mod-php sudo

echo "[*] 2/5 Site web + flag1 (commentaire HTML)..."
rm -f /var/www/html/index.html
cat > /var/www/html/index.php <<PHP
<!doctype html>
<html lang="fr"><head><meta charset="utf-8"><title>NovaShare — partage interne</title></head>
<body>
<h1>NovaShare</h1>
<p>Plateforme interne de partage de fichiers de NovaCorp.</p>
<p>Besoin de deposer un document ? Utilisez notre <a href="upload.php">espace de depot</a>.</p>
<!-- DEV NOTE: l'espace de depot accepte tout type de fichier, a corriger avant la mise en prod. -->
<!-- ${FLAG1} -->
</body></html>
PHP

echo "[*] 3/5 Page d'upload VOLONTAIREMENT non securisee (aucun filtrage)..."
mkdir -p /var/www/html/uploads
chown www-data:www-data /var/www/html/uploads
chmod 775 /var/www/html/uploads
cat > /var/www/html/upload.php <<'PHP'
<!doctype html>
<html lang="fr"><head><meta charset="utf-8"><title>NovaShare — depot</title></head>
<body>
<h1>Depot de fichier</h1>
<?php
// VULNERABLE : aucune verification de type / d'extension (upload arbitraire).
$dir = __DIR__ . '/uploads/';
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_FILES['file']) && $_FILES['file']['error'] === 0) {
    $name = basename($_FILES['file']['name']);
    if (move_uploaded_file($_FILES['file']['tmp_name'], $dir . $name)) {
        echo "<p>Fichier recu : <a href=\"uploads/" . htmlspecialchars($name) . "\">uploads/" . htmlspecialchars($name) . "</a></p>";
    } else {
        echo "<p>Echec de l'enregistrement.</p>";
    }
}
?>
<form method="post" enctype="multipart/form-data">
  <input type="file" name="file" required>
  <button type="submit">Envoyer</button>
</form>
</body></html>
PHP

# Listing du dossier uploads (pour que l'etudiant retrouve son fichier)
cat > /etc/apache2/conf-available/websrv.conf <<'CONF'
<Directory /var/www/html/uploads>
    Options +Indexes
    AllowOverride None
    Require all granted
</Directory>
CONF
a2enconf websrv >/dev/null 2>&1 || true

echo "[*] 4/5 Flags post-exploitation + privesc (GTFOBins sudo php)..."
# flag2 : HORS docroot -> accessible seulement avec un shell www-data, pas via le web
echo "${FLAG2}" > /var/www/flag_www.txt
chown www-data:www-data /var/www/flag_www.txt
chmod 644 /var/www/flag_www.txt

# Privesc : www-data peut lancer php en root sans mot de passe (abus GTFOBins)
echo 'www-data ALL=(root) NOPASSWD: /usr/bin/php' > /etc/sudoers.d/websrv
chmod 440 /etc/sudoers.d/websrv
visudo -cf /etc/sudoers.d/websrv   # valide la syntaxe, echoue le build si erreur

# flag3 : /root, lisible seulement en root
echo "${FLAG3}" > /root/root.txt
chmod 600 /root/root.txt
chown root:root /root/root.txt

echo "[*] 5/5 Redemarrage des services..."
systemctl enable apache2 >/dev/null 2>&1 || true
systemctl restart apache2

# Recapitulatif confidentiel (root seulement)
cat > /root/WEBSRV-FLAGS.txt <<EOF
WEBSRV — valeurs generees pour cette machine (CONFIDENTIEL — formateur)
flag1 (recon web)         : ${FLAG1}
flag2 (shell www-data)    : ${FLAG2}
flag3 (root)              : ${FLAG3}
EOF
chmod 600 /root/WEBSRV-FLAGS.txt

echo
echo "====================================================================="
echo " WEBSRV est prete."
echo " Chaine : upload.php (upload arbitraire) -> payload php/meterpreter"
echo "          -> multi/handler -> www-data -> sudo php -> root"
echo " Flags GENERES ALEATOIREMENT (absents du depot)."
echo " Recupere-les (root uniquement) :  sudo cat /root/WEBSRV-FLAGS.txt"
echo "   depuis l'hote :  vagrant ssh -c 'sudo cat /root/WEBSRV-FLAGS.txt'"
echo "====================================================================="
