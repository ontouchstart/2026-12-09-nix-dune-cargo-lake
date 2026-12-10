all:make-cargo make-dune make-lake;
make-cargo:;docker compose run --rm cargo make
make-dune:;docker compose run --rm dune make
make-lake:;docker compose run --rm lake make
llama-cli:;nix run . -- cli -hf ggml-org/gemma-4-12B-it-GGUF:Q8_0 --reasoning on  --reasoning-effort max  
llama-serve:;nix run . -- serve -hf ggml-org/gemma-4-12B-it-GGUF:Q8_0 --reasoning on  --reasoning-effort max  
oxcaml:;git clone https://github.com/oxcaml/oxcaml.git
