{ pkgs
, latest
, rosePineHyprcursor
, breezexDark
, ...
}:
{
  wayland.windowManager.hyprland = {
    enable = true;
    # From nixpkgs-unstable. The release channel's Hyprland 0.55.4 links aquamarine 0.11, which
    # refuses to re-enable an output while a frame is in flight, so the laptop panel stayed black
    # after undocking (kanshi applied laptop_only, Hyprland rejected the modeset). Unstable ships
    # 0.57.2 with aquamarine 0.16, which cancels the stale frame on modeset.
    package = latest.hyprland;
    # Adopt the 26.05 default explicitly (silences the stateVersion warning). With "lua",
    # HM only writes hypr/hyprland.lua when settings/extraConfig/plugins/systemd are set;
    # none are here, so the live ~/.config/hypr/hyprland.lua is not generated over.
    configType = "lua";
    # Must stay false: with systemd on, HM writes ~/.config/hypr/hyprland.conf with only its
    # own lines, which replaces Hyprland's stock default config (and the SUPER+Q kitty bind).
    # Hyprland then generates the stock config itself on first launch.
    # Side effect: nothing imports WAYLAND_DISPLAY into the systemd user env, so kanshi
    # (a user unit) must be started by hl.on("hyprland.start") in ~/.config/hypr/hyprland.lua.
    # Starting it from the unit's own autostart fails with "failed to connect to display".
    systemd.enable = false;
  };

  # Hyprland 0.56 reads the Lua config. HM's `settings` option only emits the legacy hyprland.conf
  # syntax, so the config is managed as a file instead. Edit modules/hyprland/hyprland.lua.
  # xdg.configFile."hypr/hyprland.lua".source = ./hyprland/hyprland.lua;

  # Hyprcursor theme. Hyprcursor searches ~/.local/share/icons; HYPRCURSOR_THEME in
  # hyprland.lua must match the theme name. Without an installed theme Hyprland draws
  # its built-in droplet cursor.
  xdg.dataFile."icons/rose-pine-hyprcursor".source =
    "${rosePineHyprcursor}/share/icons/rose-pine-hyprcursor";

  # XCursor fallback theme (BreezeX-Dark), for GTK and apps without hyprcursor support.
  # Found via XCURSOR_PATH, which home.nix sets to include ~/.local/share/icons.
  xdg.dataFile."icons/BreezeX-Dark".source = breezexDark;

  # Packages the stock hyprland.lua binds call: kitty (SUPER+Q), hyprlauncher (SUPER+R),
  # brightnessctl (brightness keys), playerctl (media keys).
  # File manager (SUPER+E) is the system Nautilus from apt, not Nix.
  # hyprpaper is installed for later use; it has no autostart or config yet.
  # hyprlauncher and hyprpaper come from nixpkgs-unstable to match Hyprland 0.57.
  home.packages = [
    latest.hyprlauncher
    latest.hyprpaper
    pkgs.brightnessctl
    pkgs.playerctl
  ];
}
