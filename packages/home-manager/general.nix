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
		anki
		bitwarden-desktop
		blueman bluez
		bookworm
		cisco-packet-tracer_9
		colo # showing what a color looks like in term
		discord
		easyeffects #voice mixer
		exiftool
		github-cli
		kdePackages.dolphin
		kew # Another Music Player
		leaf-markdown-viewer
		libreoffice-qt-stable
		minefair #really wellmade minesweeper
		mpd
		obsidian
		opencode
		opentabletdriver # Tablet driver
		osu-lazer-bin
		playerctl #for controlling the media players
		prismlauncher
		proton-vpn
		qbittorrent
		qimgv #img viewer
		steam
		telegram-desktop
		tuxedo #to-do thingy
		unzip
		vul # laitn bible
		wev #input check
		whatsapp-electron
		xplr # File Explorer
		zstd
	];
}
