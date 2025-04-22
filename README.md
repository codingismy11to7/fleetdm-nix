# gitlab-team-nix

## Usage

1. Add flake as input:
   ```nix
   gitlab-team-nix = {
       url = "gitlab:proglottis/gitlab-team-nix";
       inputs.nixpkgs.follows = "nixpkgs";
   };
   ```

2. Import module:
   ```nix
   imports = [
     inputs.gitlab-team-nix.nixosModules.gitlab
   ];
   ```

3. Enable services:
   ```nix
   services.fleet.enable = true;
   ```
