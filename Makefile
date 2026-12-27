.DEFAULT_GOAL := app
include toolchain/Makefile

APP := build/KritaCL.app
BIN := $(APP)/Contents/MacOS/KritaCL
CL := ./build/clself

.PHONY: app run check smoke
app: $(BIN)

$(BIN): KritaCL.clproj $(wildcard src/*.cl) macOS/Info.plist build/clself
	@set -eu; \
	mkdir -p $(dir $@); \
	$(CL) build KritaCL.clproj main --allow-procedures -o build/KritaCL.$$$$; \
	mv build/KritaCL.$$$$ $@; \
	cp macOS/Info.plist $(APP)/Contents/Info.plist; \
	codesign --force -s - --identifier io.github.jason920612.KritaCL $(APP); \
	codesign --verify --strict $(APP)

run: app
	open $(APP)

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

.PHONY: example package
example: build/clself
	@set -eu; \
	$(CL) build example.clproj example --allow-procedures -o build/example-$$$$; \
	mv build/example-$$$$ build/example; \
	build/example

package: app
	@set -eu; \
	codesign --verify --strict $(APP); \
	ditto -c -k --keepParent --sequesterRsrc $(APP) build/KritaCL-arm64.zip; \
	unzip -tq build/KritaCL-arm64.zip; \
	shasum -a 256 build/KritaCL-arm64.zip
