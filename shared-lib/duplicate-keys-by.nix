{ lib }:

keyOf: values:
lib.pipe values [
  (lib.groupBy keyOf)
  (lib.filterAttrs (_: group: builtins.length group > 1))
  builtins.attrNames
]
