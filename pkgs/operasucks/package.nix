{
  lib,
  stdenv,
  python3,
}: let
  pythonEnv = python3.withPackages (ps: [
    ps.hidapi
  ]);

  udevRules = ''
    # GLITTER OPERA (UAC 2.0: f171, UAC 1.0: b0a0)
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="2fc6", ATTRS{idProduct}=="f171", MODE="0660", GROUP="audio", TAG+="uaccess"
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="2fc6", ATTRS{idProduct}=="b0a0", MODE="0660", GROUP="audio", TAG+="uaccess"
    SUBSYSTEM=="usb", ATTR{idVendor}=="2fc6", ATTR{idProduct}=="f171", MODE="0660", GROUP="audio", TAG+="uaccess"
    SUBSYSTEM=="usb", ATTR{idVendor}=="2fc6", ATTR{idProduct}=="b0a0", MODE="0660", GROUP="audio", TAG+="uaccess"

    # GLITTER OPERA S (UAC 2.0: f172, UAC 1.0: b0a1)
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="2fc6", ATTRS{idProduct}=="f172", MODE="0660", GROUP="audio", TAG+="uaccess"
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="2fc6", ATTRS{idProduct}=="b0a1", MODE="0660", GROUP="audio", TAG+="uaccess"
    SUBSYSTEM=="usb", ATTR{idVendor}=="2fc6", ATTR{idProduct}=="f172", MODE="0660", GROUP="audio", TAG+="uaccess"
    SUBSYSTEM=="usb", ATTR{idVendor}=="2fc6", ATTR{idProduct}=="b0a1", MODE="0660", GROUP="audio", TAG+="uaccess"
  '';
in
  stdenv.mkDerivation {
    pname = "operasucks";
    version = "1.0.0";

    src = ./.;

    dontUnpack = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      mkdir -p $out/bin
      cat > $out/bin/operasucks <<EOF
      #!${pythonEnv}/bin/python3
      EOF
      cat $src/operasucks.py >> $out/bin/operasucks
      chmod +x $out/bin/operasucks

      ${lib.optionalString stdenv.hostPlatform.isLinux ''
          mkdir -p $out/lib/udev/rules.d
          cat > $out/lib/udev/rules.d/99-operasucks.rules <<'EOF'
        ${udevRules}
        EOF
      ''}

      runHook postInstall
    '';

    meta = with lib; {
      description = "Pure-software HID status reader and digital filter controller for GLITTER OPERA / OPERA S";
      license = licenses.unfree;
      platforms = platforms.linux ++ platforms.darwin;
      mainProgram = "operasucks";
    };
  }
