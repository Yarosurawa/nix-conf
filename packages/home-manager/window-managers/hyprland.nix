{config, pkgs, lib, ...}:

let
	colors = import ../../colors/main.nix;
	inherit (lib.generators) mkLuaInline;

	wbar_toggle = pkgs.writeShellScriptBin "wbar_toggle" ''
if pgrep waybar >/dev/null; then
	pkill waybar
else
	${pkgs.waybar}/bin/waybar
fi
	'';

	# ---- helpers that emit hl.bind(...) calls ----------------------------
	# bind "SUPER + Q" "hl.dsp.window.close()"              -> hl.bind("SUPER + Q", hl.dsp.window.close())
	# bind "XF86Foo" "hl.dsp.exec_cmd(...)" { locked = true; } -> hl.bind(..., ..., { locked = true })
	bind = keys: dsp: opts: {
		_args = [ keys (mkLuaInline dsp) ] ++ lib.optional (opts != null) opts;
	};

	# exec_cmd dispatcher with a safely quoted Lua string
	exec = cmd: "hl.dsp.exec_cmd(${builtins.toJSON cmd})";

	mod = "SUPER";
	term = "kitty";
	explorer = "thunar";
	menu = "rofi -show drun";

	# hl.curve("name", { type = "bezier", points = { {x1, y1}, {x2, y2} } })
	curve = name: x1: y1: x2: y2: {
		_args = [
			name
			{ type = "bezier"; points = [ [ x1 y1 ] [ x2 y2 ] ]; }
		];
	};

	# hl.animation({ leaf = ..., enabled = true, speed = ..., bezier = ..., style = ... })
	anim = leaf: speed: bezier: style:
		{ inherit leaf speed bezier; enabled = true; }
		// lib.optionalAttrs (style != null) { inherit style; };

	# workspace binds: keys 1..9 -> ws 1..9, key 0 -> ws 10
	workspaceBinds = builtins.concatLists (builtins.genList (i:
		let ws = if i == 0 then 10 else i;
		in [
			(bind "${mod} + ${toString i}" "hl.dsp.focus({ workspace = ${toString ws} })" null)
			(bind "${mod} + SHIFT + ${toString i}" "hl.dsp.window.move({ workspace = ${toString ws} })" null)
		]
	) 10);
