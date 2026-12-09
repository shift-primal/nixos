{ appimageTools, fetchurl }:
let
    pname = "lynx-share";
    version = "0.1.34-beta";
    src = fetchurl {
        url = "https://github.com/Ka1-S/LYNX-SHARE/releases/download/v${version}/LYNX-${version}-x86_64.AppImage";
        hash = "sha256-uLlunPNDS16GPfM8QB0e+QHz1+2yOBua3URzO8rA0W0=";
    };
    contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
    inherit pname version src;
    extraInstallCommands = ''
        install -Dm444 ${contents}/com.lynx_share.LYNX.desktop -t $out/share/applications
        substituteInPlace $out/share/applications/com.lynx_share.LYNX.desktop \
            --replace-fail 'Exec=LYNX' 'Exec=${pname}'
        cp -r ${contents}/usr/share/icons $out/share
        install -Dm444 ${contents}/usr/share/mime/packages/lynx-mime.xml -t $out/share/mime/packages
    '';
}
