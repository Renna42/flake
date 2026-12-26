{
  lib,
  newScope,
}:
lib.makeScope newScope (
  self: let
    inherit (self) callPackage;

    packages = removeAttrs (lib.packagesFromDirectoryRecursive {
      inherit callPackage;
      directory = ./.;
    }) ["default"];

    overrides = {
      ida-pro = let
        from = lib.concatStrings [
          "29f4481f796f9f66f2ff13cc4ab5b54f"
          "60845db603ba2c0bac8a9bc4b6cbdefc"
          "5c62bfc2f5ee850ac45ea97ad347e8b5"
          "6dba5085af8c8aad9cc2ec626ca78a06"
          "8006d658f68651da31a0a77c65a70ed7"
          "3a40d53b08edd403c095aa0bcffa52f3"
          "13ebcacaaa2ce5024a4e2b9aa70fc609"
          "2f38ae094d71e43f7690b5ddd3e9e4f7"
        ];
        to = lib.concatStrings [
          "a107b71c8a08ba5350934f7cf6e81be3"
          "a24dc2e35f7200d80cbd70b37ed6811d"
          "d2146d3cb7e20ad19b2544c0ef14c5c6"
          "6ffbbdf226ec3f3d544c04385303ca4a"
          "7179299340022f5d50948bcf8a60307e"
          "2c196329e51a5296dc419e40fef3ef7c"
          "6f015a09ebd979e79615338985643e66"
          "6c14897f9f597e11f44341f496d56861"
        ];
      in
        packages.ida-pro.override {
          hexPatches = [
            {
              inherit from to;
              filename = "libida.so";
              assertCount = 2;
            }
            {
              inherit from to;
              filename = "libida32.so";
              assertCount = 2;
            }
          ];
        };

      ffmpeg-renna-full = callPackage ./ffmpeg-renna.nix {
        ffmpegVariant = "full";
      };
      ffmpeg-renna-headless = callPackage ./ffmpeg-renna.nix {
        ffmpegVariant = "headless";
      };
      lapse-silero = callPackage ./lapse.nix {
        withSilero = true;
      };
    };
  in
    packages // overrides
)
