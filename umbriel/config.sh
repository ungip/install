#!/bin/sh

#fonts
mkdir -p ~/.local/share/fonts && cp -Rf ../fonts/* ~/.local/share/fonts
#greetd config for noctalia-greeter
sudo cp -Rf ../config/greetd.toml /etc/greetd/config.toml
sudo systemctl enable greetd.service
#printer Brother MFC-L2700DW
sudo brsaneconfig4 -a name=BrotherMFCL2700DW model=MFC-L2700DW ip=192.168.1.28
chsh -s /usr/bin/fish
#SMB mount synology/media
sudo -p mkdir /mnt/synology/media
printf "\n# SMB Synology\n//192.168.1.101/media /mnt/synology/media cifs credentials=/root/.smbcredentials,uid=1000,gid=1000,iocharset=utf8,_netdev,nofail,x-systemd.automount 0 0\n" | sudo tee -a /etc/fstab
