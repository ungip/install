#!/bin/sh

#config
mkdir -p ~/.local/share/fonts && cp -Rf ../fonts/* ~/.local/share/fonts
mkdir -p ~/.config/umbriel && cp -Rf ./config/* ~/.config/umbriel
mkdir -p ~/.config/fish && cp -Rf ../config/config.fish ~/.config/fish
mkdir -p ~/.config/yazi && cp -Rf ../config/yazi.toml ~/.config/yazi
mkdir -p ~/.config/foot && cp -Rf ../config/foot.ini ~/.config/foot
#greeter
sudo cp -Rf ../config/greetd.toml /etc/greetd/config.toml
sudo systemctl enable greetd.service
#misc
sudo brsaneconfig4 -a name=BrotherMFCL2700DW model=MFC-L2700DW ip=192.168.1.28
chsh -s /usr/bin/fish
#SMB mount
sudo -p mkdir /mnt/synology/media
printf "\n# SMB Synology\n//192.168.1.101/media /mnt/synology/media cifs credentials=/root/.smbcredentials,uid=1000,gid=1000,iocharset=utf8,_netdev,nofail,x-systemd.automount 0 0\n" | sudo tee -a /etc/fstab
