{ lib, config, osConfig, pkgs, ... }:

let
	colors = import ../colors/main.nix;
  sunbather = pkgs.vimUtils.buildVimPlugin {
    pname = "vim-sunbather";
    version = "unstable";

    src = pkgs.fetchFromGitHub {
      owner = "nikolvs";
      repo = "vim-sunbather";
      rev = "master";
			hash = "sha256-d9ZkC0xw8mhOUHIXwBI5y2agO0C/oNcw9lst7H0rH08=";
    };
  };

	agentic-nvim = pkgs.vimUtils.buildVimPlugin {
    pname = "agentic.nvim";
    version = "unstable";
    src = pkgs.fetchFromGitHub {
      owner = "carlos-algms";
      repo = "agentic.nvim";
      rev = "main";            # pin a commit in practice
      hash = "sha256-LfjVF0Elq0VQLxO3LQZKjt6IdsK2JvUlW8mw1EeA+Hk="; 
    };
    doCheck = false;
  };
in
{
  xdg.configFile = {
		"nvim".source = ./nvim;
		"rmpc".source = ./rmpc;
	};

	xdg.dataFile."nvim/vue-plugin-path".text = "${pkgs.vue-language-server}/lib/language-tools/packages/language-server";

	home.packages = with pkgs; [
		net-tools
		tree
		ghgrab
		lazyrsync
		clock-rs
		tldr
		wrangler
	];

  programs = {
		rmpc.enable = true; 
    cava = {
			enable = true;
			settings = {
				general.framerate = 120;
				smoothing.noise_reduction = 88;
				color = {
					foreground = "'${colors.clr1.primary}'";
				};
			};
		};
    kitty = {
      enable = true;
      enableGitIntegration = true;

      font = {
        name = "Terminus (TTF)";
        size = 14;
      };

      settings = {
        confirm_os_window_close = 0;
        background_opacity = "0.7";
        enable_audio_bell = false;
				cursor_trail = 1;
				cursor_trail_decay = "0.1 0.4";
				open_url_with = "vivaldi";
				show_hyperlink_targets = true;
				strip_trailing_spaces = "always";
				sync_to_monitor = false;
				window_padding_width = 6;
      };
    };
    vim = { enable = true; };
    neovim = { 
      enable = true;
      defaultEditor = true;

      waylandSupport = true;
      withNodeJs = true;
      withPython3 = true;
			withRuby = false;

      extraPackages = with pkgs; [
        ripgrep fd
        lua-language-server
        typescript-language-server
        typescript
        vscode-langservers-extracted
        eslint
        prettier
        vue-language-server 
				vue
				emmet-ls vtsls
        clang-tools          
				rust-analyzer
				pyright
				nixpkgs-fmt
				asm-lsp

				rustfmt
				black
				isort

        lldb
        gdb
      ];
      plugins = with pkgs.vimPlugins; [
				nvim-treesitter
				nvim-treesitter.withAllGrammars
				nerdcommenter

				nvim-lspconfig
				nvim-lsputils
				nvim-vtsls
				autoclose-nvim

				vim-tpipeline

				alpha-nvim

				bufferline-nvim

				mini-icons
				nvim-web-devicons
				neo-tree-nvim

				nvim-cmp
				cmp-nvim-lsp
				cmp-buffer
				cmp-path
				luasnip
				cmp_luasnip

				vim-vue-plugin
				vim-vue

				tsc-nvim

				conform-nvim
				nvim-lint
				nvim-dap
				nvim-notify
				noice-nvim

				lualine-nvim

				telescope-nvim
				plenary-nvim
				gitsigns-nvim
				which-key-nvim
				indent-blankline-nvim

				vim-glsl
				sunbather
				agentic-nvim
      ];
    };

    fastfetch = { 
			enable = true;
			settings = {
				logo = {
					type = "auto";
					source = "NixOs_old";
					padding.right = 2;
					color = {
						"1" = colors.clr1.primary;
						"2" = "white";
						"3" = colors.clr1.primary;
						"4" = "white";
						"5" = colors.clr1.primary;
						"6" = "white";
						"7" = colors.clr1.primary;
						"8" = "white";
					};
				};
				display =  {
					separator =  ": ";
					color =  {
						keys =  colors.clr1.primary;
						title = colors.clr1.primary;
					};
					key =  {
						width =  12;
						type =  "string";
					};
					bar =  {
						width =  10;
						char =  {
								"elapsed" =  "■";
								"total" =  "-";
						};
					};
					percent =  {
						type =  3;
						color =  {
								green =  "green";
								yellow =  "light_yellow";
								red =  "light_red";
						};
					};
				};
				modules = [
					"title" "separator"
					"bios" "wm" "Kernel" "separator"
					"os" "packages" "bluetooth" "separator"
					"battery" "CPUUsage" "board" "CPU" "GPU" "Memory" "Disk" "separator"
					"font" "swap" "weather" "wifi" "Wallpaper" "uptime" "terminal" "shell" "processes" "Locale" "separator"
					"media"
				];
			};
		};
    git = {
      enable = true;
      settings.user.name = "Yarosurawa";
      settings.user.email = "yarosurawa@proton.me";
    };

    zsh = {
      enable = true;
			autocd = true;
			autosuggestion.enable = true;
			syntaxHighlighting= {
				enable = true;
				styles = {
					command = "fg=${colors.clr1.primary},bold";
					global-alias = "fg=${colors.clr1.primary},bold";
				};
			};
			initContent = "fortune | cowsay -r";

      shellAliases = {
        nix_up = "sudo nixos-rebuild switch --flake ~/.config/nix-conf/#${osConfig.networking.hostName}";
        nix_test = "sudo nixos-rebuild test --flake ~/.config/nix-conf/#${osConfig.networking.hostName}";
        nix_clean = "sudo nix-collect-garbage -d && nix_up";
				ff = "fastfetch";
				v = "nvim";
				main_clr = "colo s ${colors.no_hash colors.clr1.primary}";
				cock = "clock-rs -c=${colors.clr1.primary}"; #funny
				mytemp = "mkdir -p /tmp/mytemp && cd /tmp/mytemp";
				newtemp = "mkdir -p /tmp/mytemp && cd /tmp/mytemp && rm -rf /tmp/mytemp/*";
      };
      oh-my-zsh = {
        enable = true;
				plugins = [ "git" "vi-mode" ];
				theme = "darkblood";
			};
    }; 

    tmux = {
			enable = true;
			baseIndex = 1;
			prefix = "C-a";
			mouse = true;
			shell = "${pkgs.zsh}/bin/zsh"; 
			extraConfig = builtins.readFile ./tmux/tmux.conf
			+ ''
setw -g mode-style 'fg=${colors.bg.primary} bg=${colors.clr1.primary} bold'
set -g pane-border-style 'fg=${colors.clr1.secondary}'
set -g pane-active-border-style 'fg=${colors.clr1.primary}'
set -g status-style 'fg=${colors.clr1.primary}'
setw -g window-status-current-style 'fg=black bg=${colors.clr1.primary}'
setw -g status-right-style 'fg=${colors.clr2.primary}'
setw -g window-status-style 'bg=${colors.bg.primary} fg=${colors.clr1.primary}'
setw -g window-status-format ' #I #[fg=${colors.fg.primary}]#W #[fg=${colors.clr2.primary}]#F '
setw -g window-status-bell-style 'fg=${colors.clr2.primary} bg=${colors.clr1.primary} bold'
set -g message-style 'fg=${colors.bg.primary} bg=${colors.clr1.primary} bold'
			''; 
    };

    btop.enable = true;
  }; 
}
