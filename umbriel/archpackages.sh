install=(
    fish
    lsd
    micro
    fastfetch
    btop
    7zip
    yazi
    intel-media-driver
    libva-intel-driver
    mesa
    vulkan-intel
    pipewire
    wireplumber
    pipewire-pulse
    ddcutil
    nwg-look
    google-chrome
    bluez
    bluez-utils
    noctalia
    noctalia-greeter
    umbriel
)

yay -S --noconfirm --needed "${install[@]}"