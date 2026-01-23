{
  gitlabPackages,
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.services.fleet;
in {
  options.services.fleet = {
    enable = lib.mkEnableOption "fleet";
    package = lib.mkPackageOption gitlabPackages.${pkgs.stdenv.hostPlatform.system} "fleet" {};
  };

  config = lib.mkIf cfg.enable {
    environment = {
      systemPackages = [cfg.package];
      etc."default/orbit".source = "${cfg.package}/etc/default/orbit";
    };

    systemd.services.orbit = {
      description = "Orbit osquery";

      wantedBy = ["multi-user.target"];
      after = ["network.target"];

      serviceConfig = {
        ExecStart = "${cfg.package}/bin/orbit";
        ExecStartPre = pkgs.writeShellScript "orbit-init" ''
          mkdir -p /opt/orbit
          cp "${cfg.package}/opt/orbit/certs.pem" \
            "${cfg.package}/opt/orbit/osquery.flags" \
            "${cfg.package}/opt/orbit/tuf-metadata.json" \
            /opt/orbit
          rm -rf /opt/orbit/bin
          ln -sfT "${cfg.package}/opt/orbit/bin" /opt/orbit/bin
        '';

        Environment = "ORBIT_DISABLE_UPDATES=true";
        TimeoutStartSec = 0;
        EnvironmentFile = "/etc/default/orbit";
        Restart = "always";
        RestartSec = 1;
        KillMode = "control-group";
        KillSignal = "SIGTERM";
        CPUQuota = "20%";
      };
    };
  };
}
