{
  config,
  lib,
  ...
}: let
  cfg = config.husky.services.virtualization;
in {
  options.husky.services.virtualization.enable = lib.mkEnableOption "Enable virtualization support for libvirt qemu/kvm";

  config = lib.mkIf cfg.enable {
    programs.virt-manager.enable = true;

    # Required for Elasticsearch and memory-intensive container engines (e.g., OpenCTI)
    boot.kernel.sysctl = {
      "vm.max_map_count" = 1048575;
    };

    virtualisation = {
      libvirtd = {
        enable = true;
        allowedBridges = ["virbr0" "br0"];
        qemu.swtpm.enable = true;
      };
      spiceUSBRedirection.enable = true;
      docker.enable = true;
    };

    services = {
      qemuGuest.enable = true;
      spice-vdagentd.enable = true;
    };
  };
}
