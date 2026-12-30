_: {
  # Build fixes for packages broken in nixpkgs-unstable. Remove each one once
  # upstream fixes it.
  nixpkgs.overlays = [
    (_final: prev: {
      # spec-kit 1.1.0: pythonMetadataCheckPhase finds no metadata for the pname.
      spec-kit = prev.spec-kit.overridePythonAttrs {dontCheckPythonMetadata = true;};
    })
  ];
}
