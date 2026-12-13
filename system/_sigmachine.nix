{ config, pkgs, lib, ... }: {
  boot.loader.grub.gfxmodeEfi = lib.mkForce "1920x1200x32";
  boot.initrd.kernelModules = [ "nvidia" ];
  boot.extraModulePackages = [ config.boot.kernelPackages.nvidia_x11 ];

  system = {
    copySystemConfiguration = false;
    stateVersion = "24.05";
  };

  hardware.bluetooth.enable = true;
  hardware.graphics = {
    enable = true;

    extraPackages = with pkgs; [
      intel-media-driver
      libvdpau-va-gl
      nvidia-vaapi-driver
      intel-vaapi-driver
      libva-vdpau-driver
      vulkan-validation-layers
      mesa
    ];
  };

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    powerManagement.enable = true;
    powerManagement.finegrained = true;
    open = false;

    nvidiaSettings = true;
    prime = {
      offload.enableOffloadCmd = true;
      offload.enable = true;
    };

    package = config.boot.kernelPackages.nvidiaPackages.production.overrideAttrs (old: {
      postFixup = (old.postFixup or "") + ''
        patchelf --add-rpath "$out/lib" \
          "$bin/lib/xorg/modules/drivers/nvidia_drv.so"
      '';
    });
  };

  services.sshd.enable = true;

  services.tlp = {
    enable = true;

    # TODO: this should be no longer required
    # after https://github.com/NixOS/nixpkgs/pull/601834 is propagated
    package = pkgs.tlp.override {
      enableRDW = config.networking.networkmanager.enable; # keep the module's default
      inherit (config.boot.kernelPackages) x86_energy_perf_policy;
    };

    settings = {
      USB_AUTOSUSPEND = 0;

      START_CHARGE_THRESH_BAT0 = 30;
      STOP_CHARGE_THRESH_BAT0 = 70;

      PLATFORM_PROFILE_ON_AC = "performance";
      PLATFORM_PROFILE_ON_BAT = "low-power";

      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";

      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 100;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 60;

      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 0;

      CPU_HWP_DYN_BOOST_ON_AC = 1;
      CPU_HWP_DYN_BOOST_ON_BAT = 0;

      TPSMAPI_ENABLE = 1;
    };
  };

  networking.firewall.checkReversePath = "loose";

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
  };

  virtualisation = {
    docker.enable = true;
    libvirtd.enable = true;
  };
}
