# LXXLE | Debian LXDE XL Edition | Post Install Script

Lightweight, ~800 MB RAM usage on idle, familiar workflow, familiar UI/UX, and familiar keybinds.  
Automated post-installation setup and dotfile configuration for a **Debian LXDE** environment with **tiling window manager** support.
Developed and tested on Intel Core i7-3520M 3th Gen "Ivy Bridge-M" 22nm 2.9 — 3.6GHz 2 Cores 4 Threads 4MB Cache 35W TDP (2012) Lenovo ThinkPad T430s i7 non-Nvidia.

## Screenshots

### LXDE
![LXDE Screenshot](https://github.com/willyhorizont/linux-debian-lxde/blob/main/screenshot-lxde.jpg)  

### openbox
![openbox Screenshot](https://github.com/willyhorizont/linux-debian-lxde/blob/main/screenshot-openbox.jpg)  

### i3
![i3 Screenshot #1](https://github.com/willyhorizont/linux-debian-lxde/blob/main/i3/screenshot-1.jpg)  
![i3 Screenshot #2](https://github.com/willyhorizont/linux-debian-lxde/blob/main/i3/screenshot-2.jpg)  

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

## Other contents in this repo

### SPRM (Suckless Panel Resource Monitor)
available in different localizations/flavours
1. [C:       SPRM.c](https://github.com/willyhorizont/linux-debian-lxde/blob/main/SPRM.c)
2. [C++:     SPRM.cpp](https://github.com/willyhorizont/linux-debian-lxde/blob/main/SPRM.cpp)
3. [Awk:     SPRM.awk](https://github.com/willyhorizont/linux-debian-lxde/blob/main/SPRM.awk)
4. [Perl:    SPRM.pl](https://github.com/willyhorizont/linux-debian-lxde/blob/main/SPRM.pl)
5. [Python:  SPRM.py](https://github.com/willyhorizont/linux-debian-lxde/blob/main/SPRM.py)
6. [Shell:   SPRM.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/SPRM.sh)

### SuckMyClock (My Suckless Clock)
available in different localizations/flavours
1. [C:       SuckMyClock.c](https://github.com/willyhorizont/linux-debian-lxde/blob/main/SuckMyClock.c)
2. [C++:     SuckMyClock.cpp](https://github.com/willyhorizont/linux-debian-lxde/blob/main/SuckMyClock.cpp)
3. [Awk:     SuckMyClock.awk](https://github.com/willyhorizont/linux-debian-lxde/blob/main/SuckMyClock.awk)
4. [Perl:    SuckMyClock.pl](https://github.com/willyhorizont/linux-debian-lxde/blob/main/SuckMyClock.pl)
5. [Python:  SuckMyClock.py](https://github.com/willyhorizont/linux-debian-lxde/blob/main/SuckMyClock.py)
6. [Shell:   SuckMyClock.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/SuckMyClock.sh)

### BlueTooth widget **event-driven**
[bt.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/bt.sh)

### Network widget **event-driven**
[net.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/net.sh)

### Camera widget **event-driven**
[cam.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/cam.sh)

### Microphone widget **event-driven**
[mic.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/mic.sh)

### Volume widget **event-driven**
[vol.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/vol.sh)

### Power widget **event-driven**
[powr-indctr.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/powr-indctr.sh)

### Idle widget **event-driven**
[idle-indctr.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/idle-indctr.sh)

### Power Manager
[powr-mgr.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/powr-mgr.sh)

### Screen Brightness Manager
[scrn-brghtnss-mgr.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/scrn-brghtnss-mgr.sh)

### Blue Light Filter Manager
[blu-lght-fltr-mgr.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/blu-lght-fltr-mgr.sh)

### Power Profile Manager
[powr-pfl-mgr.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/powr-pfl-mgr.sh)

### Lenovo ThinkPad Battery Manager
[bat-lenovo-thinkpad-mgr.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/bat-lenovo-thinkpad-mgr.sh)

### Idle Manager
[idle-mgr.sh](https://github.com/willyhorizont/linux-debian-lxde/blob/main/idle.sh)

## More Stuff

- **See:** [linux > cheatsheet > general.md](https://github.com/willyhorizont/linux/blob/main/cheatsheet/general.md)
- **See:** [linux > cheatsheet > debian-apt.md](https://github.com/willyhorizont/linux/blob/main/cheatsheet/debian-apt.md)
