{ pkgs, wlib, ... }:
{}
# wlib.wrapEmacs {
#   package = pkgs.emacs;

#   # Nix üzerinden harici Emacs paketi yüklemiyoruz (Elpaca yönetecek)
#   emacsPackages = ps: [ ];

#   # early-init.el dosyasından okur
#   earlyConfigFile = builtins.readFile ./early-init.el;

#   # init.el dosyasından okur
#   configFile = builtins.readFile ./init.el;
# }
