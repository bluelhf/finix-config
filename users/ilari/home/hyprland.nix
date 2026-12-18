{ config, lib, pkgs, osConfig, inputs, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;

  terminal = config.local.apps.terminal;
  launcher = config.local.apps.launcher;
  screenshot = config.local.apps.screenshot;
  locker = config.local.apps.locker;
  layout = builtins.toJSON osConfig.local.host.keyboardLayout;
  audio = lib.attrByPath [ "local" "audio" "supportedFeatures" "volumeControl" ] false osConfig;
  audioCmds = osConfig.local.audio.commands;
  display = osConfig.local.host.display;

  transformMap = {
    normal = 0;
    "90" = 1;
    "180" = 2;
    "270" = 3;
    flipped = 4;
    "flipped-90" = 5;
    "flipped-180" = 6;
    "flipped-270" = 7;
  };

  renderMatch =
    m: if m ? connector then m.connector else "desc:${m.description}";

  renderMode =
    m:
    if m ? preferred then
      "preferred"
    else
      "${toString m.custom.width}x${toString m.custom.height}"
      + lib.optionalString (m.custom.refresh != null) "@${toString m.custom.refresh}";

  renderPosition =
    p: if p ? auto then "auto" else "${toString p.coords.x}x${toString p.coords.y}";

  renderScale = s: builtins.toJSON s;

  renderMonitor =
    target: out:
    if !out.enable then
      "hl.monitor({ output = ${builtins.toJSON target}, disabled = true })"
    else
      "hl.monitor({ output = ${builtins.toJSON target}, mode = ${builtins.toJSON (renderMode out.mode)}, position = ${builtins.toJSON (renderPosition out.position)}, scale = ${renderScale out.scale}"
      + lib.optionalString (out.transform != "normal")
        ", transform = ${toString transformMap.${out.transform}}"
      + " })";

  monitorLines = lib.concatStringsSep "\n" (
    (map (out: renderMonitor (renderMatch out.match) out) (lib.attrValues display.outputs))
    ++ [ (renderMonitor "" display.default) ]
  );

  hyprland =
    (wlib.evalModule {
      imports = [ inputs.nix-wrapper-modules.wrapperModules.hyprland ];
      config = {
        package = osConfig.programs.hyprland.package;
        env = config.user.sessionVariables;
        configFile = ''
          local mod = "SUPER"

          ${monitorLines}

          hl.config({
            general = {
              col = {
                active_border = "rgb(b4befe)",
                inactive_border = "rgb(313244)",
              },
            },
            input = { kb_layout = ${layout} },
            ${lib.optionalString display.softwareCursor
              "cursor = { no_hardware_cursors = true },"}
          })

          hl.layer_rule({ match = { namespace = "launcher" }, blur = true, ignore_alpha = 0.5 })

          ${lib.optionalString (terminal != null)
            ''hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd(${builtins.toJSON terminal}))''}

          ${lib.optionalString (launcher != null)
            ''hl.bind(mod .. " + 7", hl.dsp.exec_cmd(${builtins.toJSON launcher}))''}

          ${lib.optionalString (locker != null)
            ''hl.bind(mod .. " + L", hl.dsp.exec_cmd(${builtins.toJSON locker}))''}

          ${lib.optionalString (screenshot != null) ''
            hl.bind("Print",       hl.dsp.exec_cmd(${builtins.toJSON "${screenshot} region"}))
            hl.bind("ALT + Print", hl.dsp.exec_cmd(${builtins.toJSON "${screenshot} screen"}))
          ''}

          hl.bind("ALT + F4", hl.dsp.window.close())
          hl.bind(mod .. " + SHIFT + E", hl.dsp.exit())

          hl.bind(mod .. " + left",  hl.dsp.focus({ direction = "left" }))
          hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
          hl.bind(mod .. " + up",    hl.dsp.focus({ direction = "up" }))
          hl.bind(mod .. " + down",  hl.dsp.focus({ direction = "down" }))

          local TAGS = 10
          for i = 1, TAGS do
            hl.workspace_rule({ workspace = tostring(i), persistent = true })
            hl.bind("CTRL + ALT + " .. (i % 10), hl.dsp.focus({ workspace = tostring(i) }))
          end

          local function move_tag(step)
            return function()
              local ws = hl.get_active_workspace()
              if not ws then return end
              local target = (ws.id - 1 + step) % TAGS + 1
              hl.dispatch(hl.dsp.window.move({ workspace = target, follow = true }))
            end
          end

          hl.bind(mod .. " + SHIFT + right", move_tag(1))
          hl.bind(mod .. " + SHIFT + left",  move_tag(-1))

          hl.bind(mod .. " + SHIFT + space", hl.dsp.window.float({ action = "toggle" }))

          ${lib.optionalString audio ''
            hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(${builtins.toJSON audioCmds.raiseVolume}), { locked = true, repeating = true })
            hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(${builtins.toJSON audioCmds.lowerVolume}), { locked = true, repeating = true })
            hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(${builtins.toJSON audioCmds.toggleMute}), { locked = true })
            hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd(${builtins.toJSON audioCmds.toggleMicMute}), { locked = true })
          ''}

          hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd(${builtins.toJSON "${pkgs.playerctl}/bin/playerctl play-pause"}), { locked = true })
          hl.bind("XF86AudioStop",  hl.dsp.exec_cmd(${builtins.toJSON "${pkgs.playerctl}/bin/playerctl stop"}), { locked = true })
          hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd(${builtins.toJSON "${pkgs.playerctl}/bin/playerctl previous"}), { locked = true })
          hl.bind("XF86AudioNext",  hl.dsp.exec_cmd(${builtins.toJSON "${pkgs.playerctl}/bin/playerctl next"}), { locked = true })

          hl.on("hyprland.start", function()
            ${lib.optionalString (config.local.displaySession.startCommand != null)
              ''hl.exec_cmd(${builtins.toJSON config.local.displaySession.startCommand})''}
          end)

          hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
          hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
        '';
      };
    }).config.wrap { inherit pkgs; };
in
{
  local.displaySession.exportedVariables = [ "HYPRLAND_INSTANCE_SIGNATURE" ];
  local.compositor = {
    name = "hyprland";
    exitCommand =
      "${lib.getExe' osConfig.programs.hyprland.package "hyprctl"} dispatch 'hl.dsp.exit()'";
  };

  user.packages = [ hyprland pkgs.playerctl ];
}
