{ config, pkgs, ... }:

{
  home.packages = with pkgs; [
    luajit
    luarocks-nix
    nodejs
    python3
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

		python314Packages.qiskit
		python314Packages.numpy
  ];
}
