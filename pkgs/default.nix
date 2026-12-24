# Local packages, exposed as `overlays.default` and `packages.<system>`.
{ lib, callPackage }:
lib.packagesFromDirectoryRecursive {
  inherit callPackage;
  directory = ./by-name;
}
