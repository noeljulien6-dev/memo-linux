# 📘 Révision examen TP Debian

**Examen de 2 h (semaine 50) :** installation d'une VM Debian, paquets, utilisateurs et droits, Apache + PHP, arborescence web, commandes d'administration, alias et PATH, script Bash.

> **Comment lire cette fiche :** les blocs gris sont des commandes à taper. Ce qui suit un `#` est une explication : inutile de le taper. Sur GitHub, l'icône 📋 en haut à droite de chaque bloc copie la commande.

👉 Ordre à suivre le jour J : [CHECKLIST.md](CHECKLIST.md)
👉 Fichiers prêts à l'emploi : [scripts/](scripts/) et [config/](config/)

## Sommaire
1. [Installer et paramétrer la VM Debian](#1-installer-et-paramétrer-la-vm-debian)
2. [Mise à jour et paquets](#2-mise-à-jour-et-paquets)
3. [Utilisateurs, groupes, permissions](#3-utilisateurs-groupes-permissions)
4. [Apache + PHP](#4-apache--php)
5. [Arborescence web](#5-arborescence-web)
6. [Commandes d'administration](#6-commandes-dadministration)
7. [Alias et PATH](#7-alias-et-path)
8. [Script Bash](#8-script-bash)
9. [Option : droits fins](#9-option--droits-fins)
10. [Pièges classiques](#10-pièges-classiques)

---

## 1. Installer et paramétrer la VM Debian

### Créer la VM (VirtualBox)
- ISO : `debian-xx-amd64-netinst.iso`. Type Linux, Debian 64-bit.
- 2 Go de RAM, 20 Go de disque.
- **Réseau :** en **NAT**, la VM a Internet mais ton PC ne peut pas ouvrir le site. En **accès par pont**, la VM est sur le même réseau que ton PC : choisis plutôt celui-là, ou ajoute une 2ᵉ carte « Réseau privé hôte ».
- 💡 Fais un **instantané (snapshot)** juste après l'installation : en cas d'erreur, tu reviens en arrière.

### Pendant l'installation
- Langue français, clavier AZERTY.
- Nom de machine et domaine : ceux de l'énoncé.
- Mot de passe **root** (l'administrateur), puis un **utilisateur normal**.
- **Partitionnement manuel** (si c'est demandé) :
  | Point de montage | Type | Taille | Rôle |
  |---|---|---|---|
  | `/` | ext4 | ~10 Go | le système |
  | `swap` | swap | 1 à 2 Go | mémoire de secours quand la RAM est pleine |
  | `/home` | ext4 | le reste | fichiers des utilisateurs |
- Logiciels : décoche le bureau graphique si l'énoncé ne le demande pas. Coche **serveur SSH** et **utilitaires usuels**.
- GRUB (le programme qui démarre Linux) : installe-le sur `/dev/sda`.

### Vérifier
```bash
lsblk              # disques et partitions
df -h              # place utilisée et libre par partition
free -h            # RAM et swap
cat /etc/fstab     # partitions montées au démarrage
hostname           # nom de la machine
hostnamectl set-hostname nouveau-nom   # changer le nom
nano /etc/hosts                        # mettre aussi le nouveau nom ici
```

### Réseau
```bash
ip a                   # IP de la VM et nom de la carte (ex. enp0s3)
ip r                   # passerelle
cat /etc/resolv.conf   # serveur DNS
ping -c 3 8.8.8.8      # Internet marche ? (test par adresse IP)
ping -c 3 debian.org   # le DNS marche ? (test par nom)
```
**IP fixe :** voir [config/interfaces.exemple](config/interfaces.exemple). Ensuite :
```bash
systemctl restart networking
```
DNS : mettre `nameserver 8.8.8.8` dans `/etc/resolv.conf`.

### Comptes et sudo
```bash
su -                         # devenir root (avec le tiret !)
apt install sudo
usermod -aG sudo etudiant    # donne sudo à « etudiant »
# puis se déconnecter et se reconnecter
```

---

## 2. Mise à jour et paquets
```bash
apt update                 # met à jour la LISTE des logiciels (toujours en premier)
apt upgrade -y             # installe les mises à jour
apt full-upgrade           # mise à jour plus complète
apt install paquet         # installer
apt remove paquet          # désinstaller
apt purge paquet           # désinstaller avec la configuration
apt autoremove             # supprimer ce qui ne sert plus
apt search mot             # chercher un logiciel
apt show paquet            # infos sur un logiciel
dpkg -l | grep apache      # est-ce installé ?
```
Les dépôts sont dans `/etc/apt/sources.list`, ou dans `/etc/apt/sources.list.d/debian.sources` sur Debian 13. Si apt demande le CD-ROM, mets un `#` devant la ligne `cdrom`.

---

## 3. Utilisateurs, groupes, permissions
```bash
adduser alice                    # crée alice (dossier perso + mot de passe)
useradd -m -s /bin/bash bob      # autre méthode : -m dossier perso, -s shell
passwd bob                       # mot de passe
addgroup web                     # crée un groupe
usermod -aG web alice            # ajoute alice au groupe (-a = sans retirer les autres)
gpasswd -d alice web             # retire alice du groupe
deluser --remove-home bob        # supprime bob et son dossier
id alice                         # infos et groupes d'alice
getent group web                 # membres du groupe
```

### Comprendre les droits
`ls -l` affiche par exemple `-rwxr-xr--`. On lit ensuite 3 blocs : **propriétaire (u)**, **groupe (g)**, **autres (o)**.

| Lettre | Sens | Valeur |
|---|---|---|
| r | lire | 4 |
| w | écrire | 2 |
| x | exécuter / entrer dans un dossier | 1 |

On additionne : rwx = 7, r-x = 5, r-- = 4. Donc `rwxr-xr--` = **754**.

```bash
chmod 755 dossier      # rwxr-xr-x
chmod 644 fichier      # rw-r--r--
chmod 750 dossier      # le groupe lit, les autres n'ont rien
chmod u+x fichier      # ajoute « exécuter » au propriétaire
chmod -R 755 dossier   # -R = aussi tout le contenu
chown alice:web fichier
chown -R www-data:www-data /var/www/html/site
ls -l ; ls -ld dossier
```

### Droits spéciaux
```bash
chmod g+s partage      # setgid : les nouveaux fichiers prennent le groupe du dossier
chmod +t partage       # sticky bit : chacun ne supprime que ses propres fichiers
chmod 2770 partage     # le 2 devant = setgid
umask                  # droits par défaut (022 → fichiers 644, dossiers 755)
```

---

## 4. Apache + PHP
```bash
apt install apache2 php libapache2-mod-php -y
systemctl status apache2        # doit afficher « active (running) »
systemctl enable --now apache2  # démarre maintenant et à chaque démarrage
systemctl restart apache2       # après CHAQUE changement de configuration
apache2ctl configtest           # doit afficher « Syntax OK »
ss -tlnp | grep :80             # Apache écoute sur le port 80 ?
```
**Test :** ouvre `http://IP_DE_LA_VM` dans le navigateur. Tu dois voir la page « Apache2 Debian Default Page ».

**Tester PHP :**
```bash
echo "<?php phpinfo(); ?>" > /var/www/html/info.php
# puis http://IP/info.php → page avec la version de PHP
```

| Élément | Rôle |
|---|---|
| `/var/www/html` | dossier du site |
| `/etc/apache2/sites-available/` | configuration des sites |
| `a2ensite` / `a2dissite` | activer / désactiver un site |
| `a2enmod rewrite` / `a2enmod userdir` | activer un module (userdir = `~/public_html`) |
| `tail -f /var/log/apache2/error.log` | **1er réflexe en cas d'erreur** |

**Site séparé (VirtualHost) :** voir [config/monsite.conf](config/monsite.conf).
```bash
cp monsite.conf /etc/apache2/sites-available/
mkdir -p /var/www/monsite
a2ensite monsite.conf
systemctl reload apache2
```

---

## 5. Arborescence web
```bash
mkdir -p /var/www/html/site/{css,js,images,pages}   # crée 4 sous-dossiers d'un coup
touch /var/www/html/site/index.php                  # fichier vide
echo "<h1>Bonjour</h1>" > /var/www/html/site/index.html
nano /var/www/html/site/index.php                   # Ctrl+O enregistrer, Ctrl+X quitter

chown -R www-data:www-data /var/www/html/site       # www-data = utilisateur d'Apache
find /var/www/html/site -type d -exec chmod 755 {} \;   # dossiers en 755
find /var/www/html/site -type f -exec chmod 644 {} \;   # fichiers en 644
tree -p /var/www/html/site                          # vérifier
```
Si un utilisateur doit modifier le site : `chown -R alice:www-data`, puis `775` sur les dossiers et `664` sur les fichiers.

---

## 6. Commandes d'administration
```bash
wget https://url/fichier.zip          # télécharger
wget -O page.html https://url         # télécharger en choisissant le nom
apt install tree unzip
tree /var/www/html                    # arbre
tree -L 2 ; tree -d ; tree -p         # 2 niveaux / dossiers seulement / avec droits

ln -s /var/www/html/site ~/site       # raccourci : ln -s ORIGINAL NOM_DU_RACCOURCI
ls -l ~/site                          # site -> /var/www/html/site
readlink -f ~/site
unlink ~/site                         # supprime le raccourci (pas l'original)

tar -czvf sauvegarde.tar.gz dossier/  # compresser
tar -xzvf sauvegarde.tar.gz           # décompresser
find / -name "*.conf" 2>/dev/null     # chercher un fichier
grep -r "DocumentRoot" /etc/apache2/  # chercher un mot dans des fichiers
man commande                          # manuel (q pour quitter)
```

---

## 7. Alias et PATH
- **Alias** : un raccourci de commande (`ll` au lieu de `ls -alF`).
- **PATH** : la liste des dossiers où Linux cherche les commandes.
- Pour que ce soit **permanent**, écris-le dans `~/.bashrc`. Root a le sien : `/root/.bashrc`.

Lignes prêtes à copier : [config/bashrc-ajouts.txt](config/bashrc-ajouts.txt)
```bash
nano ~/.bashrc       # colle les lignes à la fin
source ~/.bashrc     # recharge sans se reconnecter
alias                # liste les alias
unalias ll           # supprime un alias
echo $PATH
mkdir -p ~/bin
```
Pour tous les utilisateurs : `/etc/bash.bashrc` ou `/etc/profile`.

---

## 8. Script Bash
Script complet : [scripts/infos.sh](scripts/infos.sh)

**Le récupérer directement dans la VM :**
```bash
mkdir -p ~/bin
wget -O ~/bin/infos.sh https://raw.githubusercontent.com/noeljulien6-dev/revision-debian/main/scripts/infos.sh
chmod +x ~/bin/infos.sh   # rendre exécutable (obligatoire)
./infos.sh                # depuis son dossier
infos.sh                  # de n'importe où (si ~/bin est dans le PATH)
bash -x infos.sh          # affiche chaque étape (pour déboguer)
```

| Format | Sens |
|---|---|
| `%d` `%m` `%Y` | jour, mois, année |
| `%H` `%M` `%S` | heure, minutes, secondes |
| `%A` | nom du jour |

Exemple : `date +"%A %d/%m/%Y"` affiche « lundi 07/12/2026 ».

**Rappels :** `NOM="x"` s'écrit **sans espace**, `$NOM` utilise la variable, `$(commande)` récupère le résultat d'une commande, `$1` est le 1er argument, `$#` le nombre d'arguments, et `read -p "Nom ? " nom` demande une saisie.

---

## 9. Option : droits fins
```bash
mkdir -p /srv/projet/{public,prive,partage}
chown -R root:web /srv/projet
chmod 755 /srv/projet/public      # tout le monde lit
chmod 700 /srv/projet/prive       # seul le propriétaire
chmod 2775 /srv/projet/partage    # travail en groupe (setgid)
chmod +t /srv/projet/partage      # chacun ne supprime que ses fichiers
```
**ACL** (un droit pour UNE personne précise) :
```bash
apt install acl
setfacl -m u:alice:rwx /srv/projet/prive
getfacl /srv/projet/prive
```

---

## 10. Pièges classiques
- ⚠️ Après `usermod -aG`, il faut **se reconnecter**.
- ⚠️ `usermod -G` **sans `-a`** retire l'utilisateur de tous ses autres groupes.
- ⚠️ `su` sans tiret rend des commandes comme `usermod` « introuvables ». Utilise `su -`.
- ⚠️ Erreur 403 ou page blanche : regarde `error.log`, puis les droits et le propriétaire des fichiers.
- ⚠️ Le code PHP s'affiche en texte : `libapache2-mod-php` manque, ou Apache n'a pas été redémarré.
- ⚠️ Site inaccessible depuis ton PC : la VM est en NAT. Passe en accès par pont.
- ⚠️ `ln -s` : **l'original d'abord**, puis le nom du raccourci.
- ⚠️ Bash : `NOM = "x"` (avec des espaces) provoque une erreur.
