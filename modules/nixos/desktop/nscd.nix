{inputs, ...}: {
  # nixpkgs-unstable ships nsncd 1.6.0, which exits right after starting under
  # systemd's Type=notify + Restart=always handoff and hits start-limit-hit,
  # breaking NSS lookups and failing `nixos-rebuild switch`. Pin nsncd to the
  # 1.5.3 build from nixpkgs-stable until upstream is fixed.
  nixpkgs.overlays = [
    (_final: prev: {
      nsncd = inputs.nixpkgs-stable.legacyPackages.${prev.stdenv.hostPlatform.system}.nsncd;
    })
  ];
}