in
{
	home.packages = [
		wbar_toggle
		pkgs.hyprshot
		pkgs.hyprpicker
		pkgs.woomer #zoom 
	];

	wayland.windowManager.hyprland = {
		enable = true;
		systemd.enable = true;
		xwayland.enable = true;
		configType = "lua";

		# In lua mode every attribute of `settings` becomes an hl.<name>(...) call.
		# Lists produce one call per element, `_args` makes multi-argument calls.
		settings = {
			# exec-once no longer exists; use the hyprland.start event instead
			on = {
				_args = [
					"hyprland.start"
					(mkLuaInline ''
						function()
							hl.exec_cmd("waybar")
						end
					'')
				];
			};

			config = {
				general = {
					gaps_in = 5;
					gaps_out = 10;

					col.active_border = {
						colors = [
							(colors.hypr_rgba colors.clr1.primary "ff")
							(colors.hypr_rgba colors.clr1.primary "44")
						];
						angle = 20;
					};
				};

				decoration = {
					rounding = 0;
					inactive_opacity = 0.9;

					blur = {
						enabled = true;
					};
				};

				animations = {
					enabled = true;
				};
			};

			curve = [
				(curve "easeOutQuint"   0.23 1    0.32 1)
				(curve "easeInOutCubic" 0.65 0.05 0.36 1)
				(curve "linear"         0    0    1    1)
				(curve "almostLinear"   0.5  0.5  0.75 1)
				(curve "quick"          0.15 0    0.1  1)
			];

			# Default animations, see https://wiki.hypr.land/Configuring/Animations/
			animation = [
				(anim "global"        10    "default"        null)
				(anim "border"        5.39  "easeOutQuint"   null)
				(anim "windows"       4.79  "easeOutQuint"   null)
				(anim "windowsIn"     4.1   "easeOutQuint"   "popin 87%")
				(anim "windowsOut"    1.49  "linear"         "popin 87%")
				(anim "windowsMove"   3.5   "easeOutQuint"   null)
				(anim "fadeIn"        1.73  "almostLinear"   null)
				(anim "fadeOut"       1.46  "almostLinear"   null)
				(anim "fade"          3.03  "quick"          null)
				(anim "layers"        3.81  "easeOutQuint"   null)
				(anim "layersIn"      4     "easeOutQuint"   "fade")
				(anim "layersOut"     1.5   "linear"         "fade")
				(anim "fadeLayersIn"  1.79  "almostLinear"   null)
				(anim "fadeLayersOut" 1.39  "almostLinear"   null)
				(anim "workspaces"    3     "easeInOutCubic" "slide")
				(anim "workspacesIn"  3     "easeInOutCubic" "slide")
				(anim "workspacesOut" 3     "easeInOutCubic" "slide")
				(anim "zoomFactor"    4     "quick"          null)
			];

			bind = [
				# Apps
				(bind "${mod} + RETURN"         (exec term) null)
				(bind "${mod} + E"              (exec explorer) null)
				(bind "${mod} + B"              (exec "zen-beta") null)
				(bind "${mod} + SHIFT + B"      (exec "wbar_toggle") null)
				(bind "SUPER + SHIFT + code:201" (exec "${term} btop") null)
				(bind "${mod} + menu"           (exec "discord") null)
				(bind "${mod} + P"              (exec "hyprpicker -a") null)
				(bind "${mod} + W"              (exec "woomer") null)

				# Screenshots
				(bind "XF86Launch7"               (exec "hyprshot -m region --clipboard-only") null)
				(bind "SHIFT + XF86Launch7"       (exec "hyprshot -m window -m active --clipboard-only") null)
				(bind "CONTROL + XF86Launch7"     (exec "hyprshot -m output -m active --clipboard-only") null)
				(bind "ALT + XF86Launch7"         (exec "hyprshot -m region -o $HOME/Pictures/Screenshots") null)
				(bind "ALT + SHIFT + XF86Launch7" (exec "hyprshot -m window -m active -o $HOME/Pictures/Screenshots") null)
				(bind "ALT + CONTROL + XF86Launch7" (exec "hyprshot -m output -m active -o $HOME/Pictures/Screenshots") null)

				# Window operation
				(bind "${mod} + left"  "hl.dsp.focus({ direction = \"left\" })" null)
				(bind "${mod} + right" "hl.dsp.focus({ direction = \"right\" })" null)
				(bind "${mod} + up"    "hl.dsp.focus({ direction = \"up\" })" null)
				(bind "${mod} + down"  "hl.dsp.focus({ direction = \"down\" })" null)

				(bind "${mod} + SHIFT + left"  "hl.dsp.window.swap({ direction = \"left\" })" null)
				(bind "${mod} + SHIFT + right" "hl.dsp.window.swap({ direction = \"right\" })" null)
				(bind "${mod} + SHIFT + up"    "hl.dsp.window.swap({ direction = \"up\" })" null)
				(bind "${mod} + SHIFT + down"  "hl.dsp.window.swap({ direction = \"down\" })" null)

				(bind "${mod} + Q"         "hl.dsp.window.close()" null)
				(bind "${mod} + T"         "hl.dsp.window.float({ action = \"toggle\" })" null)
				(bind "${mod} + F"         "hl.dsp.window.fullscreen()" null)
				(bind "${mod} + SHIFT + RETURN" (exec menu) null)
				(bind "${mod} + SHIFT + P" "hl.dsp.window.pseudo()" null)
				(bind "${mod} + J"         "hl.dsp.layout(\"togglesplit\")" null)

				(bind "${mod} + S"         "hl.dsp.workspace.toggle_special(\"magic\")" null)
				(bind "${mod} + SHIFT + S" "hl.dsp.window.move({ workspace = \"special:magic\" })" null)

				# Mouse movements (the old bindm)
				(bind "${mod} + mouse:272"        "hl.dsp.window.drag()"   { mouse = true; })
				(bind "${mod} + mouse:273"        "hl.dsp.window.resize()" { mouse = true; })
				(bind "${mod} + ALT + mouse:272"  "hl.dsp.window.resize()" { mouse = true; })

				# Media keys (the old bindl -> locked)
				(bind "XF86AudioMute"    (exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && notify-send \"$(wpctl get-volume @DEFAULT_AUDIO_SINK@)\"") { locked = true; })
				(bind "XF86AudioMicMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle && notify-send \"$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@)\"") { locked = true; })
				(bind "XF86AudioPlay"    (exec "playerctl play-pause") { locked = true; })
				(bind "XF86AudioPrev"    (exec "playerctl previous") { locked = true; })
				(bind "XF86AudioNext"    (exec "playerctl next") { locked = true; })

				# Brightness / volume (the old bindel -> locked + repeating)
				(bind "XF86MonBrightnessUp"   (exec "brightnessctl -e4 -n2 set 5%+") { locked = true; repeating = true; })
				(bind "XF86MonBrightnessDown" (exec "brightnessctl -e4 -n2 set 5%-") { locked = true; repeating = true; })
				(bind "XF86AudioRaiseVolume"  (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+") { locked = true; repeating = true; })
				(bind "XF86AudioLowerVolume"  (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-") { locked = true; repeating = true; })
			] ++ workspaceBinds;
		};
	};
}
#
# {config, pkgs, ...}:
#
# let
# 	colors = import ../../colors/main.nix;
# 	wbar_toggle = pkgs.writeShellScriptBin "wbar_toggle" ''
# if pgrep waybar >/dev/null; then
# 	pkill waybar
# else
# 	${pkgs.waybar}/bin/waybar
# fi
# 	'';
# in
# {
# 	home.packages = [
# 		wbar_toggle
# 		pkgs.hyprshot
# 		pkgs.hyprpicker
# 		pkgs.woomer #zoom 
# 	];
#
# 	wayland.windowManager.hyprland = {
# 		enable = true;
# 		systemd.enable = true;
# 		xwayland.enable = true;
# 		configType = "lua";
#
# 		settings = {
# 			"$mod" = "SUPER";
# 			"$term" = "kitty";
# 			"$explorer" = "thunar";
# 			"$menu" = "rofi -show drun";
# 			"exec-once" = "waybar";
#
# 			general = {
# 				"gaps_in" = "5";
# 				"gaps_out" = "10";
#
# 				"col.active_border" = "${colors.hypr_rgba colors.clr1.primary "ff"} ${colors.hypr_rgba colors.clr1.primary "44"} 20deg";
# 			};
#
# 			# Binds 
# 			bind = [
#
# 				# Apps
# 				"$mod, RETURN, exec, $term"
# 				"$mod, E, exec, $explorer"
# 				"$mod, B, exec, vivaldi"
# 				"$mod SHIFT, B, exec, wbar_toggle"
# 				"SUPER SHIFT, code:201, exec, $term btop"
# 				"$mod, menu, exec, discord"
# 				"$mod, P, exec, hyprpicker -a"
# 				"$mod, W, exec, woomer"
#
# 				", XF86Launch7, exec, hyprshot -m region --clipboard-only"
# 				"SHIFT, XF86Launch7, exec, hyprshot -m window -m active --clipboard-only"
# 				"CONTROL, XF86Launch7, exec, hyprshot -m output -m active --clipboard-only"
# 				"ALT, XF86Launch7, exec, hyprshot -m region -o $HOME/Pictures/Screenshots"
# 				"ALT SHIFT, XF86Launch7, exec, hyprshot -m window -m active -o $HOME/Pictures/Screenshots"
# 				"ALT CONTROL, XF86Launch7, exec, hyprshot -m output -m active -o $HOME/Pictures/Screenshots"
#
# 				# Window Operatin
# 				"bind = $mod, left, movefocus, l"
# 				"bind = $mod, right, movefocus, r"
# 				"bind = $mod, up, movefocus, u"
# 				"bind = $mod, down, movefocus, d"
#
# 				"bind = $mod SHIFT, left, swapwindow, l"
# 				"bind = $mod SHIFT, right, swapwindow, r"
# 				"bind = $mod SHIFT, up, swapwindow, u"
# 				"bind = $mod SHIFT, down, swapwindow, d"
#
# 				"$mod, Q, killactive,"
# 				"$mod, T, togglefloating,"
# 				"$mod, F, fullscreen,"
# 				"$mod SHIFT, RETURN, exec, $menu"
# 				"$mod SHIFT, P, pseudo,"
# 				"$mod, J, layoutmsg, togglesplit"
#
# 				"$mod, S, togglespecialworkspace, magic"
# 				"$mod SHIFT, S, movetoworkspace, special:magic"
#
#
# 			]++(builtins.concatLists (builtins.genList (i:
# 				let ws = i;
# 				in [
# 					"$mod, ${toString ws}, workspace, ${ if (ws == 0) then "10" else toString ws}"
# 					"$mod SHIFT, ${toString ws}, movetoworkspace, ${ if (ws == 0) then "10" else toString ws}"
# 				]
# 			)10));
#
# 			# Mouse movements
# 			bindm = [
# 				"$mod, mouse:272, movewindow"
# 				"$mod, mouse:273, resizewindow"
# 				"$mod ALT, mouse:272, resizewindow"
# 			];
#
# 			bindl = [
# 				",XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && notify-send \"$(wpctl get-volume @DEFAULT_AUDIO_SINK@)\""
# 				",XF86AudioMicMute, exec, wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle && notify-send \"$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@)\""
# 				",XF86AudioPlay, exec, playerctl play-pause"
# 				",XF86AudioPrev, exec, playerctl previous"
# 				",XF86AudioNext, exec, playerctl next"
# 			];
#
#
# 			bindel = [
# 				",XF86MonBrightnessUp, exec, brightnessctl -e4 -n2 set 5%+"
# 				",XF86MonBrightnessDown, exec, brightnessctl -e4 -n2 set 5%-"
# 				",XF86AudioRaiseVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"
# 				",XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
# 			];
#
#
# 			decoration = {
# 				rounding = "0";
# 				inactive_opacity = "0.9";
#
# 				blur = {
# 					enabled = true;
# 				};
# 			};
#
# 			animations = {
# 				enabled = true;
# 			};
#
# 			bezier = [
# 				"easeOutQuint,   0.23, 1,    0.32, 1"
# 				"easeInOutCubic, 0.65, 0.05, 0.36, 1"
# 				"linear,         0,    0,    1,    1"
# 				"almostLinear,   0.5,  0.5,  0.75, 1"
# 				"quick,          0.15, 0,    0.1,  1"
# 			];
#
# 			animation = [
# 				# Default animations, see https://wiki.hypr.land/Configuring/Animations/
# 				"global,        1,     10,    default"
# 				"border,        1,     5.39,  easeOutQuint"
# 				"windows,       1,     4.79,  easeOutQuint"
# 				"windowsIn,     1,     4.1,   easeOutQuint, popin 87%"
# 				"windowsOut,    1,     1.49,  linear,       popin 87%"
# 				"windowsMove,   1,     3.5,   easeOutQuint"
# 				"fadeIn,        1,     1.73,  almostLinear"
# 				"fadeOut,       1,     1.46,  almostLinear"
# 				"fade,          1,     3.03,  quick"
# 				"layers,        1,     3.81,  easeOutQuint"
# 				"layersIn,      1,     4,     easeOutQuint, fade"
# 				"layersOut,     1,     1.5,   linear,       fade"
# 				"fadeLayersIn,  1,     1.79,  almostLinear"
# 				"fadeLayersOut, 1,     1.39,  almostLinear"
# 				"workspaces,    1,     3,  easeInOutCubic, slide"
# 				"workspacesIn,  1,     3,  easeInOutCubic, slide"
# 				"workspacesOut, 1,     3,  easeInOutCubic, slide"
# 				"zoomFactor,    1,     4,     quick"
# 			];
# 		};
# 	};
# }
