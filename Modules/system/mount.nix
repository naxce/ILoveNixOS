{
  config,
  pkgs,
  ...
}:
{
  boot.supportedFilesystems = [
    "btrfs"
    "ntfs-3g"
  ];
  environment.systemPackages = [ pkgs.veracrypt ];

  boot.initrd.luks.devices = {
    cryptroot = {
      device = "/dev/disk/by-partuuid/b05610c5-774f-448a-b7f1-4872d62f33f4";
      allowDiscards = true;
    };
    cryptdata = {
      device = "/dev/disk/by-partuuid/568dd229-0bbb-4b8a-9069-e33cc0f005e3";
      allowDiscards = true;
    };
  };

  fileSystems."/data" = {
    device = "/dev/disk/by-uuid/5de2abcd-cc79-4115-bf57-2ffc1a9c428d";
    fsType = "btrfs";
    options = [ "nofail" ];
  };

  environment.etc.crypttab.text = ''
    windows /dev/disk/by-partuuid/49892bf3-9031-4d44-a04b-3b10d15804a4 /var/lib/bitlocker/windows.key bitlk,nofail
  '';

  fileSystems."/windows" = {
    device = "/dev/mapper/windows";
    fsType = "ntfs-3g";
    options = [
      "nofail"
      "uid=1000"
      "gid=100"
      "windows_names"
    ];
  };

  swapDevices = [
    {
      device = "/dev/disk/by-partuuid/eba77010-c074-4406-9547-7142412d0b4e";
      randomEncryption = {
        enable = true;
        allowDiscards = true;
      };
    }
  ];
}
