{ config, lib, pkgs, ... }:
let inherit (import ../../system/options.nix) stateVersion;
in {
  imports = [ ./hardware-configuration.nix  ./../shared/configuration.nix];
}
