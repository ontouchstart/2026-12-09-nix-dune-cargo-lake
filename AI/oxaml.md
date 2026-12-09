# 2026-12-09-nix-dune-cargo-lake/AI/oxaml

```
nix run . -- cli -hf ggml-org/gemma-4-12B-it-GGUF:Q8_0 --reasoning on  --reasoning-effort max  
warning: Git tree '/Users/sam/github/ontouchstart/2026-12-09-nix-dune-cargo-lake' has uncommitted changes


Loading model...  

▄▄ ▄▄
██ ██
██ ██  ▀▀█▄ ███▄███▄  ▀▀█▄    ▄████ ████▄ ████▄
██ ██ ▄█▀██ ██ ██ ██ ▄█▀██    ██    ██ ██ ██ ██
██ ██ ▀█▄██ ██ ██ ██ ▀█▄██ ██ ▀████ ████▀ ████▀
                                    ██    ██
                                    ▀▀    ▀▀

build      : b11669-620d222
model      : ggml-org/gemma-4-12B-it-GGUF:Q8_0
ftype      : Q8_0
modalities : text, vision, audio, video

available commands:
  /exit or Ctrl+C     stop or exit
  /regen              regenerate the last response
  /clear              clear the chat history
  /read <file>        add a text file
  /glob <pattern>     add text files using globbing pattern
  /image <file>       add an image file
  /audio <file>       add an audio file
  /video <file>       add a video file


```

> /read oxcaml/flake.nix
Loaded text from 'oxcaml/flake.nix'

> /read oxcaml/default.nix
Loaded text from 'oxcaml/default.nix'

> /read ALP/README.md
Loaded text from 'ALP/README.md'

> Explain it in ALP style.

[Start thinking]

A Nix flake and a `default.nix` file for a project called "OxCaml" (a performance-focused fork of OCaml).
Explain the provided files in ALP (AI Literate Programming) style.

        *   *Source as Primary Truth*: Code is the data, explanation is the content.
        *   *Semantic Integrity*: Code must be pure expression of logic; no dense internal comments.
        *   *Signal Maximization*: Zero comments in code blocks.
        *   *Domain-Type Alignment*: Types must mirror the Domain (the "Why"). Avoid primitive obsession.
        *   *Architectural Equilibrium*: Balance between Platform, Framework, and Bespoke.
        *   *Structure*: `--- File: [Path] ---`, Code Block (no comments), and the "What, How, Why" triad.

    *   *What does this project do?* It's a performance-focused fork of OCaml (OxCaml). It includes various build options (ASAN, Merlin, JSOO, etc.).
    *   *Key Components*:
        *   `flake.nix`: Entry point for Nix flakes. Defines inputs, outputs (packages, checks, devShells), and GitHub Actions for CI.
        *   `default.nix`: The actual derivation. Handles compiler bootstrapping, environment setup (stdenv vs clangStdenv), configure flags, and various sub-components (merlin, jsoo, etc.).
    *   *Domain*: Providing a high-performance OCaml compiler environment with integrated tooling (Merlin, JSOO).
    *   *Abstraction Level*: This is a **Bespoke** toolchain/infrastructure. It's not just using a "platform" (like standard Nixpkgs OCaml); it's modifying the core compiler and its build process to achieve specific performance and functionality goals (OxCaml).

    *   **File 1: `oxcaml/flake.nix`**
        *   *Code*: (The provided Nix code).
        *   *What*: Defines the project's build system entry point, environment definitions, and CI/CD matrix for multi-platform testing.
        *   *How*: Uses `flake-utils` to iterate over systems, defines package variants (ASAN, Frame Pointers), and sets up GitHub Actions for automated verification across Linux and macOS.
        *   *Why*: Flakes provide a reproducible, hermetic build environment. The matrix ensures that performance-critical optimizations (like ASAN or specific CPU architectures) are verified across the entire target surface.

    *   **File 2: `oxcaml/default.nix`**
        *   *Code*: (The provided Nix code).
        *   *What*: The core build logic for the OxCaml compiler, including bootstrapping, toolchain integration (Merlin, JSOO), and source patching.
        *   *How*: Leverages `stdenv` and `clangStdenv` based on feature flags, patches upstream OCaml source, and constructs complex derivation trees for internal libraries (ppxlib, jsoo) using `mkAstDependentLibsBuild`.
        *   *Why*: OxCaml requires a custom build pipeline because standard OCaml packages don't support the specific performance patches and bootstrapping requirements (like those for ARM64) needed for this fork. It handles the "Mapping Error" of trying to build a specialized compiler using a generic, unmodified toolchain.

    *   *Constraint Check*: No comments in code blocks? Yes.
    *   *Constraint Check*: "What, How, Why" triad? Yes.
    *   *Constraint Check*: Domain-Type alignment? The explanation should reflect the "Bespoke" nature.
[End thinking]

