{
  lib,
  stdenv,
  python3,
}: let
  pythonEnv = python3.withPackages (ps: [
    ps.hidapi
  ]);

  udevRules = ''
    # Shanling EC Zero T Crossover (20B1:3032)
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="20b1", ATTRS{idProduct}=="3032", MODE="0660", TAG+="uaccess"
    KERNEL=="hidraw*", ATTRS{idVendor}=="20b1", ATTRS{idProduct}=="3032", MODE="0660", TAG+="uaccess"
  '';
in
  stdenv.mkDerivation {
    pname = "crossout";
    version = "1.0.0";

    src = ./.;

    dontUnpack = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      mkdir -p $out/bin
      cat > $out/bin/crossout <<EOF
      #!${pythonEnv}/bin/python3
      EOF
      cat $src/crossout.py >> $out/bin/crossout
      chmod +x $out/bin/crossout

      ${lib.optionalString stdenv.hostPlatform.isLinux ''
          mkdir -p $out/lib/udev/rules.d
          cat > $out/lib/udev/rules.d/99-crossout.rules <<'EOF'
        ${udevRules}
        EOF
      ''}

      runHook postInstall
    '';

    meta = with lib; {
      description = "CLI control tool for Shanling EC Zero T Crossover over USB HID";
      license = licenses.unfree;
      platforms = platforms.linux ++ platforms.darwin;
      mainProgram = "crossout";
    };
  }
