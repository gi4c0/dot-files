{
  description = "NAS Nix";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";

    # KOReader reading-progress sync server (services.kosync)
    kosync.url = "git+https://codeberg.org/cmooon/kosync";
    kosync.inputs.nixpkgs.follows = "nixpkgs";

    # Telegram music download bot (services.music-bot)
    music-bot.url = "git+ssh://git@github.com/gi4c0/music_bot?ref=master";
    music-bot.inputs.nixpkgs.follows = "nixpkgs";

    # Spend Tracker sync backend (services.spend-tracker)
    spend-tracker.url = "git+ssh://git@github.com/gi4c0/family_app?ref=main&dir=backend";
    spend-tracker.inputs.nixpkgs.follows = "nixpkgs";

    # Client photo gallery (services.photo-gallery + frontend package)
    photo-gallery.url = "git+ssh://git@github.com/gi4c0/photo-gallery?ref=main";
    photo-gallery.inputs.nixpkgs.follows = "nixpkgs";

    # BrainRAM sync server (services.brainram)
    brainram.url = "git+ssh://git@github.com/gi4c0/BrainRAM?ref=main&dir=backend";
    brainram.inputs.nixpkgs.follows = "nixpkgs";

    # Shared shopping list (services.groceries)
    groceries.url = "git+ssh://git@github.com/gi4c0/groceries?ref=main";
    groceries.inputs.nixpkgs.follows = "nixpkgs";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Uncomment if you later need unstable packages (e.g. latest Neovim):
    # nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, sops-nix, home-manager, kosync, ... }@inputs: {
    # Change 'nas' to this machine's hostname if you rename it.
    nixosConfigurations.nas = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      # Pass 'inputs' through so configuration.nix can use 'inputs.*'.
      specialArgs = { inherit inputs; };

      modules = [
        ./configuration.nix
        ./apps/nextcloud.nix
        ./apps/immich.nix
        ./apps/navidrome.nix
        ./apps/books.nix
        ./apps/jellyfin.nix
        # ./apps/teslamate.nix # disabled: constant Postgres writes to the HDDs; data kept in /mnt/storage/teslamate
        ./apps/music-bot.nix
        ./apps/rtorrent.nix
        ./apps/spend-tracker.nix
        ./apps/photo-gallery.nix
        ./apps/brainram.nix
        ./apps/groceries.nix
        ./modules/ugos-protection.nix
        ./modules/fan-control.nix
        kosync.nixosModules.x86_64-linux.default
        inputs.music-bot.nixosModules.default
        inputs.spend-tracker.nixosModules.default
        inputs.photo-gallery.nixosModules.default
        inputs.brainram.nixosModules.default
        inputs.groceries.nixosModules.default
        sops-nix.nixosModules.sops
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.nas = import ./home.nix;
          home-manager.extraSpecialArgs = { inherit inputs; };
        }
      ];
    };
  };
}