--- File: oxcaml/flake.nix ---
```nix
{
  description = "OxCaml - A performance-focused fork of OCaml";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/718f670e845328e9c2cecdd832835712b2cbd065";
    flake-utils.url = "github:numtide/flake-utils";
    nix-github-actions = {
      url = "github:nix-community/nix-github-actions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      nix-github-actions,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        lib = pkgs.lib;
        oxcaml = pkgs.callPackage ./default.nix {
          src = self;
          gitRev = self.shortRev or self.dirtyShortRev or null;
        };
        merlinPackages = oxcaml.mkMerlinPackages oxcaml;
      in
      {
        packages = {
          inherit oxcaml;
          inherit (merlinPackages) merlin-lib dot-merlin-reader merlin;
          oxcaml-fp = oxcaml.override { framePointers = true; };
          oxcaml-asan = oxcaml.override { addressSanitizer = true; };
          ppxlib = oxcaml.mkPpxlibLibs oxcaml;
          jsoo = oxcaml.mkJsooLibs oxcaml;
          jsoo-smoke-test = oxcaml.mkJsooSmokeTest oxcaml;
          installed-libraries = oxcaml.mkInstalledLibrariesCheck oxcaml;
          default = oxcaml;
        };

        checks = lib.attrsets.filterAttrs (key: drv: !(drv.meta.broken or false)) {
          inherit (self.packages.${system})
            oxcaml
            oxcaml-fp
            oxcaml-asan
            ppxlib
            jsoo
            jsoo-smoke-test
            installed-libraries
            merlin
            ;
        };

        formatter = pkgs.nixfmt-tree;

        devShells.default = oxcaml.override {
          withMerlin = true;
          withJsooTestSources = true;
        };
      }
    )
    // {
      githubActions = nix-github-actions.lib.mkGithubMatrix {
        checks = nixpkgs.lib.getAttrs [
          "x86_64-linux"
          "aarch64-linux"
          "aarch64-darwin"
        ] self.checks;
        platforms = {
          "x86_64-linux" = "warp-ubuntu-latest-x64-16x";
          "aarch64-linux" = "warp-ubuntu-latest-arm64-16x";
          "aarch64-darwin" = "warp-macos-15-arm64-12x";
        };
      };

      oxfuzzerGithubActions =
        let
          all = nix-github-actions.lib.mkGithubMatrix {
            checks = builtins.mapAttrs (
              _system:
              nixpkgs.lib.filterAttrs (
                name: _drv:
                builtins.elem name [
                  "oxcaml"
                  "oxcaml-fp"
                  "oxcaml-asan"
                ]
              )
            ) self.githubActions.checks;
            platforms = {
              "x86_64-linux" = "warp-ubuntu-latest-x64-32x";
              "aarch64-linux" = "warp-ubuntu-latest-arm64-32x";
              "aarch64-darwin" = "warp-macos-15-arm64-12x";
            };
          };

          select =
            {
              variants ? "",
              systems ? "",
            }:
            let
              matches =
                pattern: string:
                pattern == "" || builtins.match pattern string != null;
              include = builtins.filter (
                row: matches variants row.name && matches systems row.system
              ) all.matrix.include;
            in
            if include == [ ] then
              throw (
                "oxfuzzerGithubActions: no row matches variants '${variants}' "
                + "and systems '${systems}'"
              )
            else
              all.matrix // { inherit include; };
        in
        all
        // {
          inherit select;
          selected = select {
            variants = builtins.getEnv "OXFUZZER_VARIANTS";
            systems = builtins.getEnv "OXFUZZER_SYSTEMS";
          };
        };
    };
}
```
**oxcaml/flake.nix**
- **What**: The entry point for the project's build system, defining the hermetic environment, package variants, and automated CI/CD pipelines.
- **How**: Utilizes `flake-utils` to define a multi-system build matrix. It defines specialized compiler variants (AddressSanitizer, Frame Pointers) and sets up `nix-github-actions` for cross-platform verification on Linux and macOS.
- **Why**: Flakes ensure reproducibility by locking the build environment. The multi-platform matrix is necessary because performance optimizations and compiler behaviors vary significantly across CPU architectures (x86_64 vs. ARM64), necessitating automated verification of each variant.

