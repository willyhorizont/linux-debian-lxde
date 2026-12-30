# LXXLE | Debian LXDE XL Edition | Post Install Script

Lightweight, ~800 MB RAM usage on idle, familiar workflow, familiar UI/UX, and familiar keybinds.  
Automated post-installation setup and dotfile configuration for a **Debian LXDE** environment with **tiling window manager** support.

![Debian LXDE Screenshot](https://github.com/willyhorizont/linux-debian-lxde/blob/main/screenshot-lxde.jpg)  
![Debian LXDE openbox Screenshot](https://github.com/willyhorizont/linux-debian-lxde/blob/main/screenshot-openbox.jpg)  
![Debian LXDE i3 Screenshot #1](https://github.com/willyhorizont/linux-debian-lxde/blob/main/i3/screenshot-1.jpg)  
![Debian LXDE i3 Screenshot #2](https://github.com/willyhorizont/linux-debian-lxde/blob/main/i3/screenshot-2.jpg)  

## Installation

### Fresh Install

```bash
su -c "apt update && apt install --no-install-recommends -y sudo curl ca-certificates && usermod -aG sudo $USER"
newgrp sudo
curl -fsSL https://willyhorizont.github.io/linux-debian-lxde/install.sh | bash
```

### Manual

1. Clone the repository into `~/willyhorizont.github.io/linux-debian-lxde`:
   ```bash
   mkdir -p ~/willyhorizont.github.io
   git clone https://github.com/willyhorizont/linux-debian-lxde.git ~/willyhorizont.github.io/linux-debian-lxde
   ```

2. Run the installer:
   ```bash
   ~/willyhorizont.github.io/linux-debian-lxde/install.sh
   ```

3. Reboot.

## References

- **See:** [linux > cheatsheet > general.md](https://github.com/willyhorizont/linux/blob/main/cheatsheet/general.md)
- **See:** [linux > cheatsheet > debian-apt.md](https://github.com/willyhorizont/linux/blob/main/cheatsheet/debian-apt.md)
