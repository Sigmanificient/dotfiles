{
  documentation = {
    doc.enable = false;
    nixos.enable = false;
  };

  environment.defaultPackages = [ ];

  networking.modemmanager.enable = false;

  programs.command-not-found.enable = false;

  system.tools.nixos-generate-config.enable = false;

  services.speechd.enable = false;
}