--- File: oxcaml/default.nix ---
```nix
{
  pkgs ? import <nixpkgs> { },
  src ? pkgs.lib.cleanSourceWith {
    src = ./.;
    filter =
      path: type:
      pkgs.lib.cleanSourceFilter path type
      && !(
        type == "directory"
        && (
          baseNameOf path == "_build"
          || (dirOf path == toString ./. && pkgs.lib.hasPrefix "_" (baseNameOf path))
        )
      );
  },
  gitRev ? null,
  addressSanitizer ? false,
  dev ? false,
  flambdaInvariants ? false,
  framePointers ? addressSanitizer,
  multidomain ? false,
  ocamltest ? true,
  pollInsertion ? false,
  stackChecks ? false,
  warnError ? true,
  oxcamlClang ? false,
  oxcamlLldb ? false,
  syntaxQuotations ? false,
  withMerlin ? true,
  withAstDependentLibs ? true,
  withJsoo ? true,
  withJsooTestSources ? withJsoo,
}:
let
  inherit (pkgs) lib;

  needsPpxlibSources = withAstDependentLibs || withJsoo;

  stdenv = if addressSanitizer then pkgs.clangStdenv else pkgs.stdenv;

  configureFlags =
    let
      mkFlag = bool: name: if bool then "--enable-${name}" else "--disable-${name}";
    in
    [
      "--cache-file=/dev/null"
      "--with-objcopy=${pkgs.llvm}/bin/llvm-objcopy"
      (
        if pkgs.stdenv.isDarwin then
          "--disable-assembler-suitable-for-dissector"
        else
          "--enable-assembler-suitable-for-dissector=${pkgs.llvm}/bin/llvm-mc"
      )
      (mkFlag addressSanitizer "address-sanitizer")
      (mkFlag dev "dev")
      (mkFlag flambdaInvariants "flambda-invariants")
      (mkFlag framePointers "frame-pointers")
      (mkFlag multidomain "multidomain")
      (mkFlag pollInsertion "poll-insertion")
      (mkFlag stackChecks "stack-checks")
      (mkFlag warnError "warn-error")
      (mkFlag ocamltest "ocamltest")
      (mkFlag syntaxQuotations "syntax-quotations")
    ];

  ocaml_4_14_2 = (pkgs.ocaml-ng.ocamlPackages_4_14.ocaml.override { inherit stdenv; }).overrideAttrs {
    patches = [
      ./tools/ci/local-opam/packages/ocaml-base-compiler/ocaml-base-compiler.4.14.2+oxcaml/files/ocaml-base-compiler.4.14.2+oxcaml.patch
    ];
  };

  mkBootOcaml_5_4_0 = bootStdenv: (pkgs.callPackage (
    import (pkgs.path + "/pkgs/development/compilers/ocaml/generic.nix") {
      major_version = "5";
      minor_version = "4";
      patch_version = "0";
      sha256 = "sha256-36qKLhHHmbwXZdi+9EkRQG7l9IAwJxkDgqk5+IyRImY=";
    }) {
      stdenv = bootStdenv;
    }).overrideAttrs {
      patches = [
        ./tools/ci/local-opam/packages/ocaml-base-compiler/ocaml-base-compiler.5.4.0+oxcaml/files/ocaml-base-compiler.5.4.0+oxcaml.patch
      ];
      doCheck = false;
    };

  ocaml_5_4_0 = mkBootOcaml_5_4_0 stdenv;

  dune = pkgs.ocaml-ng.ocamlPackages_4_14.dune_3.overrideAttrs rec {
    version = "3.23.1";
    src = pkgs.fetchurl {
      url = "https://github.com/ocaml/dune/releases/download/${version}/dune-${version}.tbz";
      hash = "sha256-k7TnFX9rqP62HPxfhgCO/SxZA3unigF9krSr8wYyNI8=";
    };
  };

  ocamlformat = pkgs.ocaml-ng.ocamlPackages_4_14.ocamlformat.overrideAttrs (old: rec {
    name = "${old.pname}-${version}";
    version = "0.29.0";
    src = pkgs.fetchurl {
      url = "https://github.com/ocaml-ppx/ocamlformat/releases/download/${version}/ocamlformat-${version}.tbz";
      sha256 = "sha256-2sd/CpV654K7S4abB7mAOocqNPjB6uiQG0LSG2I8nbU=";
    };
  });

  editorOcamlPackages = pkgs.ocaml-ng.ocamlPackages_5_4.overrideScope (
    _: osuper: {
      inherit dune;
      dune_3 = dune;
      jsonrpc = osuper.jsonrpc.overrideAttrs (old: rec {
        version = "1.26.1";
        name = lib.replaceStrings [ old.version ] [ version ] old.name;
        src = pkgs.fetchurl {
          url = "https://github.com/ocaml-lsp/releases/download/${version}/lsp-${version}.tbz";
          hash = "sha256-EPZ5JIly5WWKrUYp7WqlD4GUI1aRiqlDAchDn/4ZoN0=";
        };
      });
      merlin = osuper.merlin.overrideAttrs (old: rec {
        version = "5.7.1-504";
        name = lib.replaceStrings [ old.version ] [ version ] old.name;
        src = pkgs.fetchurl {
          url = "https://github.com/ocaml/merlin/releases/download/v${version}/merlin-${version}.tbz";
          hash = "sha256-E5sHPPkUs4tyXFT3W4tkL2VMNJjQpLqM+oMf8CqJcNU=";
        };
      });
    }
  );

  menhirVersion = "20231231";

  menhirSrc = pkgs.fetchFromGitLab {
    domain = "gitlab.inria.fr";
    owner = "fpottier";
    repo = "menhir";
    tag = menhirVersion;
    sha256 = "sha256-veB0ORHp6jdRwCyDDAfc7a7ov8sOeHUmiELdOFf/QYk=";
  };

  menhirLib = pkgs.ocaml-ng.ocamlPackages_4_14.menhirLib.overrideAttrs (
    new: old: {
      version = menhirVersion;
      patches = [ ];
      src = menhirSrc;
    }
  );

  menhir =
    let
      menhirSdk = pkgs.ocaml-ng.ocamlPackages_4_14.menhirSdk.override { inherit menhirLib; };
    in
    (pkgs.ocaml-ng.ocamlPackages_4_14.menhir.override { inherit menhirLib; }).overrideAttrs (
      new: old: {
        patches = [ ];
        buildInputs = [
          menhirLib
          menhirSdk
        ];
        postInstall = ''
          ln -s ${menhirLib}/lib/ocaml/*/site-lib/menhirLib $out/lib/
        '';
      }
    );

  bootOcamlPackages =
    let
      ocaml = mkBootOcaml_5_4_0 pkgs.stdenv;
    in
    (pkgs.ocaml-ng.mkOcamlPackages ocaml).overrideScope (
      _: osuper: {
        dune_3 = dune;
        ounit2 = osuper.ounit2.overrideAttrs (_: { doCheck = false; });
        menhirLib = osuper.menhirLib.overrideAttrs (_: {
          version = menhirVersion;
          src = menhirSrc;
        });
        menhirGLR = null;
        menhir = osuper.menhir.overrideAttrs (_: { patches = [ ]; });
      }
    );

  mkMerlinPackages =
    testOcaml:
    let
      ocamlPackages = bootOcamlPackages.overrideScope (
        _: _: { inherit (packages) merlin-lib dot-merlin-reader merlin; }
      );

      inherit (ocamlPackages) buildDunePackage;
      merlinSrc = "${src}/external/merlin";

      packages = rec {
        merlin-lib = buildDunePackage {
          pname = "merlin-lib";
          version = "dev";
          src = merlinSrc;
          duneVersion = "3";
          propagatedBuildInputs = [ ocamlPackages.csexp ];
          checkInputs = [ ocamlPackages.alcotest ];
          doCheck = true;
        };

        dot-merlin-reader = buildDunePackage {
          pname = "dot-merlin-reader";
          version = "dev";
          src = merlinSrc;
          duneVersion = "3";
          buildInputs = [ merlin-lib ];
          checkInputs = [ ocamlPackages.alcotest ];
          doCheck = true;
        };

        merlin = buildDunePackage {
          pname = "merlin";
          version = "dev";
          src = merlinSrc;
          duneVersion = "3";
          buildInputs = [
            merlin-lib
            dot-merlin-reader
            ocamlPackages.menhirLib
            ocamlPackages.menhirSdk
            ocamlPackages.yojson
          ];
          nativeBuildInputs = [
            ocamlPackages.menhir
            pkgs.jq
          ];
          nativeCheckInputs = [
            dot-merlin-reader
            ocamlPackages.findlib
            pkgs.python3
            pkgs.which
            testOcaml
          ];
          checkInputs = [ ocamlPackages.alcotest ];
          doCheck = true;
          checkPhase = ''
            runHook preCheck
            patchShebangs \
              tests/merlin-wrapper \
              tests/ocamlc-wrapper \
              tests/dune-wrapper \
              scripts/combine-merge-conflicts.py \
              src/ocaml-index/tests/ocamlobjinfo-wrapper
            DUNE_CACHE=disabled MERLIN_TEST_OCAML_PATH=${testOcaml} \
              dune build @check @runtest
            runHook postCheck
          '';
          meta.mainProgram = "ocamlmerlin";
          passthru = {
            devBuildInputs = [
              ocamlPackages.alcotest
              ocamlPackages.csexp
              ocamlPackages.findlib
              ocamlPackages.menhirLib
              ocamlPackages.menhirSdk
              ocamlPackages.yojson
            ];
            devNativeBuildInputs = [
              ocamlPackages.menhir
              pkgs.jq
              pkgs.python3
              pkgs.which
            ];
          };
        };
      };
    in
    packages;

  merlinDev = (mkMerlinPackages ocaml_5_4_0).merlin;

  ocamlIndex =
    let
      ocamlPackages = editorOcamlPackages;
    in
    ocamlPackages.buildDunePackage {
      pname = "ocaml-index";
      inherit (ocamlPackages.merlin-lib) version src;
      buildInputs = [ ocamlPackages.merlin-lib ];
      meta = ocamlPackages.merlin-lib.meta // {
        description = "Merlin's indexer for project-wide occurrences";
        mainProgram = "ocaml-index";
      };
    };

  joinConsumingProject = ''
    rm -f dune-project *.opam
  '';

  ppxDeriversSrc =
    let
      version = "1.2.1";
    in
    pkgs.fetchFromGitHub {
      name = "ppx_derivers-${version}-source";
      owner = "ocaml-ppx";
      repo = "ppx_derivers";
      tag = version;
      hash = "sha256-9k4rbB1G4894F95XPMQsiVgwZKJ2XcaDUaEviArHG3s=";
    };

  sexpTypeSrc = pkgs.applyPatches {
    name = "sexp_type-6d16004-source";
    src = pkgs.fetchFromGitHub {
      owner = "janestreet";
      repo = "sexp_type";
      rev = "6d16004ed65cbed153c130d4beba1c5655146152";
      hash = "sha256-Iq8AosBQGfl78pBr4IVRpDBMH6XDHuNvUUjeN/WgImE=";
    };
    postPatch = ''
      rm -r grammar_type
    '';
  };

  dropSeqDependency = file: "substituteInPlace ${file} --replace-fail '(libraries seq)' ''";

  keepReleaseOpamFiles = ''
    substituteInPlace dune-project \
      --replace-fail '(generate_opam_files true)' '(generate_opam_files false)'
  '';

  sedlexSrc =
    let
      version = "3.7";
      libDune = pkgs.writeText "sedlex-lib-dune" ''
        (library
         (name oxcaml_private_sedlex)
         (public_name js_of_ocaml-compiler.private.sedlex)
         (libraries oxcaml_private_gen)
         (flags :standard -w +A-4-9 -safe-string -open Oxcaml_private_gen))
      '';
      commonDune = pkgs.writeText "sedlex-common-dune" ''
        (library
         (name sedlex_utils))
      '';
      syntaxDune = pkgs.writeText "sedlex-syntax-dune" ''
        (library
         (name oxcaml_private_sedlex_ppx)
         (kind ppx_rewriter)
         (libraries ppxlib oxcaml_private_sedlex sedlex_utils)
         (ppx_runtime_libraries oxcaml_private_sedlex)
         (preprocess
          (pps ppxlib.metaquot))
         (flags
          (:standard -w -9 -open Oxcaml_private_sedlex)))
      '';
    in
    pkgs.applyPatches {
      name = "sedlex-${version}-source";
      src = pkgs.fetchFromGitHub {
        owner = "ocaml-community";
        repo = "sedlex";
        tag = "v${version}";
        hash = "sha256-ucqrJkzS6cVogGUf1vU8oBpSryneMBqTjzxwsOiEgs=";
      };
      patches = [ ./external/patches/sedlex-oxcaml-syntax.patch ];
      postPatch = ''
        rm -r examples test src/generator
        ${joinConsumingProject}
        cp ${libDune} src/lib/dune
        cp ${commonDune} src/common/dune
        cp ${syntaxDune} src/syntax/dune
      '';
    };

  genSrc =
    let
      version = "1.1";
    in
    pkgs.applyPatches {
      name = "gen-${version}-source";
      src = pkgs.fetchFromGitHub {
        owner = "c-cube";
        repo = "gen";
        tag = "v${version}";
        hash = "sha256-ZytPPGhmt/uANaSgkgsUBOwyQ9ka5H4J+5CnJpEdrNk=";
      };
      postPatch = ''
        rm -r bench qtest
        ${joinConsumingProject}
        ${dropSeqDependency "src/dune"}
        substituteInPlace src/dune \
          --replace-fail '(name gen)' '(name oxcaml_private_gen)' \
          --replace-fail '(public_name gen)' \
            '(public_name js_of_ocaml-compiler.private.gen)' \
          --replace-fail '(wrapped false)' ""
      '';
    };

  cmdlinerSrc =
    let
      version = "2.1.1";
      srcDune = pkgs.writeText "cmdliner-src-dune" ''
        (library
         (name oxcaml_private_cmdliner)
         (public_name js_of_ocaml-compiler.private.cmdliner))
      '';
    in
    pkgs.applyPatches {
      name = "cmdliner-${version}-source";
      src = pkgs.fetchzip {
        url = "https://erratique.ch/software/cmdliner/releases/cmdliner-${version}.tbz";
        hash = "sha256-WJEtB7PI8wB+nbVavPso4m1poy1JJnhtGQ4JRXJT2F4=";
      };
      postPatch = ''
        ${joinConsumingProject}
        cp ${srcDune} src/dune
      '';
    };

  menhirLibrariesSrc = pkgs.applyPatches {
    name = "menhir-${menhirVersion}-libraries-source";
    src = menhirSrc;
    postPatch = ''
      find . -mindepth 1 -maxdepth 1 ! -name LICENSE ! -name lib \
        -exec rm -r {} +
      substituteInPlace lib/dune \
        --replace-fail '%{version:menhir}' '${menhirVersion}'
      substituteInPlace lib/pack/dune \
        --replace-fail '(name menhirLib)' '(name oxcaml_private_menhirlib)' \
        --replace-fail '(public_name menhirLib)' \
          '(public_name js_of_ocaml-compiler.private.menhirLib)'
    '';
  };

  yojsonSrc =
    let
      version = "2.2.2";
    in
    pkgs.applyPatches {
      name = "yojson-${version}-source";
      src = pkgs.fetchzip {
        url = "https://github.com/ocaml-community/yojson/releases/download/${version}/yojson-${version}.tbz";
        hash = "sha256-V3USV8xhN1pQq5m0KmvUwgw7MujuCdWsv3lD+8PkECA=";
      };
      postPatch = ''
        rm -r bench bin doc examples test test_json5 lib/json5
        ${joinConsumingProject}
        ${dropSeqDependency "lib/dune"}
        # Only Yojson is meant to be visible; -open Oxcaml_private_yojson would
        # otherwise put T, Basic, Safe, ... in scope in every consuming module.
        substituteInPlace lib/dune \
          --replace-fail '(name yojson)' '(name oxcaml_private_yojson)' \
          --replace-fail '(public_name yojson)' \
            '(public_name js_of_ocaml-compiler.private.yojson)' \
          --replace-fail '(modules yojson t basic safe raw common codec lexer_utils)' \
            '(modules yojson t basic safe raw common codec lexer_utils)
             (private_modules t basic safe raw common codec lexer_utils)'
        # Eta-expand to avoid exposing Buffer.add_string's OxCaml modes.
        substituteInPlace lib/write.ml \
          --replace-fail 'let write_intlit = Buffer.add_string' \
            'let write_intlit ob s = Buffer.add_string ob s' \
          --replace-fail 'let write_floatlit = Buffer.add_string' \
            'let write_floatlit ob s = Buffer.add_string ob s' \
          --replace-fail 'let write_stringlit = Buffer.add_string' \
            'let write_stringlit ob s = Buffer.add_string ob s'
      '';
    };

  outChannelRedirectSrc =
    let
      version = "0.2";
    in
    pkgs.applyPatches {
      name = "out-channel-redirect-${version}-source";
      src = pkgs.fetchzip {
        url = "https://github.com/hhugo/out-channel-redirect/releases/download/${version}/out-channel-redirect-${version}.tbz";
        hash = "sha256-ThMQaTtmT6ltL0As7K9761qEz/jPKfv3vsxnVNHeKl4=";
      };
      postPatch = keepReleaseOpamFiles;
    };

  qcheckSrc =
    let
      version = "0.25";
    in
    pkgs.applyPatches {
      name = "qcheck-${version}-source";
      src = pkgs.fetchFromGitHub {
        owner = "c-cube";
        repo = "qcheck";
        tag = "v${version}";
        hash = "sha256-Z89jJ21zm89wb9m5HthnbHdnE9iXLyaH9k8S+FAWkKQ=";
      };
      # Do not constrain the callback to Array.length's polymodal signature.
      postPatch = ''
        substituteInPlace src/core/QCheck.ml \
          --replace-fail '_opt_map_or ~d:Array.length ~f:array_sum_' \
            '_opt_map_or ~d:(fun a -> Array.length a) ~f:array_sum_'
      '';
    };

  # Read by the oxcaml-private/* and external/ast-dependent-libs/deps/* rules
  # of the Makefile.
  ppxlibSources = {
    PPXLIB_PPX_DERIVERS_SRC = ppxDeriversSrc;
    PPXLIB_SEXP_TYPE_SRC = sexpTypeSrc;
  };

  jsooSources = {
    SEDLEX_GEN_SRC = genSrc;
    JSOO_SEDLEX_SRC = sedlexSrc;
    JSOO_CMDLINER_SRC = cmdlinerSrc;
    JSOO_MENHIR_SRC = menhirLibrariesSrc;
    JSOO_YOJSON_SRC = yojsonSrc;
  };

  jsooTestSources = {
    JSOO_OUT_CHANNEL_REDIRECT_SRC = outChannelRedirectSrc;
    JSOO_QCHECK_SRC = qcheckSrc;
  };

  # Run make buildTarget with an installed OxCaml, then installTarget, which
  # installs findlib packages under $out/lib and executables under $out/bin.
  # Without an installTarget, $out is empty (for checks).
  mkAstDependentLibsBuild =
    {
      pname,
      buildTarget,
      installTarget ? null,
      sources,
      extraNativeBuildInputs ? [ ],
      postBuild ? "",
      postInstall ? "",
    }:
    oxcaml:
    stdenv.mkDerivation (
      {
        inherit pname;
        inherit (oxcaml) version meta;
        inherit src;

        nativeBuildInputs = [
          dune
          oxcaml
        ]
        ++ extraNativeBuildInputs;

        dontConfigure = true;
        # Darwin's strip aborts on the installed .wasm runtimes.
        dontStrip = true;

        makeFlags = [
          # The Makefile's /usr/bin/env bash does not exist in the build sandbox.
          "SHELL=${stdenv.shell}"
          "REQUIRES_CONFIGURATION="
          "DUNE=${dune}/bin/dune"
          "OXCAML_INSTALL=${oxcaml}"
        ];

        buildFlags = [ buildTarget ];

        inherit postBuild postInstall;

        env = sources // lib.optionalAttrs (gitRev != null) { JSOO_GIT_VERSION = "ox-${gitRev}"; };
      }
      // (
        if installTarget == null then
          {
            installPhase = ''
              runHook preInstall
              mkdir "$out"
              runHook postInstall
            '';
          }
        else
          {
            installTargets = [ installTarget ];
            installFlags = [ "AST_DEPENDENT_LIBS_PREFIX=${placeholder "out"}" ];
          }
      )
    );

  jsooTools = [
    menhir
    pkgs.nodejs
    pkgs.binaryen
    pkgs.makeWrapper
  ];

  # wasm_of_ocaml runs the Binaryen tools from PATH.
  wrapWasmOfOcaml = ''
    wrapProgram "$out/bin/wasm_of_ocaml" \
      --prefix PATH : ${lib.makeBinPath [ pkgs.binaryen ]}
  '';

  mkPpxlibLibs = mkAstDependentLibsBuild {
    pname = "oxcaml-ppxlib";
    buildTarget = "ppxlib-build";
    installTarget = "ppxlib-install";
    sources = ppxlibSources;
  };

  # Some generated sources of these projects are checked in and regenerated by
  # dune rules in (mode promote), which rewrite the source tree: in the build
  # sandbox that is the writable copy of the sources, so a stale checked-in
  # file goes unnoticed. Compare the vendored sources with the pristine copy
  # after building, and fail if the build changed any. The projects are the
  # ones linked into the external/ast-dependent-libs dune root; the links to
  # private dependencies that make adds to their oxcaml-private/ directories
  # are expected.
  checkPromotedSources = ''
    stale=0
    for link in external/ast-dependent-libs/*; do
      [ -L "$link" ] || continue
      project=$(realpath --relative-to=. "$link")
      diffs=$(diff -rq "$src/$project" "$project" \
        | grep -v "^Only in $project/oxcaml-private: " || true)
      if [ -n "$diffs" ]; then
        echo "$diffs" >&2
        stale=1
      fi
    done
    if [ "$stale" -ne 0 ]; then
      echo "error: the build changed checked-in files under external/;" \
        "regenerate and commit them" >&2
      exit 1
    fi
  '';

  mkJsooLibs = mkAstDependentLibsBuild {
    pname = "oxcaml-jsoo";
    buildTarget = "jsoo-build";
    installTarget = "jsoo-install";
    sources = ppxlibSources // jsooSources;
    extraNativeBuildInputs = jsooTools;
    postBuild = checkPromotedSources;
    postInstall = wrapWasmOfOcaml;
  };

  # Builds and runs small js_of_ocaml programs using only what a compiler
  # package built withJsoo ships.
  mkJsooSmokeTest =
    oxcaml:
    stdenv.mkDerivation {
      pname = "oxcaml-jsoo-smoke-test";
      inherit (oxcaml) version meta;
      src = "${src}/external/ast-dependent-libs/smoke";

      nativeBuildInputs = [
        dune
        oxcaml
        pkgs.nodejs
      ];

      dontConfigure = true;

      buildPhase = ''
        runHook preBuild
        DUNE_CACHE=disabled dune build --root . @runtest
        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall
        mkdir "$out"
        runHook postInstall
      '';
    };

  # Check metadata and native consumers of the full bundled compiler install.
  mkInstalledLibrariesCheck =
    oxcaml:
    stdenv.mkDerivation {
      pname = "oxcaml-installed-libraries-check";
      inherit (oxcaml) version meta;
      inherit src;

      nativeBuildInputs = [
        bootOcamlPackages.ocaml
        bootOcamlPackages.findlib
        dune
      ];

      dontConfigure = true;
      makeFlags = [
        "SHELL=${stdenv.shell}"
        "REQUIRES_CONFIGURATION="
        "prefix=${oxcaml}"
      ];
      buildFlags = [ "check-installed-bundled" ];

      installPhase = ''
        runHook preInstall
        mkdir "$out"
        runHook postInstall
      '';
    };

  gfortran =
    # we require fortran for some bigarray tests, but adding `pkgs.gfortran`
    # directly to `nativeBuildInputs` overrides many `$PATH` entries from
    # `myStdenv` that we want to keep, such as `as` and `objcopy`
    pkgs.linkFarm "gfortran-only" { "bin/gfortran" = lib.getExe pkgs.gfortran; };

  makeLlvm =
    {
      pname,
      version,
      src,
      projects,
    }:
    pkgs.stdenv.mkDerivation {
      inherit pname version src;

      nativeBuildInputs = with pkgs; [
        cmake
        ninja
        perl
      ];

      buildInputs = with pkgs; [
        python312
        libxml2
        ncurses
        zlib
        libedit
        xz # lzma for -DLLDB_ENABLE_LZMA=ON, lldb emits a warning otherwise
        swig
      ];

      cmakeFlags = [
        "-DLLVM_ENABLE_PROJECTS=${lib.strings.concatStringsSep ";" projects}"
        "-DCMAKE_BUILD_TYPE=Release"
        "-DLLVM_TARGETS_TO_BUILD=Native"
        "-DLLDB_ENABLE_PYTHON=ON"
        "-DLLDB_ENABLE_LIBEDIT=ON"
        "-DLLDB_ENABLE_CURSES=ON"
        "-DLLDB_ENABLE_LZMA=ON"
        # Disable tests to avoid needing libc++
        "-DLLDB_INCLUDE_TESTS=OFF"
        "-DLLVM_INCLUDE_TESTS=OFF"
        "-DCLANG_INCLUDE_TESTS=OFF"
      ];

      sourceRoot = "${src.name}/llvm";
      enableParallelBuilding = true;

      # Fix permission issue: version-header-fix.py overwrites lldb-defines.h
      # during the build and needs the right permissions to do so.
      postUnpack = ''
        chmod u+w ${src.name}/lldb/include/lldb/lldb-defines.h
      '';
    }

  ;

  lldb = makeLlvm rec {
    pname = "oxcaml-lldb";
    version = "21.1.0+oxcaml0";
    projects = [
      "clang"
      "lldb"
    ];
    src = pkgs.fetchFromGitHub {
      owner = "ocaml-flambda";
      repo = "llvm-project";
      tag = "oxcaml-lldb-${version}";
      hash = "sha256-DrXQY/1MJCgSqHd4vHpUbdTVWbLZEXkDbUVRYOp3e6Y=";
    };
  };

  clang = makeLlvm {
    pname = "llvm";
    version = "oxcaml-llvmize-16.0.6-minus0";

    projects = [ "clang" ];
    src = pkgs.fetchFromGitHub {
      owner = "ocaml-flambda";
      repo = "llvm-project";
      tag = "oxcaml-llvmize-16.0.6-minus0";
      sha256 = "sha256-D3nqlXfj1CI3KaQrERRXaxYCwVDfycOpa0ryeZn8xz8=";
    };
  };
in
stdenv.mkDerivation {
  pname = "oxcaml";
  version = "5.4.0+ox";
  inherit src configureFlags;

  OXCAML_LLDB = if oxcamlLldb then "${lldb}/bin/lldb" else null;
  OXCAML_CLANG = if oxcamlClang then "${clang}/bin/clang" else null;

  enableParallelBuilding = true;
  separateDebugInfo = false;
  dontStrip = true;

  # Build js_of_ocaml and the libraries it needs along with the compiler.
  makeFlags = lib.optionals withJsoo [ "WITH_JSOO=1" ];

  # Disable _multioutConfig hook which adds --libdir=$out/lib into
  # configureFlags when separateDebugInfo is enabled, breaking OCaml's configure
  # step, which expects --libdir to be $out/lib/ocaml
  setOutputFlags = false;

  nativeBuildInputs = [
    pkgs.autoconf
    menhir
    ocaml_5_4_0
    editorOcamlPackages.ocaml-lsp
    editorOcamlPackages.merlin
    editorOcamlPackages.dot-merlin-reader
    ocamlIndex
    dune
    pkgs.pkg-config
    pkgs.rsync
    pkgs.which
    pkgs.parallel
    gfortran # Required for Bigarray Fortran tests
    ocamlformat # required for make fmt
    pkgs.removeReferencesTo
  ]
  ++ (if pkgs.stdenv.isDarwin then [ pkgs.cctools ] else [ pkgs.libtool ]) # cctools provides Apple libtool on macOS
  ++ lib.optional oxcamlLldb pkgs.python312
  ++ lib.optionals withMerlin merlinDev.devNativeBuildInputs
  ++ lib.optionals withJsoo jsooTools;

  buildInputs = [
    pkgs.llvm # llvm-objcopy is used for debuginfo
    ]
  ++ lib.optional withMerlin merlinDev.devBuildInputs;

  # Nothing here runs libtool, so stop stdenv's configurePhase from rewriting
  # sys_lib_search_path in the checked-in build-aux/ltmain.sh.
  dontFixLibtool = true;

  preConfigure = ''
    rm -rf _build _install _runtest

    # We don't use autoreconfHook because libtoolize and autoheader are
    # incompatible with ocaml-flambda
    autoconf --force
  '';

  # SHELL: the Makefile's /usr/bin/env bash does not exist in the build sandbox.
  doCheck = true;
  checkPhase =
    ''
      runHook preCheck
    ''
    + lib.optionalString ocamltest ''
      # See https://github.com/NixOS/nixpkgs/issues/419771.
      # The filenames in testsuite/tests/unicode get mangled by the cc and ld
      # wrappers used by nix with clang: the magic shell variables disable them.
      NIX_CC_USE_RESPONSE_FILE=0 NIX_LD_USE_RESPONSE_FILE=0 \
        make SHELL="$SHELL" ci
    ''
    + lib.optionalString withJsoo ''
      # The tests of the js_of_ocaml that the package ships, as built with it.
      make SHELL="$SHELL" jsoo-test
    ''
    + ''
      runHook postCheck
    '';

  postInstall =
    ''
      $out/bin/generate_cached_generic_functions.exe $out/lib/ocaml/cached-generic-functions
    ''
    + lib.optionalString withJsoo ''
      make SHELL="$SHELL" jsoo-install-shipped AST_DEPENDENT_LIBS_PREFIX="$out"
      ${wrapWasmOfOcaml}
    ''
    # Get rid of unused artifacts
    + ''
      rm -f $out/bin/dumpobj.byte
      rm -f $out/bin/extract_externals.byte
      rm -f $out/bin/generate_cached_generic_functions.exe
      rm -f $out/bin/ocamlcp
      rm -f $out/bin/ocamlmklib.byte
      rm -f $out/bin/ocamlmktop.byte
      rm -f $out/bin/ocamlobjinfo.byte
      rm -f $out/bin/ocamlopt.byte
      rm -f $out/bin/ocamlprof
      rm -f $out/lib/ocaml/expunge
    '';

  postFixup = ''
    remove-references-to -t ${dune} $out/lib/ocaml/Makefile.config
  '';

  shellHook =
    let
      astDependentLibsCommands =
        if needsPpxlibSources then
          "  make ppxlib-build        - Build ppxlib and its dependencies\n"
          + "  make ppxlib-install      - Install them (AST_DEPENDENT_LIBS_PREFIX=...)\n"
        else
          "  (make ppxlib-build needs this shell built with withAstDependentLibs=true)\n";
      jsooCommands =
        if withJsoo then
          "  make jsoo-build          - Build js_of_ocaml, wasm_of_ocaml and their JSIR stdlibs\n"
          + "  make jsoo-install        - Install them (AST_DEPENDENT_LIBS_PREFIX=...)\n"
          + "  make jsoo-test           - Run core JSOO compiler and JS/Wasm regressions\n"
          + "  make test-without-jsir   - Run all tests but the JSIR ones\n"
        else
          "  (make jsoo-* targets, and the JSIR tests of make test, need this shell\n"
          + "   built with withJsoo=true)\n";
      merlinCommands =
        if withMerlin then
          "  make merlin-build        - Build Merlin\n"
          + "  make merlin-test         - Run the Merlin tests\n"
          + "  make merlin-promote      - Promote Merlin test output\n"
        else
          "  (make merlin-* targets need this shell built with withMerlin=true,\n"
          + "   as the flake's devShell does)\n";
    in
    ''
      prefix="$(pwd)/_install"

      cat >&2 << EOF
      OxCaml $version Development Environment
      ===============================''${version//?/=}

      Available commands:
        configurePhase           - Pre-build setup
        make boot-compiler       - Quick build (recommended for development)
        make boot-_install       - Quick install (recommended for development)
        make fmt                 - Auto-format code
        make                     - Full build
        make install             - Install
        make test                - Run all tests
        make test-one TEST=...   - Run a single test
      ${astDependentLibsCommands}${jsooCommands}${merlinCommands}EOF
    '';

  meta =
    { } // (if framePointers && !pkgs.stdenv.hostPlatform.isx86_64 then { broken = true; } else { });

  passthru = {
    inherit
      ocaml_4_14_2
      ocaml_5_4_0
      ocamlformat
      lldb
      mkPpxlibLibs
      mkJsooLibs
      mkJsooSmokeTest
      mkInstalledLibrariesCheck
      mkMerlinPackages
      ;
  };

  env =
    lib.optionalAttrs (withJsoo && gitRev != null) { JSOO_GIT_VERSION = "ox-${gitRev}"; }
    // lib.optionalAttrs withJsoo { OXCAML_WITH_JSIR = "true"; }
    // lib.optionalAttrs needsPpxlibSources ppxlibSources
    // lib.optionalAttrs withJsoo jsooSources
    // lib.optionalAttrs (withJsoo && withJsooTestSources) jsooTestSources;
}
stdenv.mkDerivation {
  pname = "oxcaml";
  version = "5.4.0+ox";
  inherit src configureFlags;

  OXCAML_LLDB = if oxcamlLldb then "${lldb}/bin/lldb" else null;
  OXCAML_CLANG = if oxcamlClang then "${clang}/bin/clang" else null;

  enableParallelBuilding = true;
  separateDebugInfo = false;
  dontStrip = true;

  # Build js_of_ocaml and the libraries it needs along with the compiler.
  makeFlags = lib.optionals withJsoo [ "WITH_JSOO=1" ];

  # Disable _multioutConfig hook which adds --libdir=$out/lib into
  # configureFlags when separateDebugInfo is enabled, breaking OCaml's configure
  # step, which expects --libdir to be $out/lib/ocaml
  setOutputFlags = false;

  nativeBuildInputs = [
    pkgs.autoconf
    menhir
    ocaml_5_4_0
    editorOcamlPackages.ocaml-lsp
    editorOcamlPackages.merlin
    editorOcamlPackages.dot-merlin-reader
    ocamlIndex
    dune
    pkgs.pkg-config
    pkgs.rsync
    pkgs.which
    pkgs.parallel
    gfortran # Required for Bigarray Fortran tests
    ocamlformat # required for make fmt
    pkgs.removeReferencesTo
  ]
  ++ (if pkgs.stdenv.isDarwin then [ pkgs.cctools ] else [ pkgs.libtool ]) # cctools provides Apple libtool on macOS
  ++ lib.optional oxcamlLldb pkgs.python312
  ++ lib.optionals withMerlin merlinDev.devNativeBuildInputs
  ++ lib.optionals withJsoo jsooTools;

  buildInputs = [
    pkgs.llvm # llvm-objcopy is used for debuginfo
    ]
  ++ lib.optional withMerlin merlinDev.devBuildInputs;

  # Nothing here runs libtool, so stop stdenv's configurePhase from rewriting
  # sys_lib_search_path in the checked-in build-aux/ltmain.sh.
  dontFixLibtool = true;

  preConfigure = ''
    rm -rf _build _install _runtest

    # We don't use autoreconfHook because libtoolize and autoheader are
    # incompatible with ocaml-flambda
    autoconf --force
  '';

  # SHELL: the Makefile's /usr/bin/env bash does not exist in the build sandbox.
  doCheck = true;
  checkPhase =
    ''
      runHook preCheck
    ''
    + lib.optionalString ocamltest ''
      # See https://github.com/NixOS/nixpkgs/issues/419771.
      # The filenames in testsuite/tests/unicode get mangled by the cc and ld
      # wrappers used by nix with clang: the magic shell variables disable them.
      NIX_CC_USE_RESPONSE_FILE=0 NIX_LD_USE_RESPONSE_FILE=0 \
        make SHELL="$SHELL" ci
    ''
    + lib.optionalString withJsoo ''
      # The tests of the js_of_ocaml that the package ships, as built with it.
      make SHELL="$SHELL" jsoo-test
    ''
    + ''
      runHook postCheck
    '';

  postInstall =
    ''
      $out/bin/generate_cached_generic_functions.exe $out/lib/ocaml/cached-generic-functions
    ''
    + lib.optionalString withJsoo ''
      make SHELL="$SHELL" jsoo-install-shipped AST_DEPENDENT_LIBS_PREFIX="$out"
      ${wrapWasmOfOcaml}
    ''
    # Get rid of unused artifacts
    + ''
      rm -f $out/bin/dumpobj.byte
      rm -f $out/bin/extract_externals.byte
      rm -f $out/bin/generate_cached_generic_functions.exe
      rm -f $out/bin/ocamlcp
      rm -f $out/bin/ocamlmklib.byte
      rm -f $out/bin/ocamlmktop.byte
      rm -f $out/bin/ocamlobjinfo.byte
      rm -f $out/bin/ocamlopt.byte
      rm -f $out/bin/ocamlprof
      rm -f $out/lib/ocaml/expunge
    '';

  postFixup = ''
    remove-references-to -t ${dune} $out/lib/ocaml/Makefile.config
  '';

  shellHook =
    let
      astDependentLibsCommands =
        if needsPpxlibSources then
          "  make ppxlib-build        - Build ppxlib and its dependencies\n"
          + "  make ppxlib-install      - Install them (AST_DEPENDENT_LIBS_PREFIX=...)\n"
        else
          "  (make ppxlib-build needs this shell built with withAstDependentLibs=true)\n";
      jsooCommands =
        if withJsoo then
          "  make jsoo-build          - Build js_of_ocaml, wasm_of_ocaml and their JSIR stdlibs\n"
          + "  make jsoo-install        - Install them (AST_DEPENDENT_LIBS_PREFIX=...)\n"
          + "  make jsoo-test           - Run core JSOO compiler and JS/Wasm regressions\n"
          + "  make test-without-jsir   - Run all tests but the JSIR ones\n"
        else
          "  (make jsoo-* targets, and the JSIR tests of make test, need this shell\n"
          + "   built with withJsoo=true)\n";
      merlinCommands =
        if withMerlin then
          "  make merlin-build        - Build Merlin\n"
          + "  make merlin-test         - Run the Merlin tests\n"
          + "  make merlin-promote      - Promote Merlin test output\n"
        else
          "  (make merlin-* targets need this shell built with withMerlin=true,\n"
          + "   as the flake's devShell does)\n";
    in
    ''
      prefix="$(pwd)/_install"

      cat >&2 << EOF
      OxCaml $version Development Environment
      ===============================''${version//?/=}

      Available commands:
        configurePhase           - Pre-build setup
        make boot-compiler       - Quick build (recommended for development)
        make boot-_install       - Quick install (recommended for development)
        make fmt                 - Auto-format code
        make                     - Full build
        make install             - Install
        make test                - Run all tests
        make test-one TEST=...   - Run a single test
      ${astDependentLibsCommands}${jsooCommands}${merlinCommands}EOF
    '';

  meta =
    { } // (if framePointers && !pkgs.stdenv.hostPlatform.isx86_64 then { broken = true; } else { });

  passthru = {
    inherit
      ocaml_4_14_2
      ocaml_5_4_0
      ocamlformat
      lldb
      mkPpxlibLibs
      mkJsooLibs
      mkJsooSmokeTest
      mkInstalledLibrariesCheck
      mkMerlinPackages
      ;
  };

  env =
    lib.optionalAttrs (withJsoo && gitRev != null) { JSOO_GIT_VERSION = "ox-${gitRev}"; }
    // lib.optionalAttrs withJsoo { OXCAML_WITH_JSIR = "true"; }
    // lib.optionalAttrs needsPpxlibSources ppxlibSources
    // lib.optionalAttrs withJsoo jsooSources
    // lib.optionalAttrs (withJsoo && withJsooTestSources) jsooTestSources;
}
```
**oxcaml/default.nix**
- **What**: The core build logic for the OxCaml compiler, including bootstrapping, toolchain integration (Merlin, JSOO), and source patching.
- **How**: Leverages `stdenv` and `clangStdenv` based on feature flags, patches upstream OCaml source, and constructs complex derivation trees for internal libraries (ppxlib, jsoo) using `mkAstDependentLibsBuild`.
- **Why**: OxCaml requires a custom build pipeline because standard OCaml packages don't support the specific performance patches and bootstrapping requirements (like those for ARM64) needed for this fork. It handles the "Mapping Error" of trying to build a specialized compiler using a generic, unmodified toolchain.

[ Prompt: 187.6 t/s | Generation: 5.0 t/s ]


