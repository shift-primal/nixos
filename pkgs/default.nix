final: _: {
    nixfmt-wrapped = final.callPackage ./nixfmt.nix { };
    lynx-share = final.callPackage ./lynx-share.nix { };
}
