#!/bin/sh

mkdir -p ~/.local/share/fonts && cp -Rf ../fonts/* ~/.local/share/fonts
mkdir -p ~/.config/umbriel && cp -Rf ./config/* ~/.config/umbriel
mkdir -p ~/.config/fish && cp -Rf ../config/config.fish ~/.config/fish
mkdir -p ~/.config/yazi && cp -Rf ../config/yazi.toml ~/.config/yazi
mkdir -p ~/.config/foot && cp -Rf ../config/foot.ini ~/.config/foot
sudo cp -Rf ../config/greetd.toml /etc/greetd/config.toml
sudo systemctl enable greetd.service
sudo brsaneconfig4 -a name=BrotherMFCL2700DW model=MFC-L2700DW ip=192.168.1.28
chsh -s /usr/bin/fish
