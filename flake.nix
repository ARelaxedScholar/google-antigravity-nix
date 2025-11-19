{
  description = "Google Antigravity IDE - Agentic Development Platform";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      version = "1.11.2";
      buildId = "6251250307170304";

    in
    {
      packages.${system}.default = pkgs.stdenv.mkDerivation rec {
        pname = "antigravity";
        inherit version;

        src = pkgs.fetchurl {
          url = "http://edgedl.me.gvt1.com/edgedl/release2/j0qc3/antigravity/stable/${version}-${buildId}/linux-x64/Antigravity.tar.gz";
          sha256 = "1dv4bx598nshjsq0d8nnf8zfn86wsbjf2q56dqvmq9vcwxd13cfi";
        };

        nativeBuildInputs = with pkgs; [
          autoPatchelfHook
          makeWrapper
          copyDesktopItems
          wrapGAppsHook3
        ];

        buildInputs = with pkgs; [
          # Core Electron & GPU Fixes
          xorg.libxshmfence
          libglvnd
          vulkan-loader
          mesa

          # Tray & UI
          libappindicator-gtk3
          libdbusmenu
          gtk3
          gsettings-desktop-schemas

          # System & Auth
          xdg-utils
          libsecret
          libkrb5
          zlib
          openssl
          libuuid
          stdenv.cc.cc.lib
          xorg.libxkbfile

          # Standard Libraries
          alsa-lib
          at-spi2-atk
          at-spi2-core
          cairo
          cups
          dbus
          expat
          glib
          libdrm
          libxkbcommon
          nspr
          nss
          pango
          systemd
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
          mkdir -p $out/share/antigravity $out/bin
          cp -r ./* $out/share/antigravity/

          # Robust linking to handle 'Antigravity' vs 'antigravity' case sensitivity
          if [ -f "$out/share/antigravity/Antigravity" ]; then
            ln -s "$out/share/antigravity/Antigravity" "$out/bin/antigravity"
          else
            ln -s "$out/share/antigravity/antigravity" "$out/bin/antigravity"
          fi

          if [ -f "$out/share/antigravity/resources/app/resources/linux/code.png" ]; then
            install -D $out/share/antigravity/resources/app/resources/linux/code.png $out/share/icons/hicolor/512x512/apps/antigravity.png
          fi
          runHook postInstall
        '';

        preFixup = ''
          gappsWrapperArgs+=(
            --prefix PATH : "${pkgs.xdg-utils}/bin"
            --prefix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath buildInputs}:/run/opengl-driver/lib"
            
            # Essential Flags for NixOS
            --add-flags "--no-sandbox"
            --add-flags "--enable-proposed-api google.antigravity"
          )
        '';

        meta = with pkgs.lib; {
          description = "Google Antigravity - Agentic Development Platform";
          homepage = "https://antigravity.google/";
          license = licenses.unfree;
          platforms = [ "x86_64-linux" ];
          maintainers = [ ];
        };
      };

      apps.${system}.default = {
        type = "app";
        program = "${self.packages.${system}.default}/bin/antigravity";
      };
    };
}
