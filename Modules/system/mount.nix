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
  fileSystems."/data" = {
    device = "/dev/disk/by-uuid/5de2abcd-cc79-4115-bf57-2ffc1a9c428d";
    fsType = "btrfs";
    options = [ "nofail" ];
  };

  fileSystems."/windows" = {
    device = "/dev/disk/by-uuid/FA587C7E587C3B87";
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
      device = "/dev/disk/by-uuid/67298a78-e4a6-4815-afc5-1ef2cb16464e";
    }
  ];
}
