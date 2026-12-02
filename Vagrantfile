# =====================================================================
#  NOVABOX — VM vulnérable du CTF (TP12) — NEXA
#  Construit automatiquement une cible volontairement vulnérable.
#  USAGE EN LABORATOIRE ISOLÉ ET AUTORISÉ UNIQUEMENT.
#
#  Build :   cd novabox && vagrant up
#  IP cible (host-only) : 192.168.56.120  (modifiable ci-dessous
#            ou via :  NOVABOX_IP=192.168.56.130 vagrant up )
# =====================================================================
# =====================================================================
#  >>> A ADAPTER PAR L'ETUDIANT : plage d'adresses host-only <<<
#  Mets une IP dans le MEME sous-reseau que ta Kali.
#    - sur Kali :  hostname -I   (ex. 192.168.56.10  ->  sous-reseau 192.168.56.0/24)
#    - choisis alors une IP libre du meme /24 pour la cible, ex. 192.168.56.120
#  Tu peux soit editer la ligne ci-dessous, soit la passer au lancement :
#    NOVABOX_IP=192.168.X.120 vagrant up
# =====================================================================
NOVABOX_IP = ENV.fetch("NOVABOX_IP", "192.168.56.120")

Vagrant.configure("2") do |config|
  config.vm.box      = "ubuntu/focal64"      # Ubuntu Server 20.04
  config.vm.hostname = "novabox"

  # Carte host-only : c'est par CETTE IP que les étudiants attaquent.
  config.vm.network "private_network", ip: NOVABOX_IP

  config.vm.provider "virtualbox" do |vb|
    vb.name   = "NOVABOX"        # nom neutre affiché dans VirtualBox
    vb.memory = 1024
    vb.cpus   = 1
    vb.gui    = false
  end

  # --- VMware Workstation / Fusion / Player -----------------------------
  # Nécessite le plugin PAYANT HashiCorp :  vagrant plugin install vagrant-vmware-desktop
  # (+ VMware Utility : https://developer.hashicorp.com/vagrant/install/vmware)
  # La box ubuntu/focal64 n'a pas d'image VMware -> on bascule sur bento/ubuntu-20.04
  # UNIQUEMENT pour ce provider (le chemin VirtualBox reste inchangé).
  # Pas de plugin payant ? Utilisez la construction MANUELLE décrite dans le README.
  config.vm.provider "vmware_desktop" do |v, override|
    override.vm.box = "bento/ubuntu-20.04"   # box compatible VMware
    v.vmx["displayName"] = "NOVABOX"         # nom neutre affiché dans VMware
    v.memory = 1024
    v.cpus   = 1
    v.gui    = false
  end

  # Construction de la cible vulnérable (identique quel que soit l'hyperviseur)
  config.vm.provision "shell", path: "provision.sh"

  # Pour changer les flags/mots de passe au build, décommentez et adaptez :
  # config.vm.provision "shell", path: "provision.sh", env: {
  #   "FLAG1" => "NEXA{...}", "FLAG2" => "NEXA{...}", "FLAG3" => "NEXA{...}",
  #   "FLAG4" => "NEXA{...}", "FLAG5" => "NEXA{...}",
  #   "JDUPONT_PASS" => "....", "SVC_PASS" => "...."
  # }
end
