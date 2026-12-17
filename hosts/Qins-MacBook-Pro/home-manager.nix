{
  inputs,
  system,
  username,
  hostname,
  ...
}:

{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    # Home Manager now writes ~/.zshrc; move an existing one aside instead of
    # failing activation.
    backupFileExtension = "hm-backup";
    extraSpecialArgs = {
      inherit
        inputs
        system
        username
        hostname
        ;
    };
    users.${username} = import ./home.nix;
  };
}
