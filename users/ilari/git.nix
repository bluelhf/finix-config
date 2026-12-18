{ config, pkgs, ... }:

{
  imports = [ ./home/dev/git-identity.nix ];

  user.packages = [ pkgs.git-lfs ];

  local.git = {
    identity = {
      name = "Ilari Suhonen";
      email = "ilari.suhonen@gmail.com";
      signingKey = "${config.user.homeDirectory}/.ssh/id_ed25519";
    };

    # same filters `git lfs install` would write to the global config,
    # so LFS works through the wrapped git without a per-user install step
    settings.filter.lfs = {
      required = true;
      clean = "git-lfs clean -- %f";
      smudge = "git-lfs smudge -- %f";
      process = "git-lfs filter-process";
    };
  };
}
