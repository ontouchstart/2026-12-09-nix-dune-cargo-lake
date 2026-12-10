all:	run

hello:
	nix develop --command bash -c 'lake new hello'

build:	hello
	nix develop --command bash -c 'cd hello && lake build --verbose' > hello.build

run:	build
	./hello/.lake/build/bin/hello

clean:
	rm -rf hello hello.build

