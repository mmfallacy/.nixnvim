{ lib }:

{ pkgs }:
let
  # jsonkdl expects an ordered array of nodes, even for the document root.
  # Explicit _children preserve order and allow repeated names.
  nodes =
    attrs:
    lib.concatMap nodes (attrs._children or [ ])
    ++ lib.mapAttrsToList node (removeAttrs attrs [ "_children" ]);

  node =
    name: value:
    if !builtins.isAttrs value then
      {
        inherit name;
        arguments = lib.toList value;
      }
    else
      let
        children = nodes (
          removeAttrs value [
            "_args"
            "_props"
          ]
        );
      in
      {
        inherit name;
        arguments = value._args or [ ];
        properties = value._props or { };
      }
      // lib.optionalAttrs (children != [ ]) { inherit children; };
in
{
  type = lib.types.attrsOf (pkgs.formats.json { }).type;

  generate =
    name: value:
    pkgs.runCommand name
      {
        nativeBuildInputs = [ pkgs.jsonkdl ];
        json = builtins.toJSON (nodes value);
        passAsFile = [ "json" ];
      }
      ''
        jsonkdl "$jsonPath" "$out" --kdl-v1
      '';
}
