.DEFAULT_GOAL := app
include toolchain/Makefile

APP := build/KritaCL.app
BIN := $(APP)/Contents/MacOS/KritaCL
CL := ./build/clself

.PHONY: app run check smoke
app: $(BIN)

build/KritaCL.icns: build/clself icon.clproj examples/icon.cl src/native.cl src/graphics.cl src/cocoa.cl src/png.cl
	@set -eu; \
	mkdir -p build/KritaCL.iconset; \
	$(CL) build icon.clproj makeIcon --allow-procedures -o build/icon-$$$$; \
	mv build/icon-$$$$ build/icon; \
	build/icon; \
	iconutil -c icns build/KritaCL.iconset -o $@

build/example: build/clself example.clproj $(wildcard src/*.cl) examples/landscape.cl
	@set -eu; \
	$(CL) build example.clproj example --allow-procedures -o build/example-$$$$; \
	mv build/example-$$$$ $@

build/sample.ora: build/example
	build/example --resource

build/motion.png: build/clself motion.clproj $(wildcard src/*.cl) examples/motion.cl
	@set -eu; \
	$(CL) build motion.clproj motionExample --allow-procedures -o build/motion-$$$$; \
	mv build/motion-$$$$ build/motion; \
	build/motion

$(BIN): KritaCL.clproj $(wildcard src/*.cl) macOS/Info.plist build/clself build/sample.ora build/motion.png build/KritaCL.icns
	@set -eu; \
	mkdir -p $(dir $@) $(APP)/Contents/Resources; \
	cp build/KritaCL.icns build/sample.ora build/motion.png $(APP)/Contents/Resources/; \
	$(CL) build KritaCL.clproj main --allow-procedures -o build/KritaCL.$$$$; \
	mv build/KritaCL.$$$$ $@; \
	cp macOS/Info.plist $(APP)/Contents/Info.plist; \
	codesign --force -s - --identifier io.github.jason920612.KritaCL $(APP); \
	codesign --verify --strict $(APP)

run: app
	open $(APP)

.PHONY: bench
bench: build/clself
	@set -eu; \
	$(CL) build benchmark.clproj runBench --allow-procedures -o build/bench-$$$$; \
	mv build/bench-$$$$ build/bench; \
	build/bench

check: build/clself
	@set -eu; \
	$(CL) check src/paint_math.cl --strict; \
	$(CL) check src/filter_math.cl --strict; \
	for name in native callback paint controller filter import clipboard ora kra kra-read animation export vector text color affine cursor document; do \
	    entry=main; if test "$$name" = native; then entry=probe; fi; \
	    if test "$$name" = import; then entry=testImport; fi; \
	    if test "$$name" = ora; then entry=testOra; fi; \
	    if test "$$name" = kra; then entry=testKra; fi; \
	    if test "$$name" = kra-read; then entry=testKraRead; fi; \
	    if test "$$name" = export; then entry=testExport; fi; \
	    if test "$$name" = document; then entry=testDocument; fi; \
	    $(CL) build "$$name-tests.clproj" "$$entry" --allow-procedures -o build/check-$$name-$$$$; \
	    mv build/check-$$name-$$$$ build/check-$$name; \
	    build/check-$$name; \
	done

smoke: app example
	$(BIN) --smoke
	$(BIN) --smoke-open build/landscape.ora
	$(BIN) --smoke-example
	$(BIN) --smoke-motion

.PHONY: example package
example: build/example build/motion.png
	build/example

package: app
	@set -eu; \
	codesign --verify --strict $(APP); \
	stage=$$(mktemp -d "$$PWD/build/package.XXXXXXXX"); \
	trap 'rm -rf "$$stage"' EXIT; \
	ditto -c -k --keepParent --norsrc --noextattr $(APP) "$$stage/KritaCL-arm64.zip"; \
	ditto -x -k "$$stage/KritaCL-arm64.zip" "$$stage/extracted"; \
	codesign --verify --strict "$$stage/extracted/KritaCL.app"; \
	mv "$$stage/KritaCL-arm64.zip" build/KritaCL-arm64.zip; \
	unzip -tq build/KritaCL-arm64.zip; \
	shasum -a 256 build/KritaCL-arm64.zip
