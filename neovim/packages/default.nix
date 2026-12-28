{ callPackage }:
{
  "99-nvim" = callPackage ./99-nvim.nix { };
  oil-nvim = callPackage ./oil-nvim { };
}
