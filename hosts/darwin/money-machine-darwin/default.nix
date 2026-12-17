{
  inputs,
  self,
  config,
  pkgs,
  systemName,
  ...
}: let
  commonProxy = "http://127.0.0.1:3128";
  noProxy = "localhost,127.0.0.1";
  caBundlePath = "/Users/Shared/ca_certs/bundle.pem";
in {
  imports = [
    ../../../modules/misc
    ../../../vars
  ];

  launchd.daemons.export-ssl-bundle = {
    script = ''
      mkdir -p /Users/Shared/ca_certs
      /usr/bin/security export -f pemseq -k /Library/Keychains/System.keychain -t certs > /tmp/certs-root.pem
      /usr/bin/security export -f pemseq -k /System/Library/Keychains/SystemRootCertificates.keychain -t certs > /tmp/certs-system.pem
      cat /tmp/certs-root.pem /tmp/certs-system.pem > ${caBundlePath}
      rm -f /tmp/certs-system.pem /tmp/certs-root.pem
    '';

    serviceConfig = {
      RunAtLoad = true;
      KeepAlive = false;
    };
  };

  launchd.user.agents.alpacananca = {
    serviceConfig = {
      ProgramArguments = [
        "${pkgs.alpaca-proxy}/bin/alpaca-proxy"
        "-p"
        "3128"
        "-C"
        "file:///Users/${config.vars.${systemName}.userMapping.mantissa.name}/.config/alpaca/default.pac"
      ];
      KeepAlive = true;
      RunAtLoad = true;
      StandardOutPath = "/Users/${config.vars.${systemName}.userMapping.mantissa.name}/Library/Logs/alpaca.log";
      StandardErrorPath = "/Users/${config.vars.${systemName}.userMapping.mantissa.name}/Library/Logs/alpaca.log";
    };
  };

  nix.settings.ssl-cert-file = caBundlePath;

  environment.variables = {
    NIXOS_SYSTEM_FLAKE_CONFIGURATION = systemName;
    SSL_CERT_FILE = caBundlePath;
  };

  launchd.daemons.nix-daemon.environment = {
    http_proxy = commonProxy;
    HTTP_PROXY = commonProxy;
    https_proxy = commonProxy;
    HTTPS_PROXY = commonProxy;
    all_proxy = commonProxy;
    ALL_PROXY = commonProxy;
    no_proxy = noProxy;
    NO_PROXY = noProxy;
  };

  environment.systemPackages = with pkgs; [
    alpaca-proxy
    coreutils
  ];

  system = {
    primaryUser = config.vars.${systemName}.userMapping.mantissa.name;
    defaults.NSGlobalDomain = {
      InitialKeyRepeat = 25;
      KeyRepeat = 2;
    };
  };
  security.pam.services.sudo_local.touchIdAuth = true;

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 6;
}
