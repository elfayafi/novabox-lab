# =====================================================================
#  NOVABOX — VM vulnérable du CTF (TP12) — NEXA
#  Construit automatiquement une cible volontairement vulnérable.
#  USAGE EN LABORATOIRE ISOLÉ ET AUTORISÉ UNIQUEMENT.
#
#  Build :   cd novabox && vagrant up
#  IP cible (host-only) : 192.168.56.120  (modifiable ci-dessous
#            ou via :  NOVABOX_IP=192.168.56.130 vagrant up )
# =====================================================================
Vagrant.configure("2") do |config|
  config.vm.box      = "ubuntu/focal64"      # Ubuntu Server 20.04
  config.vm.hostname = "novabox"

  # Carte host-only : c'est par CETTE IP que les étudiants attaquent.
  config.vm.network "private_network", ip: ENV.fetch("NOVABOX_IP", "192.168.56.120")

  config.vm.provider "virtualbox" do |vb|
    vb.name   = "NOVABOX"        # nom neutre affiché dans VirtualBox
    vb.memory = 1024
    vb.cpus   = 1
    vb.gui    = false
  end

  # Construction de la cible vulnérable
  config.vm.provision "shell", path: "provision.sh"

  # Pour changer les flags/mots de passe au build, décommentez et adaptez :
  # config.vm.provision "shell", path: "provision.sh", env: {
  #   "FLAG1" => "NEXA{...}", "FLAG2" => "NEXA{...}", "FLAG3" => "NEXA{...}",
  #   "FLAG4" => "NEXA{...}", "FLAG5" => "NEXA{...}",
  #   "JDUPONT_PASS" => "....", "SVC_PASS" => "...."
  # }
end
