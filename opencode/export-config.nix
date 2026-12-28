{
  writeShellApplication,
  coreutils,
  source,
}:
writeShellApplication {
  name = "export-config";
  runtimeInputs = [ coreutils ];
  text = ''
    if (( $# > 1 )); then
      echo "Usage: export-config [destination]" >&2
      exit 2
    fi

    destination=''${1:-./opencode-dev}
    umask 077
    # Require a fresh directory so a repeat export cannot overwrite local edits.
    mkdir -- "$destination"
    cp -RL --no-preserve=mode -- ${source}/. "$destination/"
    echo "Exported configuration to $destination"
  '';
}
