# Minimal version (phase 1)

Debian 13 + KDE Plasma + Calamares. No styling yet. Untested until you build it.

## 1. Make a build VM
- VirtualBox > New: Linux, Debian (64-bit), 4096 MB RAM (more if you can), 2+ CPUs, 40 GB disk.
  Tick "Skip Unattended Installation" if shown.
- Attach the Debian 13 amd64 "netinst" ISO from debian.org and start.
- Choose Graphical install. LEAVE THE ROOT PASSWORD EMPTY (this gives your user sudo).
- At software selection keep "Debian desktop environment" and pick Xfce.

## 2. Build
Inside that VM, download myos.zip from your chat in Firefox. Open Terminal:

    cd ~/Downloads
    sudo apt update && sudo apt install -y unzip
    unzip myos.zip
    cd myos
    nano settings.conf      # set your name; Ctrl+O, Enter, Ctrl+X
    sudo bash build.sh

Expect 30 to 90 minutes. It ends with "DONE:" and the ISO path.

## 3. Copy the ISO to your computer
In VirtualBox: build VM > Settings > Network > Adapter 1 (NAT) > Advanced >
Port Forwarding > add: Host Port 8000, Guest Port 8000 (other fields blank).
In the VM's terminal, in the myos folder:

    python3 -m http.server 8000

On your computer open http://localhost:8000, click the .iso file, then Ctrl+C in the VM.

## 4. VM for your OS
| Setting | Value |
|---|---|
| Type / Version | Linux / Debian (64-bit) |
| Memory / CPUs | 4096 MB / 2 |
| Disk | 32 GB VDI, dynamically allocated |
| Display | VMSVGA, 128 MB video memory, 3D acceleration OFF |
| Network | NAT |
| General > Advanced | Shared Clipboard: Bidirectional |
| System > EFI | Off for the BIOS test, On for the EFI test (Secure Boot OFF) |

Attach your ISO, start, pick the live entry, double-click the install icon,
choose "Erase disk". When finished, shut down and remove the ISO from the drive.

## 5. Test checklist (do all of it once with EFI off, once with EFI on)
- [ ] ISO boots to a desktop
- [ ] Installer opens and finishes with no error
- [ ] Installed system boots with the ISO removed
- [ ] You can log in; a second reboot also works
- [ ] Resizing the window resizes the desktop (View > Auto-resize Guest Display)
- [ ] Copy and paste works both directions
- [ ] Network works (in Konsole: ping -c 3 debian.org)
- [ ] `systemctl --failed` shows nothing important

## If something fails
- Build: paste the output of `tail -n 60 build.log`
- Installer: in the live session run `sudo calamares -d`, repeat, paste the last 60 lines
- Guest Additions step fails: set GUEST_ADDITIONS="no" in settings.conf and rebuild
