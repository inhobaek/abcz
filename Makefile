.PHONY: build universal run clean

build:
	./build.sh

universal:
	ARCHS=universal ./build.sh

run: build
	open "dist/abcz.app"

clean:
	rm -rf dist
