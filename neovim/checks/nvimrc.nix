{
  perSystem =
    { config, pkgs, ... }:
    {
      checks.nvimrc = pkgs.runCommand "check-nvimrc" { } ''
        export HOME="$TMPDIR"
        mkdir "$HOME/bin"
        ln -s ${pkgs.stylua}/bin/stylua "$HOME/bin/stylua"

        # Only the project formatter and tools bundled with the editor are available.
        PATH="$HOME/bin" ${pkgs.lib.getExe config.packages.nvimrc} --headless -n -i NONE \
          -c 'luafile ${./nvimrc.lua}' \
          -c 'if v:errmsg != "" | cquit | endif' \
          -c 'qa!'
        touch "$out"
      '';
    };
}
