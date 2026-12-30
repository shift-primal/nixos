{
    flake.modules.nixos.jetbrains =
        { pkgs, link, ... }:
        {
            hm = {
                home.packages = with pkgs; [
                    rider
                    webstorm
                ];

                xdg.configFile."ideavim".source = link "ideavim";
            };
        };
}
