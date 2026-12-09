dev:
	nix develop

hello:
	nix develop --command bash -c 'cargo new hello'

hello.build:	hello
	nix develop --command bash -c 'cd hello && cargo build --verbose' 2> hello.build
	./hello/target/debug/hello

clean:
	rm -rf hello hello.build

