{
  config,
  pkgs,
  inputs,
  ...
}:

let
  themeLinks =
    theme:
    let
      cfg = "~/NixOS/Config";
    in
    {
      "kitty/theme.conf" = "${cfg}/kitty/themes/${theme}.conf";
      "cava/config" = "${cfg}/cava/config-${theme}";
      "sptlrx/config.yaml" = "${cfg}/sptlrx/config-${theme}.yaml";
      "fastfetch/config.jsonc" = "${cfg}/fastfetch/config-${theme}.jsonc";
      "fastfetch/work.jsonc" = "${cfg}/fastfetch/work-${theme}.jsonc";
      "hypr/looknfeel.lua" = "${cfg}/hypr/looknfeel-${theme}.lua";
      "niri/looknfeel.kdl" = "${cfg}/niri/looknfeel-${theme}.kdl";
    };
in
{
  home.username = "naxce";
  home.homeDirectory = "/home/naxce";

  imports = [
    # inputs.frepo.homeManagerModules.sylvaris
    inputs.sylvaris.homeManagerModules.sylvaris
    ./Modules/home/browsers.nix
  ];

  programs.sylvaris = {
    enable = true;
    defaultViewer = true;
    defaultFileManager = true;
    defaultArchiveManager = true;
    settings = {
      themeStateFile = "~/.cache/control-center/theme";
      avatar = "~/Pictures/wallpapers/avatar.png";
      plugins.enabled = {
        diver = true;
        airpods = true;
        rgb = true;
      };
    };
    themes = {
      noir = {
        name = "Noir";
        links = themeLinks "noir";
        description = "Monochrome black & white";
        wallpaper = "~/Pictures/wallpapers/noir.png";
        colors = {
          base = "#050505";
          surface = "#161616";
          accent = "#e8e8e8";
          accentHi = "#ffffff";
          accentDeep = "#8c8c8c";
          onAccent = "#050505";
          text = "#e8e8e8";
          textDim = "#9a9a9a";
          textSoft = "#dcdcdc";
          danger = "#e06c5a";
        };
        alpha = {
          surface = 0.72;
          glass = 0.62;
          line = 0.16;
          tint = 0.08;
        };
      };
      dachshund = {
        name = "Dachshund";
        links = themeLinks "dachshund";
        description = "Warm browns & tan";
        wallpaper = "~/Pictures/wallpapers/dachshund.png";
        workspaceIcon = "paw";
        colors = {
          base = "#181310";
          surface = "#281f1a";
          accent = "#c9702f";
          accentHi = "#e0955c";
          accentDeep = "#a85c32";
          onAccent = "#181310";
          text = "#e7dac6";
          textDim = "#b2967b";
          textSoft = "#d3b9a1";
          danger = "#d9674a";
        };
        alpha = {
          surface = 0.72;
          glass = 0.62;
          line = 0.16;
          tint = 0.08;
        };
      };
      scarlett = {
        name = "Scarlett";
        links = themeLinks "scarlett";
        description = "Deep wine & burgundy";
        wallpaper = "~/Pictures/wallpapers/scarlett.png";

        colors = {
          base = "#16070D";
          surface = "#2A101B";
          accent = "#9B1743";
          accentHi = "#D52B5C";
          accentDeep = "#700D32";
          onAccent = "#FFF0F4";
          text = "#FFE8EF";
          textDim = "#D08A9F";
          textSoft = "#F0BCCC";
          danger = "#F05B65";
        };

        alpha = {
          surface = 0.72;
          glass = 0.62;
          line = 0.16;
          tint = 0.08;
        };
      };
      kitten = {
        name = "Kitten";
        links = themeLinks "kitten";
        description = "Soft purple, with cat ears on every workspace";
        wallpaper = "~/Pictures/wallpapers/kitten.png";
        workspaceIcon = "cat";
        colors = {
          base = "#110d17";
          surface = "#1d1726";
          accent = "#a987e8";
          accentHi = "#c8aef8";
          accentDeep = "#8058c0";
          onAccent = "#110d17";
          text = "#f0eafa";
          textDim = "#a597c0";
          textSoft = "#d9ccec";
          danger = "#ee6f86";
        };
        alpha = {
          surface = 0.72;
          glass = 0.62;
          line = 0.16;
          tint = 0.08;
        };
      };
    };
  };
  programs.home-manager.enable = true;
  home.preferXdgDirectories = true;

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  home.pointerCursor = {
    enable = true;
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 5;
    gtk.enable = true;
    x11.enable = true;
  };

  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
  };

  home.sessionVariables = {
    GTK_THEME = "adw-gtk3-dark";
  };

  xdg.configFile."gtk-3.0/settings.ini".text = ''
    [Settings]
    gtk-application-prefer-dark-theme=1
  '';
  xdg.configFile."gtk-4.0/settings.ini".text = ''
    [Settings]
    gtk-application-prefer-dark-theme=1
  '';

  # cmd=${pkgs.writeShellScript "sylvaris-choose" ''exec ${inputs.frepo.packages.${pkgs.system}.sylvaris}/bin/sylvaris choose "$@"''}
  xdg.configFile."xdg-desktop-portal-termfilechooser/config".text = ''
    [filechooser]
    cmd=${pkgs.writeShellScript "sylvaris-choose" ''exec ${inputs.sylvaris.packages.${pkgs.system}.sylvaris}/bin/sylvaris choose "$@"''}
    default_dir=$HOME
    create_help_file=0
    open_mode=suggested
    save_mode=suggested
  '';

  fonts.fontconfig = {
    enable = true;

    defaultFonts = {
      sansSerif = [
        "Inter"
        "Apple Color Emoji"
      ];
      serif = [
        "Inter"
        "Apple Color Emoji"
      ];
      monospace = [
        "JetBrainsMono Nerd Font"
        "JetBrains Mono"
        "Apple Color Emoji"
      ];
      emoji = [ "Apple Color Emoji" ];
    };
  };

  xdg.configFile."fontconfig/conf.d/10-emoji.conf".text =
    let
      others = [
        "Noto Color Emoji"
        "Noto Emoji"
        "Twemoji"
        "Twemoji Mozilla"
        "Twitter Color Emoji"
        "Twemoji Color Emoji"
        "Segoe UI Emoji"
        "EmojiOne Color"
        "JoyPixels"
        "Blobmoji"
      ];
      generic = {
        sans-serif = config.fonts.fontconfig.defaultFonts.sansSerif;
        serif = config.fonts.fontconfig.defaultFonts.serif;
        monospace = config.fonts.fontconfig.defaultFonts.monospace;
      };
      strings = pkgs.lib.concatMapStrings (family: "<string>${family}</string>");
      fallback = name: families: ''
        <match target="pattern">
          <test name="family" qual="any"><string>${name}</string></test>
          <edit name="family" mode="append" binding="strong">${strings families}</edit>
        </match>
      '';
      remap = family: ''
        <match target="pattern">
          <test name="family" qual="any"><string>${family}</string></test>
          <edit name="family" mode="assign" binding="strong"><string>Apple Color Emoji</string></edit>
        </match>
      '';
    in
    ''
      <?xml version="1.0"?>
      <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
      <fontconfig>
        <selectfont>
          <rejectfont>
            ${pkgs.lib.concatMapStrings (family: "<pattern><patelt name=\"family\"><string>${family}</string></patelt></pattern>") others}
          </rejectfont>
        </selectfont>
        <alias>
          <family>emoji</family>
          <prefer><family>Apple Color Emoji</family></prefer>
        </alias>
        <match target="pattern">
          <test name="family" qual="any"><string>emoji</string></test>
          <edit name="family" mode="prepend" binding="strong"><string>Apple Color Emoji</string></edit>
        </match>
        ${pkgs.lib.concatMapStrings remap others}
        ${pkgs.lib.concatStrings (pkgs.lib.mapAttrsToList fallback generic)}
      </fontconfig>
    '';

  xdg.desktopEntries."zen-beta" = {
    name = "Zen Browser";
    genericName = "Web Browser";
    exec = "zen-beta %U";
    icon = "/home/naxce/NixOS/Pictures/logos/Zen.png";
    terminal = false;
    categories = [
      "Network"
      "WebBrowser"
    ];
    mimeType = [
      "text/html"
      "text/xml"
      "application/xhtml+xml"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
    ];
  };

  xdg.desktopEntries.vortex = {
    name = "Vortex";
    genericName = "Mod Manager";
    exec = "vortex %u";
    icon = "/data/Gaming/Vortex/vortex.png";
    terminal = false;
    categories = [ "Game" ];
    mimeType = [ "x-scheme-handler/nxm" ];
  };

  xdg.desktopEntries.ferry = {
    name = "Ferry";
    genericName = "Messenger";
    exec = "ferry %U";
    icon = "/data/Coding/Linux/Ferry/ferry.svg";
    terminal = false;
    categories = [
      "Network"
      "InstantMessaging"
    ];
    settings.StartupWMClass = "ferry";
  };

  xdg.mimeApps.defaultApplications."x-scheme-handler/nxm" = "vortex.desktop";

  home.packages = [
    inputs.frepo.packages.${pkgs.system}.fatest
    inputs.frepo.packages.${pkgs.system}.codedesk
    inputs.deadlock-plus.packages.${pkgs.system}.default
    inputs.frepo.packages.${pkgs.system}.tempinfocli
    inputs.frepo.packages.${pkgs.system}.archon

    (pkgs.writeShellScriptBin "vortex" ''
      export WINEPREFIX=/data/Gaming/Vortex/pfx
      export WINEDEBUG=-all
      case "$1" in nxm://*) set -- -d "$1" ;; esac
      exec ${pkgs.wineWow64Packages.stable}/bin/wine 'C:\Program Files\Vortex\Vortex.exe' "$@"
    '')

    (pkgs.writeShellScriptBin "kwork" ''
      exec ${pkgs.kitty}/bin/kitty \
        --class kitty-work \
        --name kitty-work \
        --config "$HOME/.config/kitty/work.conf" \
        "$@"
    '')

    (pkgs.writeShellScriptBin "hotkeys" ''
      export PATH="${pkgs.fzf}/bin:${pkgs.util-linux}/bin:$PATH"
      exec "$HOME/NixOS/Scripts/hotkeys.sh"
    '')

    (pkgs.writeShellScriptBin "ferry" ''
      exec /data/Coding/Linux/Ferry/ferry "$@"
    '')
  ];

  home.file.".config/cava/shaders".source = ./Config/cava/shaders;
  home.file.".config/cava/themes".source = ./Config/cava/themes;
  home.file.".config/kitty/kitty.conf".source = ./Config/kitty/kitty.conf;
  home.file.".config/kitty/work.conf".source = ./Config/kitty/work.conf;
  home.file.".config/kitty/sys_info.sh".source = ./Config/kitty/sys_info.sh;
  home.file.".config/kitty/weather.sh".source = ./Config/kitty/weather.sh;
  home.file.".config/kitty/themes".source = ./Config/kitty/themes;
  home.file.".config/nvim".source = ./Config/nvim;
  home.file.".config/hypr/autostart.lua".source = ./Config/hypr/autostart.lua;
  home.file.".config/hypr/binds.lua".source = ./Config/hypr/binds.lua;
  home.file.".config/hypr/canvas.lua".source = ./Config/hypr/canvas.lua;
  home.file.".config/hypr/hyprland.lua".source = ./Config/hypr/hyprland.lua;
  home.file.".config/hypr/input.lua".source = ./Config/hypr/input.lua;
  home.file.".config/hypr/monitors.lua".source = ./Config/hypr/monitors.lua;
  home.file.".config/hypr/windowrules.lua".source = ./Config/hypr/windowrules.lua;

  home.file.".config/hypr/hypridle.conf".source = ./Config/hypr/hypridle.conf;

  home.activation.hyprLocalOverrides = config.lib.dag.entryAfter [ "writeBoundary" ] ''
    localDir="$HOME/.config/hypr/local"
    $DRY_RUN_CMD mkdir -p "$localDir"
    for f in monitors.lua looknfeel.lua input.lua gaming.lua; do
      if [ ! -e "$localDir/$f" ]; then
        $DRY_RUN_CMD touch "$localDir/$f"
      fi
    done
  '';

  home.file.".config/niri/config.kdl".source = ./Config/niri/config.kdl;

  home.file.".config/GIMP".source = ./Config/gimp;

  home.file.".config/sway".source = ./Config/sway;

  home.file.".config/MangoHud".source = ./Config/mangohud;

  home.file."Pictures/wallpapers".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/NixOS/Pictures/wallpapers";
  home.file."Pictures/Screenshots/.keep".text = "";

  xdg.configFile."mimeapps.list".force = true;
  xdg.dataFile."applications/mimeapps.list".force = true;

  xdg.mimeApps.enable = true;

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    extraPackages = with pkgs; [
      ripgrep
      fd
      lazygit
      stylua
      shfmt
      unzip
      gnutar
      gcc
      tree-sitter
      nil
    ];
  };

  programs.bat = {
    enable = true;
    config = {
      theme = "ansi";
      style = "numbers,changes,header";
    };
  };

  programs.starship = {
    enable = true;
    settings = builtins.fromTOML (builtins.readFile ./Config/starship/starship.toml);
  };

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    enableCompletion = true;

    history = {
      size = 50000;
      save = 50000;
      path = "${config.xdg.dataHome}/zsh/history";
      ignoreDups = true;
      ignoreSpace = true;
      share = true;
    };

    initContent = ''
      mkdir -p ~/.local
      npm config set prefix "$HOME/.local"
      export PATH="$HOME/.local/bin:$PATH"

      bindkey -v
      export KEYTIMEOUT=15

      autoload -Uz up-line-or-search down-line-or-search
      zle -N up-line-or-search
      zle -N down-line-or-search
      bindkey '^[[A' up-line-or-search
      bindkey '^[[B' down-line-or-search
      bindkey -M vicmd '^[[A' up-line-or-search
      bindkey -M vicmd '^[[B' down-line-or-search

      zstyle ':completion:*' menu no
      zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always --icons=always $realpath'
      zstyle ':fzf-tab:complete:(nvim|cat|bat):*' fzf-preview 'bat --color=always --style=numbers --line-range=:100 $realpath 2>/dev/null || eza -1 --color=always --icons=always $realpath'
      zstyle ':fzf-tab:*' switch-group ',' '.'
      zstyle ':fzf-tab:*' fzf-flags '--color=fg:#e8e8e8,bg:#000000,hl:#ffffff' '--color=fg+:#ffffff,bg+:#1a1a1a,hl+:#ffffff' '--color=border:#4d4d4d,prompt:#ffffff,pointer:#ffffff'

      clear
      fastfetch --config "$HOME/.config/fastfetch/work.jsonc" 2>/dev/null

      eval "$(zoxide init zsh)"
    '';

    plugins = [
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
    ];

    shellAliases = {
      robot = "sudo systemctl reboot";
      komasz = "sudo systemctl poweroff";
      israel = "sudo sh -c 'echo 1 > /proc/sys/kernel/sysrq' && echo c | sudo tee /proc/sysrq-trigger";

      wipe = ''reset && fastfetch --config "$HOME/.config/fastfetch/work.jsonc"'';

      cmatrix = "cmatrix -C white";

      nixall = ''wipe && ~/NixOS/Scripts/nixflow.sh all'';

      nixtest = ''wipe && ~/NixOS/Scripts/nixflow.sh test'';

      nixos = ''wipe && ~/NixOS/Scripts/nixflow.sh os'';

      nixup = ''wipe && ~/NixOS/Scripts/nixflow.sh up'';

      nixbuild = ''wipe && ~/NixOS/Scripts/nixflow.sh build'';

      nixhome = ''wipe && ~/NixOS/Scripts/nixflow.sh home'';

      ap = ''
        wipe
        bluetoothctl connect 74:3F:8E:90:8E:4B
      '';

      hl = ''
        wipe
        start-hyprland
      '';

      wdr = ''
        wipe
        sudo systemctl restart waydroid-container
        waydroid session start
      '';

      wdrui = ''
        wipe
        waydroid show-full-ui
      '';

      sw = ''
        wipe
        sway
      '';

      nr = ''
        wipe
        niri
      '';

      hoioff = ''
        wipe
        DIR="/data/Gaming/Steam/steamapps/common/Hearts of Iron IV"
        [ -f "$DIR/cream_api.ini" ] && mv "$DIR/cream_api.ini" "$DIR/cream_api.ini.bak"
        if [ -f "$DIR/libsteam_api_o.so" ]; then
          mv "$DIR/libsteam_api.so" "$DIR/libsteam_api.so.bak"
          mv "$DIR/libsteam_api_o.so" "$DIR/libsteam_api.so"
        fi
      '';

      hoion = ''
        wipe
        DIR="/data/Gaming/Steam/steamapps/common/Hearts of Iron IV"
        [ -f "$DIR/cream_api.ini.bak" ] && mv "$DIR/cream_api.ini.bak" "$DIR/cream_api.ini"
        if [ -f "$DIR/libsteam_api.so.bak" ]; then
          mv "$DIR/libsteam_api.so" "$DIR/libsteam_api_o.so"
          mv "$DIR/libsteam_api.so.bak" "$DIR/libsteam_api.so"
        fi
      '';

      nixhypr = ''
        wipe
        nixhome
        hyprctl reload
        hyprctl configerrors
      '';

      nixsway = ''
        wipe
        nixhome
        swaymsg reload
      '';

      nixniri = ''
        wipe
        nixhome
        niri-cli validate
      '';

      nixclean = ''
        wipe
        sudo nix-collect-garbage -d
        nix-collect-garbage -d
      '';

      nixdev = ''
        wipe
        nix develop
      '';

      fm = "sylvaris files open .";

      niritest = ''
        wipe
        niri-cli validate -c ~/NixOS/Config/niri/config.kdl
      '';

      niriout = "niri-cli msg outputs";
      niriws = "niri-cli msg workspaces";
      niriwin = "niri-cli msg windows";
      nirikeys = "niri-cli msg keyboard-layouts";

      sylweb = ''
        (
          cd /data/Coding/Linux/Sylvaris &&
          nix develop -c node site/build.mjs --strict &&
          rsync -av --delete --chown=www:www --exclude .user.ini --exclude .well-known --exclude .htaccess site/dist/ root@107.173.203.196:/www/wwwroot/sylvaris/
        )
      '';

      fatrainerweb = ''
        (
          cd "/data/Coding/Games/Dying Light/FaTrainer" &&
          rsync -av --delete --chown=www:www --exclude .user.ini --exclude .well-known --exclude .htaccess --exclude .gitignore site/ root@107.173.203.196:/www/wwwroot/fatrainer/
        )
      '';

      vmkali = "~/NixOS/Scripts/vm-mount.sh on kali";
      vmwin = "~/NixOS/Scripts/vm-mount.sh on win11";
      vmoff = "[[ $PWD != /mnt/vm-* ]] || cd ~; ~/NixOS/Scripts/vm-mount.sh off kali; ~/NixOS/Scripts/vm-mount.sh off win11";

      gaming = "sylvaris set performance true";
      ungaming = "sylvaris set performance false";

      v = "nvim";
      vim = "nvim";
      lg = "lazygit";

      ls = "eza --icons=always --group-directories-first";
      ll = "eza --icons=always --group-directories-first -l --git";
      la = "eza --icons=always --group-directories-first -la --git";
      lt = "eza --icons=always --group-directories-first --tree --level=2";
      cat = "bat --style=plain --paging=never";
    };
  };

  home.sessionVariables = {
    SHELL = "${pkgs.zsh}/bin/zsh";
  };

  home.stateVersion = "26.11";
}
