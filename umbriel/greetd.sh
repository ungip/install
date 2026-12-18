#!/bin/sh

#greetd config for noctalia-greeter
sudo cp -Rf ../config/greetd.toml /etc/greetd/config.toml
sudo systemctl enable greetd.service
