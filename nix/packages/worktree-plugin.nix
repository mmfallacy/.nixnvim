{ runCommand, worktrunk }:
runCommand "worktrunk-opencode-plugin-${worktrunk.version}" { } ''
  install -Dm444 ${worktrunk.src}/dev/opencode-plugin.ts $out/index.ts
''
