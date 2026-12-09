{ config, pkgs, ... }:

{
  imports = [
    ../../packages/home-manager/terminal_stuff.nix
    ../../packages/home-manager/general.nix
    ../../packages/home-manager/window_managers.nix
    ../../packages/home-manager/window-managers/hyprland.nix
    ../../packages/home-manager/window-managers/niri/niri.nix
    ../../packages/home-manager/prog_langs.nix
    ../../packages/home-manager/heckerin.nix
    ../../packages/home-manager/txt.nix
		../../packages/home-manager/mpd.nix
  ];
  home.username = "yaro";
  home.homeDirectory = "/home/yaro";

	wayland.windowManager.hyprland.settings.monitor = {
		output = "eDP-1";
		mode = "1920x1200@60";
		position = "0x0";
		scale = 1;
	};
  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.11"; # Please read the comment before changing.

	# home.pointerCursor = {
	# 	gtk.enable = true;
	# 	x11.enable = true;
	# 	name = "Bibata-Modern-Classic";
	# 	size = 18;
	# 	package = pkgs.bibata-cursors;
	# };

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = [
    pkgs.hello
    pkgs.zsh

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/yaro/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    EDITOR = "nvim";
		XCURSOR_THEME = "Bibata-Modern-Classic";
		XCURSOR_SIZE = "18";  
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
