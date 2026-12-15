{ ... }:
{
  # KDE Connect: clipboard sync, notifications, file transfer and phone status
  # with the Android app. Home Manager installs the package and the kdeconnectd
  # user service; the matching firewalld rules live in system/firewall.conf
  # because they need root. The Noctalia side is the phone-connect plugin.
  services.kdeconnect.enable = true;
}
