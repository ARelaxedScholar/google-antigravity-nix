{
  description = "Google Antigravity IDE - Agentic Development Platform";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      
      version = "1.11.2";
      buildId = "6251250307170304";

    in {
      packages.${system}.default = pkgs.stdenv.mkDerivation rec {
        pname = "antigravity";
        inherit version;

        src = pkgs.fetchurl {
          url = "http://edgedl.me.gvt1.com/edgedl/release2/j0qc3/antigravity/stable/${version}-${buildId}/linux-x64/Antigravity.tar.gz"; 
          # Run `nix build`, get the error, paste the hash here:
          sha256 = "sha256-1dv4bx598nshjsq0d8nnf8zfn86wsbjf2q56dqvmq9vcwxd13cfi";
        };

        nativeBuildInputs = with pkgs; [
          autoPatchelfHook
          makeWrapper
          copyDesktopItems
        ];

        buildInputs = with pkgs; [
          alsa-lib
          at-spi2-atk
          at-spi2-core
          cairo
          cups
          dbus
          expat
          glib
          gtk3
          libdrm
          libxkbcommon
          mesa
          nspr
          nss
          pango
          systemd
          xdg-utils # Crucial for opening the browser during login!
          xorg.libX11
          xorg.libXcomposite
          xorg.libXcursor
          xorg.libXdamage
          xorg.libXext
          xorg.libXfixes
          xorg.libXi
          xorg.libXrandr
          xorg.libXrender
          xorg.libXScrnSaver
          xorg.libXtst
          xorg.libxcb
        ];

        dontStrip = true;

        installPhase = ''
          runHook preInstall

          mkdir -p $out/share/antigravity
          mkdir -p $out/bin
          
          cp -r ./* $out/share/antigravity/

          # Create the binary symlink
          # We try 'antigravity' first, then 'Antigravity' to be safe
          if [ -f "$out/share/antigravity/antigravity" ]; then
            ln -s $out/share/antigravity/antigravity $out/bin/antigravity
          else
            ln -s $out/share/antigravity/Antigravity $out/bin/antigravity
          fi

          # Icon handling - VS Code forks usually hide it here
          if [ -f "$out/share/antigravity/resources/app/resources/linux/code.png" ]; then
            install -D $out/share/antigravity/resources/app/resources/linux/code.png $out/share/icons/hicolor/512x512/apps/antigravity.png
          fi

          runHook postInstall
        '';
        
        # Fix for the login flow issues common in new Electron apps
        postFixup = ''
          wrapProgram $out/bin/antigravity \
            --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath buildInputs} \
            --prefix PATH : ${pkgs.xdg-utils}/bin
        '';

        meta = with pkgs.lib; {
          description = "Google Antigravity - Agentic Development Platform";
          homepage = "https://antigravity.google/";
          license = licenses.unfree;
          platforms = [ "x86_64-linux" ];
          maintainers = [ "ARelaxedScholar" ]; 
        };
      };

      apps.${system}.default = {
        type = "app";
        program = "${self.packages.${system}.default}/bin/antigravity";
      };
    };
}
