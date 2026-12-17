{ config
, pkgs
, latest
, username ? "bbrockway"
, ...
}:
{

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    keyboard.layout = "uk";
    sessionPath = [
      "$HOME/go/bin"
      "$HOME/scripts"
      "$HOME/.local/bin"
      "/data/gitlab.com/mintel/satoshi/tools/eks-power"
    ];
    sessionVariables = {
      GOBIN = "/home/${username}/go/bin";
      VAGRANT_DEFAULT_PROVIDER = "libvirt";
      XCURSOR_THEME = "BreezeX-Dark";
      XCURSOR_SIZE = "28";
      XCURSOR_PATH = "/home/${username}/.local/share/icons:/usr/share/icons:/usr/share/pixmaps";
    };
  };

  # Login-manager and systemd user services (e.g. Hyprland) read this environment,
  # not the shell's. Keep in sync with home.sessionVariables above.
  systemd.user.sessionVariables = {
    XCURSOR_THEME = "BreezeX-Dark";
    XCURSOR_SIZE = "28";
    XCURSOR_PATH = "/home/${username}/.local/share/icons:/usr/share/icons:/usr/share/pixmaps";
  };

  # GTK apps do not support server-side cursors, so they fall back to XCursor. The wiki says to
  # set the GNOME cursor theme and size too: https://wiki.hypr.land/hypr-ecosystem/user/hyprcursor/#important-notes
  dconf.settings."org/gnome/desktop/interface" = {
    cursor-theme = "BreezeX-Dark";
    cursor-size = 28;
  };

  # Terminal font matches waybar (Ubuntu, 14px). Kitty needs a monospace face, so this is
  # Ubuntu Mono (the Ubuntu family's monospace design), not proportional Ubuntu.
  # programs.kitty also installs kitty, so it is not listed in modules/hyprland.nix.
  programs.kitty = {
    enable = true;
    font = {
      name = "Ubuntu Mono";
      size = 11;
    };
    settings = {
      window_padding_width = 5;
      # Same as the waybar background (modules/waybar.nix: window#waybar).
      # 1.0 is opaque. Needs a compositor, which Hyprland provides.
      background_opacity = "0.75";

      # Afterglow colour scheme (https://github.com/dexpota/kitty-themes/blob/master/themes/Afterglow.conf).
      background = "#202020";
      color0 = "#151515";
      color1 = "#ac4142";
      color2 = "#7e8d50";
      color3 = "#e5b566";
      color4 = "#6c99ba";
      color5 = "#9e4e85";
      color6 = "#7dd5cf";
      color7 = "#d0d0d0";
      color8 = "#505050";
      color9 = "#ac4142";
      color10 = "#7e8d50";
      color11 = "#e5b566";
      color12 = "#6c99ba";
      color13 = "#9e4e85";
      color14 = "#7dd5cf";
      color15 = "#f5f5f5";
      cursor = "#d0d0d0";
      foreground = "#d0d0d0";
      selection_background = "#303030";
      selection_foreground = "#202020";
    };
  };

  # Ported from the hand-edited ~/.profile (Ubuntu default plus PATH blocks).
  # Replaces the unmanaged file on switch; run with `-b backup` so the original is kept.
  home.file.".profile".source = ./dotfiles/profile;

  home.packages = with pkgs; [
    # Ubuntu Mono for kitty (and Ubuntu for GTK). On macOS, Home Manager copies home.packages
    # fonts into ~/Library/Fonts/HomeManager, so this also works there.
    ubuntu-font-family

    # AWS / Azure
    aws-nuke
    latest.awscli2
    latest.azure-cli

    # Languages
    latest.cue
    latest.d2
    go
    jsonnet
    nodejs

    # Tools
    latest.anki
    latest.claude-code
    latest.devbox
    direnv
    envsubst
    gita
    github-cli
    glab
    go-task
    hadolint
    jq
    latest.joplin-desktop
    latest.nixd
    latest.obsidian
    latest.pre-commit
    terraform
    uv
    # Nix vscode needs an AppArmor profile on Ubuntu 24.04; see home-manager docs / local AppArmor setup.
    latest.vsce # Visual Studio Code Extension Manager
    whois
    wireshark
    yq-go

    # Kubernetes
    k9s
    kubectl
    kubectx
    kubernetes-helm
    stern
    latest.telepresence2
    latest.velero

    # Sway / Wayland
    grim
    slurp
    swappy
    wl-clipboard
  ];

  xdg = {
    enable = true;
    autostart.enable = true;
    mime.enable = true;
  };

  programs.git = {
    enable = true;
    ignores = [
      ".direnv/"
      ".idea/"
      ".venv/"
      ".planfile"
    ];
    settings = {
      diff.submodule = "log";
      filter.lfs = {
        smudge = "git-lfs smudge -- %f";
        process = "git-lfs filter-process";
        required = true;
        clean = "git-lfs clean -- %f";
      };
      init.defaultBranch = "main";
      pull.rebase = false;
      status.submoduleSummary = true;
      user.email = "bbrockway@mintel.com";
      user.name = "Bobby Brockway";
    };
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.mise = {
    enable = true;
    enableZshIntegration = true;
    # Stable nixpkgs (release-25.11) ships mise 2025.11.7, which predates the
    # aqua backend reading .mise.backend markers - aqua-installed tools
    # (tflint, terraform-docs, ...) end up with broken PATH entries.
    package = latest.mise;
  };

  programs.password-store = {
    enable = true;
    settings = {
      PASSWORD_STORE_DIR = "/data/gitlab.com/mintel/infra/secret-store-v1";
    };
  };

  programs.zsh = {
    enable = true;
    # Adopt the 26.05 default: config lives in ~/.config/zsh (ZDOTDIR), ~/.zshenv sources it.
    dotDir = "${config.xdg.configHome}/zsh";
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    dirHashes = {
      mintel = "/data/gitlab.com/mintel";
      satoshi = "/data/gitlab.com/mintel/satoshi";
    };
    sessionVariables = {
      EDITOR = "vim";
    };
    initContent = ''
      bindkey "^[[1;5D" backward-word      # CTRL+LeftArrow
      bindkey "^[[1;5C" forward-word       # CTRL+RightArrow
      bindkey "^H"      backward-kill-word # CTRL+Backspace
      bindkey "^[[3;5~" kill-word          # CTRL+Delete
      
      # PROMPT MANIPULATION
      PROMPT='%{$fg_bold[green]%}''${AWS_VAULT}%{''$reset_color%}''${ret_status} %{''$fg[cyan]%}%~%{''$reset_color%} ''$(git_prompt_info) ''$(kube_ps1)
      ''$ '

      # AWS PROFILE LOGIN
      if [ -n "''$AWS_PROFILE" ]; then
        export PROMPT="''$(tput setab 1)<<''${AWS_PROFILE}>>''$(tput sgr0) ''${PROMPT}"
        aws sso login --profile "''$AWS_PROFILE"
        export AWS_ROLE_ARN=''$(aws sts get-caller-identity | jq -r .Arn)
        export AWS_PAGER=""
      fi

      # initialise completions with ZSH's compinit
      autoload -Uz compinit && compinit

      # SSH KEYS (skip without an agent, e.g. plain `vagrant ssh`)
      if [[ -n "''${SSH_AUTH_SOCK:-}" ]] && [[ -f "''${HOME}/.ssh/id_rsa" ]]; then
        if ! ssh-add -l 2>/dev/null | grep -qF "''${HOME}/.ssh/id_rsa"; then
          ssh-add "''${HOME}/.ssh/id_rsa" 2>/dev/null || true
        fi
      fi
    '';
    shellAliases = {
      # apt
      apti = "sudo apt install ";
      aptl = "sudo apt list ";
      aptlu = "sudo apt list --upgradable ";
      aptr = "sudo apt remove ";
      aptud = "sudo apt update ";
      aptug = "sudo apt upgrade ";

      # aws
      ae = "aws_env ";

      # general
      dirs = "dirs -v";
      ll = "ls -l";
      setclip = "wl-copy";
      getclip = "wl-paste";

      # kubernetes
      kc = "kubectx ";

      # terragrunt
      tga = "terragrunt apply --terragrunt-no-auto-init";
      tgap = "terragrunt apply planfile --terragrunt-no-auto-init";
      tgaa = "terragrunt run-all apply --terragrunt-parallelism 4 --terragrunt-no-auto-init";
      tgaap = "terragrunt run-all apply planfile --terragrunt-parallelism 4 --terragrunt-no-auto-init";
      tgaau = "terragrunt run-all apply --terragrunt-source-update --terragrunt-parallelism 4 --terragrunt-no-auto-init";
      tgd = "terragrunt destroy --terragrunt-no-auto-init";
      tgda = "terragrunt run-all destroy --terragrunt-parallelism 4 --terragrunt-no-auto-init";
      tgdau = "terragrunt run-all destroy --terragrunt-source-update --terragrunt-parallelism 4 --terragrunt-no-auto-init";
      tgdu = "terragrunt destroy --terragrunt-source-update --terragrunt-no-auto-init";
      tgi = "terragrunt init -upgrade";
      tgia = "terragrunt run-all init -upgrade --terragrunt-parallelism 4";
      tgo = "terragrunt output --terragrunt-no-auto-init";
      tgp = "terragrunt plan -out=planfile --terragrunt-no-auto-init";
      tgpa = "terragrunt run-all plan -out=planfile --terragrunt-parallelism 4 --terragrunt-no-auto-init";
      tgpau = "terragrunt run-all plan -out=planfile --terragrunt-source-update --terragrunt-parallelism 4 --terragrunt-no-auto-init";
      tgpu = "terragrunt plan -out=planfile --terragrunt-source-update --terragrunt-no-auto-init";
      tgr = "terragrunt refresh --terragrunt-no-auto-init";
      tgs = "terragrunt show -json planfile --terragrunt-no-auto-init | jq . | less";
      tgt = "terragrunt taint --terragrunt-no-auto-init";
    };
    siteFunctions = {
      aws_env = ''
        AWS_PROFILE="$1" zsh
      '';
      adecode = ''
        aws sts decode-authorization-message --encoded-message="$1" --query="DecodedMessage" --output="text" | jq .
      '';
      hcpop = ''
        local CMD; CMD="$1"; shift
        case "$CMD" in
          rerun)
            local NAMESPACE MODULE
            while [[ $# -gt 0 ]]; do
              case "$1" in
                -n)
                  NAMESPACE="$2"
                  shift 2
                  ;;
                -*)
                  echo "Unknown option: $1" >&2
                  return 1
                  ;;
                *)
                  MODULE="$1"
                  shift
                  ;;
              esac
            done
            if [[ -z $NAMESPACE || -z $MODULE ]]; then
              echo "Usage: hcpop rerun -n <namespace> <module>" >&2
              return 1
            fi
            kubectl -n "$NAMESPACE" patch module.app.terraform.io "$MODULE" \
              --type=merge --patch '{"spec":{"restartedAt":"'"$(date -u -Iseconds)"'"}}'
            ;;
          *)
            echo "Usage: hcpop <rerun> ..." >&2
            return 1
            ;;
        esac
      '';
      tgau = ''
        rm -rf .terragrunt-cache && terragrunt init -upgrade && terragrunt apply --terragrunt-no-auto-init
      '';
      tgclean = ''
        if [[ -z $1 ]]; then
          echo "ERROR: Must provide path"
          exit 1
        else
          find $1 -type d -regex ".*\.terra\(form\|grunt-cache\)" -exec rm -rf {} \;
        fi
      '';
      selfheal = ''
        local STATUS; STATUS=$1; shift
        local APP_NAMES; APP_NAMES=( "$@" )
        local onJSON; onJSON='{"spec": {"syncPolicy": {"automated":{"allowEmpty": false, "prune": true, "selfHeal": true}}}}'
        local offJSON; offJSON='{"spec": {"syncPolicy": null}}'

        if [[ $STATUS == off ]]; then
            kubectl patch -n argocd app argocd-bootstrap --patch "''${offJSON}" --type merge
            for APP_NAME in "''${APP_NAMES[@]}"; do
              kubectl patch -n argocd app "$APP_NAME" --patch "''${offJSON}" --type merge
            done
        elif [[ $STATUS == on ]]; then
          if [[ ''${#APP_NAMES[@]} -eq 0 ]]; then
            kubectl patch -n argocd app argocd-bootstrap --patch "''${onJSON}" --type merge
          else
            for APP_NAME in "''${APP_NAMES[@]}"; do
              kubectl patch -n argocd app "$APP_NAME" --patch "''${onJSON}" --type merge
            done
          fi
        else
          echo "first argument should be \"off\" or \"on\""
          exit
        fi
      '';
    };
    oh-my-zsh = {
      enable = true;
      custom = "/home/${username}/.oh-my-zsh/custom";
      plugins = [
        "aws"
        "direnv"
        "git"
        "kube-ps1"
        "kubectl"
        "timer"
      ];
      theme = "robbyrussell";
    };
  };

  # This value determines the home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update home Manager without changing this value. See
  # the home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "25.11";

  # Let home-manager install and manage itself
  programs.home-manager.enable = true;
}
