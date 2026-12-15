install=(
    7zip
    adw-gtk-theme #GTK Theme für nwg-look
    baobab #GTK Filelight
    breeze-cursors
    brother-mfc-l2700dw
    brscan4
    btop
    cifs-utils
    ddcutil
    fastfetch
    fish
    foot
    github-cli
    gnome-calculator
    gnome-keyring
    google-chrome
    # gvfs gvfs-nfs gvfs-smb (File Share with Luciole)
    intel-media-driver
    libva-intel-driver
    loupe #GTK Bildviewer
    lsd
    luciole
    mesa
    micro
    nfs-utils
    noctalia
    noctalia-greeter
    nwg-look
    papers #GTK Documentviewer
    plezy #jellyfin media player
    sane
    seahorse #Passwort Manager
    simple-scan
    umbriel
    vulkan-intel
    wl-clipboard
    yazi
)

yay -S --noconfirm --needed "${install[@]}"
