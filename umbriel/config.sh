#!/bin/sh

mkdir -p ~/.local/share/fonts && cp -Rf ../fonts/* ~/.local/share/fonts
mkdir -p ~/.config/umbriel && cp -Rf ./config/* ~/.config/umbriel 
sudo systemctl enable --now NetworkManager.service
sudo systemctl enable --now bluetooth.service
sudo systemctl enable --now power.profiles.daemon.service
sudo systemctl enable greetd.service
sudo systemctl enable --now cups.service
sudo brsaneconfig4 -a name=BrotherMFCL2700DW model=MFC-L2700DW ip=192.168.1.28
sudo ufw enable && sudo ufw default deny incoming && sudo ufw default allow outgoing
