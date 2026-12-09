{
    flake.modules.nixos.general-apps =
        { pkgs, inputs, ... }:
        {
            imports = [ inputs.artcraft.nixosModules.default ];

            environment.systemPackages = [
                inputs.fluxer.packages.${pkgs.stdenv.hostPlatform.system}.fluxer
            ];

            programs.appimage = {
                enable = true;
                binfmt = true;
                package = pkgs.appimage-run.override {
                    extraPkgs = pkgs: [
                        pkgs.icu
                    ];
                };
            };

            programs.artcraft = {
                enable = true;
                apps = [
                    "photocraft"
                    "vectorcraft"
                    "soundcraft"
                    "lightcraft"
                    "wordcraft"
                    "deckcraft"
                    "gridcraft"
                    "filmcraft"
                ];
            };

            # The ArtCraft apps only find fonts in /usr/share/fonts.
            fonts.fontDir.enable = true;
            systemd.tmpfiles.rules = [
                "L+ /usr/share/fonts - - - - /run/current-system/sw/share/X11/fonts"
            ];

            hm.home.packages = with pkgs; [
                filezilla
                vlc
                mpv
                qbittorrent
                lynx-share
                (onlyoffice-desktopeditors.override { extraFontPackages = [ corefonts ]; })
            ];
        };
}
