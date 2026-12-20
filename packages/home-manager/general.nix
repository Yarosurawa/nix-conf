{ inputs, config, pkgs, ... }:

{
	imports = [
		inputs.zen-browser.homeModules.beta # beta, twilight, or twilight-official
	];

	programs.zen-browser = {
		enable = true;
		setAsDefaultBrowser = true;
	};

  home.packages = with pkgs; [
    steam
		prismlauncher
		anki
		vul # laitn bible
		wev #input check
		obsidian
    discord
		telegram-desktop
		whatsapp-electron
		proton-vpn
		bitwarden-desktop
		playerctl #for controlling the media players 
		libreoffice-qt-stable
		minefair #really wellmade minesweeper
		unzip
		qimgv #img viewer
		easyeffects #voice mixer
		colo # showing what a color looks like in term
		blueman bluez
		kdePackages.dolphin
		zstd
		github-cli
		kew # Another Music Player
		xplr # File Explorer
		mpd 
	  exiftool
		qbittorrent
		leaf-markdown-viewer
		opentabletdriver # Tablet driver
		osu-lazer-bin
		cisco-packet-tracer_9
		tuxedo #to-do thingy 
		opencode
		claude-agent-acp
  ];
}
