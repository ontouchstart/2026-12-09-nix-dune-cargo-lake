{
  description = "llama-cpp for Apple Silicon (Metal)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/master";
  };

  outputs = { self, nixpkgs }: {
    packages.aarch64-darwin.default = let
      pkgs = import nixpkgs {
        system = "aarch64-darwin";
        config.allowUnfree = true;
      };

      # 1. Define all "Data" variables in the let block
      src = pkgs.fetchFromGitHub {
        owner = "ggml-org";
        repo = "llama.cpp";
        tag = "v1.1.1";
        # hash = pkgs.lib.fakeHash;
        hash = "sha256-TbaztJwADE4M3BsdAQ/tz44UuzHWDRU6uWZWInzjgLw=";
      };

      allCmakeFlags = [
        "-DGGML_METAL=ON"
        "-DGGML_OPENSSL=ON"
        "-DGGML_CPU_ALL_VARIANTS=ON"
        "-DGGML_BACKEND_DL=ON"
        "-DGGML_NATIVE=OFF"
        "-DLLAMA_BUILD_EXAMPLES=OFF"
        "-DLLAMA_BUILD_SERVER=ON"
        "-DLLAMA_BUILD_TESTS=OFF"
        "-DLLAMA_TESTS_INSTALL=OFF"
        "-DLLAMA_BUILD_IS_DEV=OFF"
        "-DGGML_BACKEND_DIR=${pkgs.lib.placeholder "out"}/bin"
        "-DLLAMA_BUILD_NUMBER=11669"
        "-DLLAMA_BUILD_COMMIT=620d222"
        "-D__ARM_FEATURE_DOTPROD=1"
      ];

      in pkgs.stdenv.mkDerivation {
        pname = "llama-cpp";
        version = "1.1.1";

        src = src;
        
        nativeBuildInputs = [
          pkgs.cmake
          pkgs.installShellFiles
          pkgs.ninja
          pkgs.nodejs_latest
          pkgs.pkg-config
        ];

        buildInputs = [
          pkgs.openssl
        ];

        cmakeFlags = allCmakeFlags;

        postInstall = ''
          installShellCompletion --cmd llama-server --bash <($out/bin/llama-server --completion-bash)
        '';

        doCheck = false;

        meta = {
          description = "Inference of Meta's LLaMA model with Metal support";
          homepage = "https://github.com/ggml-org/llama.cpp";
          license = pkgs.lib.licenses.mit;
          mainProgram = "llama";
        };
      };
  };
}
