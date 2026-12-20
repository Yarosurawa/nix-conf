{ inputs, config, pkgs, ... }:

{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
	nix.settings.substituters = [
		"https://cache.nixos.org/"
	];
	nix.settings.max-jobs = "auto";
	nix.settings.cores = 0; # use all cores per job
	services.power-profiles-daemon.enable = true;

	programs.nix-ld.enable = true;

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # netwking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";



  # Enable networking
  networking.networkmanager.enable = true;

  networking.hosts = {
		"::1" = [ "v.dev" "n.dev" ];
		"127.0.0.1" = [ "v.dev" "n.dev" ];
	};

  services.caddy = {
    enable = true;
    virtualHosts."v.dev".extraConfig = ''
			tls ${../certs/dev.pem} ${../certs/dev-key.pem}
      reverse_proxy [::1]:5173
    '';
    virtualHosts."n.dev".extraConfig = ''
			tls ${../certs/dev.pem} ${../certs/dev-key.pem}
      reverse_proxy [::1]:3000
    '';
  };
	
	security.pki.certificateFiles = [ ../certs/rootCA.pem ];

  # Set your time zone.
  time.timeZone = "Europe/Dublin";

  # Select internationalisation properties.
  i18n.defaultLocale = "ja_JP.UTF-8";

	i18n.extraLocales = [
		"en_IE.UTF-8/UTF-8"
	];

  # i18n.extraLocaleSettings = {
  #   LC_ADDRESS = "en_IE.UTF-8";
  #   LC_IDENTIFICATION = "en_IE.UTF-8";
  #   LC_MEASUREMENT = "en_IE.UTF-8";
  #   LC_MONETARY = "en_IE.UTF-8";
  #   LC_NAME = "en_IE.UTF-8";
  #   LC_NUMERIC = "en_IE.UTF-8";
  #   LC_PAPER = "en_IE.UTF-8";
  #   LC_TELEPHONE = "en_IE.UTF-8";
  #   LC_TIME = "ja_JP.UTF-8";
  # };

	# i18n.supportedLocales = [
	#    "ja_JP.UTF-8/UTF-8"
	#    "en_IE.UTF-8/UTF-8"
	#    "en_US.UTF-8/UTF-8"
	#  ];

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = [
      pkgs.fcitx5-mozc
    ];
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;
  programs.xwayland.enable = true;

  # XFCE Desktop Environment.
  services.xserver.desktopManager.xfce.enable = true;
	hardware.graphics.enable32Bit = true;

  # i3 Desktop Environment.
  services.xserver.windowManager.i3.enable = true;

	# Sway
  programs.sway.enable = true;
  programs.sway.wrapperFeatures.gtk = true;
	
	#Hyprland
	programs.hyprland.enable = true;

	#Niri
	programs.niri.enable = true;

	#touchpad
	services.libinput = {
		enable = true;
		touchpad.tapping = true;
	};
	
	hardware.opentabletdriver.enable = true; 

  security.polkit.enable = true;

  services.greetd = {
    enable = true;
    settings = {
			default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd niri-session --remember";
        user = "greeter";
      };
    };
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.

  # Install firefox.
  programs.firefox.enable = true;

  programs.zsh.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [ 
		inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
		git wget tmux kitty keyd sway i3 home-manager vim neovim killall xwayland-satellite 
	];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    xdgOpenUsePortal = true;
    configPackages = with pkgs; [
      pkgs.xdg-desktop-portal-gtk
    ];
    extraPortals = with pkgs; [
      pkgs.xdg-desktop-portal-gtk
    ];
  };

	environment.sessionVariables = {
		GTK_THEME = "Adwaita:dark";
		GTK_FONT_NAME = "Terminus 12";
	};

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
