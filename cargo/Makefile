all:	run

hello:
	nix develop --command bash -c 'cargo new hello'

build:	hello
	nix develop --command bash -c 'cd hello && cargo build --verbose' 2> hello.build

run:	hello
	nix develop --command bash -c 'cd hello && cargo run'

clean:
	rm -rf hello hello.build

