#!/bin/sh

#SMB mount synology/media
sudo -p mkdir /mnt/synology/media
printf "\n# SMB Synology\n//192.168.1.101/media /mnt/synology/media cifs credentials=/root/.smbcredentials,uid=1000,gid=1000,iocharset=utf8,_netdev,nofail,x-systemd.automount 0 0\n" | sudo tee -a /etc/fstab
