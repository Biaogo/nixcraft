# NixOS module for the nixcraft `clash-verge-rev` package.
#
# Replaces the `programs.clash-verge` module that was removed from nixpkgs
# together with the package (PR #595497). Upstream 2.6.x ships a privileged
# daemon (`bin/clash-verge-service`) that talks to the GUI over
# /run/clash-verge-service/service.sock and only executes "approved" mihomo
# cores staged under /var/lib/clash-verge-service/cores. It also refuses to
# start unless that state directory is root-owned with mode 0700. The module
# therefore
#   * runs the daemon as a declarative systemd unit (no pkexec installer),
#   * stages the bundled `verge-mihomo` cores into the approved directory at
#     system activation, so the GUI's health probe is green without ever
#     invoking its elevation helpers.
self:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.clash-verge-rev;
  serviceName = "clash-verge-service";
  stateDir = "/var/lib/${serviceName}";

  # Cores the service accepts (allowed names in clash-verge-service-ipc).
  cores = [
    "verge-mihomo"
    "verge-mihomo-alpha"
  ];
in
{
  options.programs.clash-verge-rev = {
    enable = lib.mkEnableOption "Clash Verge Rev";

    package = lib.mkOption {
      type = lib.types.package;
      description = "The clash-verge-rev package to use.";
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.clash-verge-rev;
      defaultText = lib.literalExpression "nixcraft.packages.\${system}.clash-verge-rev";
    };

    serviceMode = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Run the privileged `clash-verge-service` daemon. Required for TUN mode
        (and for the GUI's Service running mode); when disabled the GUI can
        only use its built-in sidecar mode.
      '';
    };

    serviceGroup = lib.mkOption {
      type = lib.types.str;
      default = "wheel";
      description = ''
        Group the service daemon runs under (upstream's installer sets it to
        the invoking user's primary group). It does not change the
        user/group the GUI identifies itself with over the socket.
      '';
    };

    tunMode = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Give the GUI binary `cap_net_admin,cap_net_raw,cap_net_bind_service`
        via a security wrapper, so TUN also works in sidecar mode. Not needed
        with `serviceMode` (the daemon runs as root).
      '';
    };

    autoStart = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Install an XDG autostart entry for Clash Verge Rev.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages =
      [ cfg.package ]
      ++ lib.optional cfg.autoStart (
        pkgs.makeAutostartItem {
          name = "clash-verge";
          package = cfg.package;
        }
      );

    # Sidecar-mode TUN: capabilities on the GUI entry point.
    security.wrappers.clash-verge = lib.mkIf cfg.tunMode {
      owner = "root";
      group = "root";
      capabilities = "cap_net_bind_service,cap_net_raw,cap_net_admin=+ep";
      source = lib.getExe cfg.package;
    };

    # The daemon checks that this tree exists and is root-owned before it
    # does anything (secure_open_directory in clash-verge-service-ipc).
    # `chown -R` also repairs state left by the old nixpkgs 2.5.x package,
    # which used a different owner and layout.
    system.activationScripts.clash-verge-rev = {
      deps = [ "users" ];
      text =
        ''
          install -d -m 0700 -o root -g root ${stateDir} ${stateDir}/cores
          chown -R root:root ${stateDir}
        ''
        + lib.concatStrings (
          map (core: ''
            if [ -x ${cfg.package}/bin/${core} ]; then
              dst=${stateDir}/cores/${core}
              if ! cmp -s ${cfg.package}/bin/${core} "$dst"; then
                cp --preserve=timestamps ${cfg.package}/bin/${core} "$dst.next"
                chown root:root "$dst.next"
                chmod 0550 "$dst.next"
                mv -f "$dst.next" "$dst"
              fi
            fi
          '') cores
        );
    };

    systemd.services.${serviceName} = lib.mkIf cfg.serviceMode {
      description = "Clash Verge Service (privileged core launcher)";
      after = [
        "network-online.target"
        "nftables.service"
        "iptables.service"
      ];
      wants = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${cfg.package}/bin/${serviceName}";
        Group = cfg.serviceGroup;
        Restart = "always";
        RestartSec = 5;
        # Upstream unit template: RuntimeDirectory=clash-verge-service
        # => /run/clash-verge-service (0755), the socket's parent.
        RuntimeDirectory = serviceName;
        RuntimeDirectoryMode = "0755";
      };
    };
  };
}
