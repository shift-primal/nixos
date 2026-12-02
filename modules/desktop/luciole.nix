{
    flake.modules.nixos.luciole =
        { inputs, pkgs, ... }:
        let
            sendToImmich = pkgs.writeShellScript "send-to-immich" ''
                if out=$(${pkgs.immich-cli}/bin/immich upload --album-name Transfer "$@" 2>&1); then
                    ${pkgs.libnotify}/bin/notify-send -i image-x-generic "Sent to Immich" "$# file(s) uploaded"
                else
                    ${pkgs.libnotify}/bin/notify-send -u critical "Immich upload failed" "$(printf '%s\n' "$out" | tail -n 3)"
                fi
            '';
        in
        {
            hm = {
                imports = [ inputs.luciole.homeModules.default ];
                programs.luciole.enable = true;
                home.packages = [ pkgs.immich-cli ];
                xdg.dataFile."luciole/scripts/Send to Immich".source = sendToImmich;
            };
        };
}
