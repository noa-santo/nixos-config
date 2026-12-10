# nixos-config

This is my personal nixos config. Feel free to look around and check out how I have configured things. However, this
config is pretty specific for my needs, so just using it yourself as is will probably not work :p

### Structure

This repo should be in the location `~/.config/nixos-config/`. Parts of the config rely on that.

```
.
├── dev-shells # auto imported dev shells for different languages and their IDEs
│   └── lib # shared data (e.g. the common JetBrains plugin list) for dev-shells
├── flake.lock
├── flake.nix
├── home-modules # user space configs 
│   ├── all.nix # auto importer respecting tags and exclude comments
│   ├── apps # user space applications (browser, dev tooling, app launcher)
│   ├── core # always-on user space basics (git, usb/udiskie)
│   ├── desktop # user space desktop env config 
│   │   └── waybar # waybar config 
│   ├── shell # shell config 
│   └── theming # user specific themeing 
├── hosts # host specific configs (configuration.nix, hardware-configuration.nix, meta.nix, optional home.nix)
├── lib # repo-specific helper functions (tags, auto-import, mk-host, dev-environments, ...)
├── modules # system wide configs for stuff
│   ├── all.nix # auto importer respecting tags and exclude comments
│   ├── apps # system wide apps 
│   ├── boot # bootloader configs (e.g. uefi)
│   ├── core # always-on system basics (locale, networking, shell, sound, styling, users)
│   ├── desktop # system wide configs for desktop enviroments
│   ├── hardware # optional hardware support (scanner, Apple SuperDrive, ...)
│   ├── server # server-side services (ssh, minecraft, ...)
│   └── virtualisation # docker, etc.
├── overlays # automatically imported and applied overlays
└── assets # assets for themeing (custom cursor)
```

### Custom Commands

`rebuild`: automatically rebuilds the system from the nixos config for the main user

`rebuild-fast`: same as `rebuild` but with extensive community caches

`rebuild-reboot`: same as `rebuild` but it defers the switch to the next boot; when everything is ready, it will prompt
to reboot automatically

`update`: update all packages. requires a rebuild to apply. optionally accepts the argument `--git` (`-g`) to update the
git repo instead of the nixpkgs. `--all` (`-a`) updates both the git repo and the nixpkgs. `--rebuild` (`-r`)
automatically triggers a rebuild after the update.

`cleanup`: remove old unused nix os stuff. optionally accepts a time range like "day", "week", "month", or "year" and
optionally a quantifier before it. example usage: `cleanup 3 months`, `cleanup day`, `cleanup`

`tmp`: execute a command without installing it. it automatically detects unfree packages and allows them. example:
`tmp tree` executes the tree command without it being installed. note: may fail if the package name and command name
differ

`tnl`: creates a temporary nix shell with the given package. example: `tnl ffmpeg`

`pasteimg`: pastes an image from the clipboard into a file with a given name

`cf`: copies files selected in a tui into the clipboard

`remote-run`: _see waypipe section_

`specialize`: switch to a specialisation at runtime, e.g. `specialize <specialization name>`. without argument it goes back to the base system. _see tag system section_

### waypipe

You can add the `waypipe` tag to your hosts to enable the `remote-run` command.

It lets you run programs on a remote host while having the window appear like a native one on your local machine. This
is useful if you, for example, want to save a lil bit of RAM by running the browser on a different host but still have
it appear like a native window on your local machine. The only thing that is required is that your private key is added
to the authorized keys of the host.

**Basic usage**: `remote-run <command>` opens the window on the first host in the network that has the `waypipe` and
`server` tag as well as an authorized ssh connection. The command will automatically figure out the correct username for
that host.

**Advanced usage**:

- `remote-run <host> <command>` opens the window on the specified host. The command will automatically figure out the
  correct username for that host.
- `remote-run <user>@<host> <command>` opens the window on the specified host with the specified user.

Note: `remote-run` will not recognize the local hostname as a host because it excludes the local host from the list of
available ones.

By default, all files and dirs in the remote-run execution are the ones on the host machine. To mount the client
machine's home directory to the remote machine, add the `--mount` (or `-m`) flag. This will mount the home directory of
the client machine to a temporary directory on the remote machine and set various environment variables to make programs
treat the mounted directory as the home directory.

**Performance**:

If remote-run feels slow, try adding `--optimize` (or `-o`) to the command. This will run benchmarks on the host and
client machine to determine the optimal compression algorithm and settings per bandwidth. This is stored and will be
used for future runs as well while dynamically adjusting based on the current network conditions. To refresh the
benchmarks, add the optimize flag again. If the program you are running with `remote-run` is image and not text-heavy,
add the `--type image` (or `-t image`) flag to the command. This will use a different compression algorithm better
suited for images.

### Dev shells

Every file in `dev-shells/` is auto-imported as a flake devShell (`nix develop .#<name>`).

A dev shell can additionally declare a `meta` block (alongside its `shell`) with `ide`, `icon`, `displayName`, and
optionally `comment`/`binName`:

```nix
{
  meta = {
    ide = "pycharm";
    icon = "python";
    displayName = "PyCharm (Python Env)";
  };
  shell = pkgs.mkShell { ... };
}
```

Hosts tagged `dev` then automatically get a `<name>-env` (drops into a fish shell inside the dev shell) and
`<name>-ide` (launches the declared IDE inside it) wrapper script, plus a matching desktop entry.
A dev shell without a `meta` block still works fine with `nix develop`, it just won't get wrapper scripts or a desktop
entry.
`dev-shells/lib/common-plugins.nix` holds the JetBrains plugin baseline every IDE-based shell builds on top of.

### Tag system

Different host machines require different packages. For example, a server needs a different set of packages than a
laptop. Also, you may want to use Gnome on one device but Sway on another.

For that reason I made a tag system in my config.

In `./hosts/<host>/meta.nix` you set `mainUser` and the `tags` for that host. `tags` is either a flat list or an attrset
of dimensions (e.g. `hardware`, `session`, `role`, `features`) holding lists of tags; dimensions only group tags and are
flattened. The auto importer in the `all.nix` files then only imports files automatically that have no tags or only
matching tags.

The tags of a file are configured in a comment in the first line with the following syntax:

`# tags: <tag1>, <tag2>, ...`

To exclude a file from being imported automatically, you can put the following comment in the first line:

`# no-auto-import`

Modules that need to react to a tag in their config should read `config.host.tags` (`osConfig.host.tags` in
home-modules).

### Specialisations

Specialisations are alternative variants of a host that can be switched to at runtime without a reboot (they also get
their own boot entry). They are defined in the host's `meta.nix` and created automatically:

```nix
specialisations = {
  example = {
    add = [ "obsidian" ];
    remove = [ "gaming" ];
  };
};
