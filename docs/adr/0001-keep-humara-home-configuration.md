# Keep the `humara` Home Manager configuration

`homeConfigurations.humara` in `config/home-manager/flake.nix` has the same modules as `desktop` and differs only in `stateVersion = "25.11"`, the Home Manager release of that machine's first switch. It looks like a duplicate, but it must stay: switching humara to `desktop` would bump its `stateVersion` to 26.11 and change Home Manager's defaults under an existing install. Keep one configuration per `stateVersion` that a machine still runs, and remove `humara` only once no machine switches with it.
