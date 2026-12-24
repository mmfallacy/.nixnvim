{ lib }:

let
  isNonPrefixed = file: file.hasExt "nix" && !(lib.hasPrefix "_" file.name);
  hasNoPrefixedComponents =
    root: path:
    lib.all (component: !(lib.hasPrefix "_" component)) (
      lib.splitString "/" (lib.removePrefix "${toString root}/" (toString path))
    );
in
path:
lib.pipe path [
  (lib.fileset.fileFilter isNonPrefixed)
  (lib.fileset.toList)
  (builtins.filter (hasNoPrefixedComponents path))
]
