# Replacing `mnw`

**Nix installs plugins. Lua decides when they load.**

Mirror [OpenCode](opencode/flake.nix): `wrapper/` builds any instance.
`nvimrc/` is our instance, like `shilpa/`. It chooses `lazy.nvim`, plugins and tools.

```text
neovim/
├── flake.nix
├── flake.lock
├── checks/            # headless smoke test
├── wrapper/           # reusable flake-parts modules
└── nvimrc/
    ├── toplevel.nix   # instance settings
    ├── plugins.nix
    ├── packages.nix
    ├── treesitter.nix
    └── config/        # immutable Lua source
```

Import `./wrapper` into flake-parts. Build the instance in `perSystem`:

```nix
packages.nvimrc = inputs.self.wrapper.build pkgs (import-tree ./nvimrc);
```

## Roadmap

**Phases 1–4 complete.** Each `tmp/nvim-automode-<phase>` branch builds on the previous one.
Run `nix run ./neovim` or verify with `nix flake check ./neovim`.

### 1. Scaffold — launch a minimal editor

- [x] **Subflake:** Create `neovim/` with its own lock, `flake-parts`, `systems` and `shared-lib`. Load `wrapper/` with `import-tree`.
- [x] **Package sets:** Keep stable as the default for Neovim and all packages. Select master or unstable explicitly per package.

  | Flake input | Channel | Package set |
  | --- | --- | --- |
  | `nixpkgs` **(default)** | `nixos-26.05` | `pkgs` |
  | `nixpkgs-master` | `nixpkgs-unstable` | `pkgs-master` |
  | `nixpkgs-unstable` | `nixos-unstable` | `pkgs-unstable` |

- [x] **Builder:** Use `lib.evalModules` in `wrapper.build pkgs modules`. Validate the instance's `name` and `package`.
- [x] **Launcher:** Wrap `neovim-unwrapped` as `nvim`. Make `nvimrc` the subflake default so `nix run ./neovim` works.
- [x] **Root:** Add `nixpkgs-master` and follow all three package inputs plus shared inputs. Export `.#nvimrc`, keep `.#neovim` as an alias and expose `neovimWrapper.build`.

### 2. Lua — run entirely from the Nix store

- [x] **Config:** Validate `configDir = ./config` in `nvimrc/toplevel.nix`. Load `init.lua` once and resolve `lua/`, `lsp/` and `after/` without the checkout. Edits require a rebuild.
- [x] **State:** Set `NVIM_APPNAME=mnw` for this instance. Check that Neovim finds the existing data directory.
- [x] **Packaging:** Preserve runtime files, man pages, version, `mainProgram` and `wrapperArgs`. Keep the Linux desktop entry only for `nvim`.

### 3. Plugins — load one plugin offline

- [x] **Layout:** Build read-only `start` and `opt` directories. Expose `.configTree` for inspection. Infer package names, allow explicit names and reject duplicates.
- [x] **Loading:** Set `packpath` and `runtimepath`. Start `lazy.nvim`, pass Lua the `opt` path and verify `oil.nvim` loads only on demand, offline.
- [x] **Help:** Generate missing tags. Open `:help oil.nvim` after loading Oil.

### 4. Dependencies — prove each runtime works

- [x] **Treesitter:** Make parsers and queries available before plugins load. Check Nix and HTTP buffers.
- [x] **Lua libraries:** Load `rest.nvim` with its dependencies. Exercise the native Telescope FZF extension.
- [x] **Tools:** Append bundled LSPs and formatters to PATH. Verify a project's version wins.

### 5. Migration — switch to the real config

- [ ] **Packages:** Port plugin pins, grammars and tools from `main`, preserving each package's channel and platform conditions.
- [ ] **Lua:** Copy `main:nvimrc/` into `neovim/nvimrc/config/`. Replace `mnw.configDir` with the supplied `opt` path and remove dev-mode detection.
- [ ] **Parity:** Compare startup, mappings, completion, LSPs and formatting against `main`. Check `nix run ./neovim#nvimrc` and `nix run .#nvimrc` on Linux and Darwin.

<details>
<summary><strong>What we skip and why</strong></summary>

| Skip | Why |
| --- | --- |
| Recursive plugin resolution, promotion to `start`, priority rules and `null` masks | Explicit lists make startup predictable. |
| Inline Lua, Vimscript options and ordered file lists | `init.lua` already controls startup order. |
| `plugins.dev`, `.devMode` and the `mnw` / `mnwcd` dev launchers | Both config and plugins come from the Nix store. No checkout paths at runtime. |
| Python, Node, Perl and Ruby host environments | No active plugin needs them. Keep providers disabled. LSPs run separately. |
| Aliases, install priority and inherited app names | Instances could overwrite commands or share state accidentally. |
| `npins` helpers and overrides | Flake inputs and local derivations already pin plugins. |
| Host modules, auto-install and non-flake imports | NixOS, Darwin and Home Manager can install the package directly. |
| `uncheckedWrap` | Our builder validates every instance. No caller supplies pre-validated config. |
| Custom argument sets, build hooks and full config export | Current instances only need module options and `.configTree`. |
| Generated docs, JSON and docs shell | A short option reference is enough for this wrapper. |

Baseline: [`mnw` pinned on `main`](https://github.com/Gerg-L/mnw/tree/ee5e11d0d7f6a6cda68559c1a34b5392c3b1b1eb).

</details>
