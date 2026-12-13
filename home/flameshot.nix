{ pkgs, ... }:
{
  services.flameshot = {
    enable = true;
    package = pkgs.flameshot;
    settings = {
      General = {
        uiColor = "#1435c7";
      };
    };
  };
}
