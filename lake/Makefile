dev:
	nix develop

hello:
	nix develop --command bash -c 'lake new hello'

hello.build:	hello
	nix develop --command bash -c 'cd hello && lake build --verbose' > hello.build

clean:
	rm -rf hello hello.build
