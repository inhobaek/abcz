.PHONY: build run clean

build:
	./build.sh

run: build
	open "dist/abcz.app"

clean:
	rm -rf dist
