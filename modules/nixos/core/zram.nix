# Compressed swap in RAM. Neither host has a swap partition, so this is the
# only thing between a memory spike and the OOM killer. The sysctls are the
# usual zram tuning: swap eagerly (it is cheap) and read one page at a time.
{
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
    priority = 100;
  };

  boot.kernel.sysctl = {
    "vm.swappiness" = 180;
    "vm.watermark_boost_factor" = 0;
    "vm.watermark_scale_factor" = 125;
    "vm.page-cluster" = 0;
  };
}
