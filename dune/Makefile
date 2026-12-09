dev:
	nix develop

hello:
	nix develop --command bash -c 'mkdir -p hello/bin && \
		echo "(lang dune 3.23)" > hello/dune-project && \
		echo "let () = print_endline \"Hello, World!\"" > hello/bin/main.ml && \
		echo "(executable (name main))" > hello/bin/dune'

build: hello
	nix develop --command bash -c 'cd hello && dune build ./bin && dune exec ./bin/main.exe --' 1> hello.1 2> hello.2

clean:
	rm -rf hello hello.?

