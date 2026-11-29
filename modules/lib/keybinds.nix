# Renders my.sessionKeybinds (modules/core/sessions.nix) in each compositor's
# key syntax. A binding's key is its modifiers (Super, Ctrl, Alt, Shift) and
# an XKB key name joined with "+", as in "Ctrl+Shift+Alt+R".
{ lib }:

let
  parse =
    bind:
    let
      parts = lib.splitString "+" bind.key;
    in
    {
      mods = lib.init parts;
      key = lib.last parts;
    };

  isLetter = key: lib.stringLength key == 1 && lib.toLower key != lib.toUpper key;

  # The key without modifiers applied, which Sway matches.
  raw = key: if isLetter key then lib.toLower key else key;

  # The key with modifiers applied, which Mango matches: Shift capitalises
  # letters, and Alt turns Print into Sys_Req.
  translated =
    { mods, key }:
    if isLetter key then
      (if lib.elem "Shift" mods then lib.toUpper key else lib.toLower key)
    else if key == "Print" && lib.elem "Alt" mods then
      "Sys_Req"
    else
      key;

  shellCommand = bind: lib.escapeShellArgs bind.command;
in
{
  # --no-warn: replacing a stock bind (Print runs grim) otherwise brings up
  # Sway's "errors in your config file" bar.
  sway =
    bind:
    let
      k = parse bind;
    in
    "bindsym --no-warn ${lib.concatStringsSep "+" (k.mods ++ [ (raw k.key) ])} exec ${shellCommand bind}";

  mango =
    bind:
    let
      k = parse bind;
      mods = map lib.toUpper k.mods;
    in
    "bind=${if mods == [ ] then "NONE" else lib.concatStringsSep "+" mods},${translated k},spawn,${shellCommand bind}";

  # A name/value pair for Umbriel's [keybinds] table, whose key syntax is ours.
  umbriel =
    bind:
    lib.nameValuePair bind.key {
      action = "spawn ${shellCommand bind}";
      repeat = false;
    };

  hyprland =
    bind:
    let
      k = parse bind;
      keys = lib.concatStringsSep " + " (map lib.toUpper k.mods ++ [ k.key ]);
    in
    "hl.bind(${builtins.toJSON keys}, hl.dsp.exec_cmd(${builtins.toJSON (shellCommand bind)}))";

  # niri's key syntax is ours; a binding can name a niri action instead.
  niri =
    bind:
    let
      action =
        if bind.niri != null then
          bind.niri
        else
          "spawn ${lib.concatMapStringsSep " " builtins.toJSON bind.command}";
    in
    "${bind.key} { ${action}; }";
}
