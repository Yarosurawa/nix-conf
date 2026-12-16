{ config, pkgs, ... }:

{
  home.packages = with pkgs; [
    luajit
    luarocks-nix
    nodejs
		rustc
		cargo
    pipx
		gcc
    ripgrep
    typescript

		cowsay
		fortune
		fd
		bc	
		nasm

		(python3.withPackages (python-pkgs: with python-pkgs; [
			pandas
			requests
			pycrypto
		]))
	];
}
