# ✅ Checklist du jour J

Fais les étapes dans cet ordre et coche au fur et à mesure. Les détails sont dans le [README](README.md).

## 1. VM
- [ ] VM créée (2 Go de RAM, 20 Go de disque, réseau en accès par pont)
- [ ] Debian installée (partitions `/`, `swap`, `/home` si demandé)
- [ ] Vérifié avec `lsblk`, `df -h`, `ip a`, `ping debian.org`
- [ ] **Snapshot pris**

## 2. Comptes
- [ ] `su -` puis `apt install sudo`
- [ ] `usermod -aG sudo etudiant`, puis déconnexion et reconnexion
- [ ] Utilisateurs et groupes de l'énoncé créés (`adduser`, `addgroup`, `usermod -aG`)

## 3. Système
- [ ] `apt update && apt upgrade -y`
- [ ] `apt install tree wget unzip`

## 4. Web
- [ ] `apt install apache2 php libapache2-mod-php -y`
- [ ] Page Apache visible sur `http://IP`
- [ ] `info.php` affiche la version de PHP

## 5. Arborescence
- [ ] Dossiers et fichiers créés (`mkdir -p`, `touch`)
- [ ] Propriétaire (`chown -R`) et droits (`chmod`) réglés
- [ ] Vérifié avec `tree -p` et `ls -l`

## 6. Commandes d'admin
- [ ] `wget` d'un fichier
- [ ] Lien symbolique `ln -s ORIGINAL LIEN`

## 7. Shell
- [ ] Alias ajoutés dans `~/.bashrc`
- [ ] `export PATH="$PATH:$HOME/bin"`
- [ ] `source ~/.bashrc`

## 8. Script
- [ ] Script écrit dans `~/bin/`
- [ ] `chmod +x`, puis testé

## 9. Fin
- [ ] Relire l'énoncé : rien d'oublié ?
- [ ] En cas de problème : `tail /var/log/apache2/error.log`
