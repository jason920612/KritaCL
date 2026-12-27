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

build/example: build/clself example.clproj $(wildcard src/*.cl) brushes/blossom.cl examples/landscape.cl examples/halo.cl examples/twilight.cl examples/crane.cl examples/aurora.cl examples/aurora_print.cl examples/fireflies.cl
	@set -eu; \
	$(CL) build example.clproj example --allow-procedures -o build/example-$$$$; \
	mv build/example-$$$$ $@

.PHONY: interop-kpp
interop-kpp: build/clself
	@set -eu; \
	root="$$(dirname "$(KRITA_BIN)")/../Resources/krita"; \
	test -d "$$root/paintoppresets" && test -d "$$root/bundles" || { echo 'Set KRITA_BIN to an installed Krita executable.'; exit 1; }; \
	stage=$$(mktemp -d "$$PWD/build/kpp.XXXXXXXX"); trap 'rm -rf "$$stage"' EXIT; \
	$(CL) build kpp-tests.clproj checkLocalKpp --allow-procedures -o "$$stage/test"; \
	"$$stage/test" "$$stage/temporary.plist" build/kpp-results.txt "$$root"/paintoppresets/*.kpp "$$root"/bundles/*.bundle

.PHONY: example-myb compare-myb
example-myb: build/myb.png

MYB_PRESETS := examples/myb/Reeds.myb examples/myb/ReedsWet.myb
MYB_PREVIEWS := build/Reeds_prev.png build/ReedsWet_prev.png
build/myb.png: build/clself myb-example.clproj $(wildcard src/*.cl) brushes/blossom.cl examples/myb.cl $(MYB_PRESETS)
	@set -eu; \
	$(CL) build myb-example.clproj mybExample --allow-procedures -o build/myb-example-$$$$; \
	mv build/myb-example-$$$$ build/myb-example; \
	build/myb-example

$(MYB_PREVIEWS): build/myb.png
	@test -s "$@" || build/myb-example

.PHONY: example-postcard
example-postcard: build/postcard.ora
build/postcard.ora: build/clself postcard-example.clproj $(wildcard src/*.cl) brushes/blossom.cl examples/beacon.cl examples/postcard.cl
	@set -eu; \
	$(CL) build postcard-example.clproj postcardExample --allow-procedures -o build/postcard-$$$$; \
	mv build/postcard-$$$$ build/postcard; \
	build/postcard

.PHONY: example-courier
example-courier: build/courier.ora
build/courier.ora: build/clself courier-example.clproj $(wildcard src/*.cl) brushes/blossom.cl examples/courier.cl
	@set -eu; \
	$(CL) build courier-example.clproj courierExample --allow-procedures -o build/courier-$$$$; \
	mv build/courier-$$$$ build/courier; \
	build/courier

.PHONY: example-kites
example-kites: build/kites.ora
build/kites.ora: build/clself kites-example.clproj $(wildcard src/*.cl) brushes/blossom.cl examples/beacon.cl examples/kites.cl
	@set -eu; \
	$(CL) build kites-example.clproj kitesExample --allow-procedures -o build/kites-$$$$; \
	mv build/kites-$$$$ build/kites; \
	build/kites

.PHONY: example-beacon
example-beacon: build/clself beacon-example.clproj $(wildcard src/*.cl) brushes/blossom.cl examples/beacon.cl
	@set -eu; \
	$(CL) build beacon-example.clproj beaconExample --allow-procedures -o build/beacon-$$$$; \
	mv build/beacon-$$$$ build/beacon; \
	build/beacon

.PHONY: compare-masks
compare-masks: build/clself tests/mask_reference.cl tests/mask_reference.csv
	@set -eu; \
	stage=$$(mktemp -d "$$PWD/build/masks.XXXXXXXX"); \
	trap 'rm -rf "$$stage"' EXIT; \
	$(CL) build tests/mask_reference.cl maskReference --allow-procedures -o "$$stage/run"; \
	"$$stage/run" > "$$stage/alpha.csv"; \
	cmp tests/mask_reference.csv "$$stage/alpha.csv"; \
	echo 'Mask arithmetic matches all eight 256-sample Krita 5.3.5 reference rows'

compare-myb: build/clself myb-tests.clproj $(wildcard src/*.cl tests/myb*.cl) brushes/blossom.cl $(MYB_PRESETS)
	@set -eu; \
	$(CL) build myb-tests.clproj measureMyb --allow-procedures -o build/myb-compare-$$$$; \
	mv build/myb-compare-$$$$ build/myb-compare; \
	build/myb-compare

.PHONY: example-natural
example-natural: build/natural.png

build/natural.png: build/clself natural-example.clproj $(wildcard src/*.cl) brushes/blossom.cl examples/natural.cl
	@set -eu; \
	$(CL) build natural-example.clproj naturalExample --allow-procedures -o build/natural-example-$$$$; \
	mv build/natural-example-$$$$ build/natural-example; \
	build/natural-example

.PHONY: example-special
example-special: build/special.png

build/special.png: build/clself special-example.clproj $(wildcard src/*.cl) brushes/blossom.cl examples/special.cl
	@set -eu; \
	$(CL) build special-example.clproj specialExample --allow-procedures -o build/special-example-$$$$; \
	mv build/special-example-$$$$ build/special-example; \
	build/special-example

.PHONY: example-dynamics
example-dynamics: build/dynamics.png

build/dynamics.png: build/clself dynamics-example.clproj $(wildcard src/*.cl) brushes/blossom.cl examples/dynamics.cl
	@set -eu; \
	$(CL) build dynamics-example.clproj dynamicsExample --allow-procedures -o build/dynamics-example-$$$$; \
	mv build/dynamics-example-$$$$ build/dynamics-example; \
	build/dynamics-example

.PHONY: example-kpp
example-kpp: build/Studio.bundle

build/Studio.bundle: build/clself kpp-tests.clproj $(wildcard src/*.cl) $(wildcard tests/kpp*.cl) brushes/blossom.cl
	@set -eu; \
	$(CL) build kpp-tests.clproj makeKppDemo --allow-procedures -o build/kpp-demo-$$$$; \
	mv build/kpp-demo-$$$$ build/kpp-demo; \
	build/kpp-demo

.PHONY: example-layers
example-layers: build/clself
	@set -eu; \
	$(CL) build example.clproj firefliesExample --allow-procedures -o build/fireflies-$$$$; \
	mv build/fireflies-$$$$ build/fireflies; \
	build/fireflies

build/aurora.ora: build/example
	build/example --aurora

build/aurora-300ppi.kra: build/example
	build/example --aurora-print

build/crane.svg: build/example
	build/example --crane

build/sample.ora: build/example
	build/example --resource

build/halo.ora: build/example
	build/example --halo

build/twilight.ora: build/example
	build/example --mask

build/twilight.kra: build/example build/twilight.ora
	build/example --mask-kra

build/twilight.psd: build/example build/twilight.ora
	build/example --mask-psd

build/motion.png: build/clself motion.clproj $(wildcard src/*.cl) brushes/blossom.cl examples/motion.cl
	@set -eu; \
	$(CL) build motion.clproj motionExample --allow-procedures -o build/motion-$$$$; \
	mv build/motion-$$$$ build/motion; \
	build/motion

build/brushes.png: build/clself brush-example.clproj $(wildcard src/*.cl) brushes/blossom.cl examples/brushes.cl
	@set -eu; \
	$(CL) build brush-example.clproj brushExample --allow-procedures -o build/brushes-$$$$; \
	mv build/brushes-$$$$ build/brushes; \
	build/brushes

build/effects.png: build/clself effect-example.clproj $(wildcard src/*.cl) brushes/blossom.cl examples/brushes.cl examples/effects.cl
	@set -eu; \
	$(CL) build effect-example.clproj effectExample --allow-procedures -o build/effects-$$$$; \
	mv build/effects-$$$$ build/effects; \
	build/effects

$(BIN): KritaCL.clproj $(wildcard src/*.cl) brushes/blossom.cl macOS/Info.plist build/clself build/sample.ora build/halo.ora build/twilight.ora build/crane.svg build/aurora.ora build/postcard.ora build/courier.ora build/kites.ora build/motion.png build/KritaCL.icns build/Studio.bundle $(MYB_PRESETS) $(MYB_PREVIEWS)
	@set -eu; \
	mkdir -p $(dir $@) $(APP)/Contents/Resources; \
	cp build/KritaCL.icns build/sample.ora build/halo.ora build/twilight.ora build/crane.svg build/aurora.ora build/postcard.ora build/courier.ora build/kites.ora build/motion.png build/Studio.bundle $(MYB_PRESETS) $(MYB_PREVIEWS) $(APP)/Contents/Resources/; \
	$(CL) build KritaCL.clproj main --allow-procedures -o build/KritaCL.$$$$; \
	mv build/KritaCL.$$$$ $@; \
	cp macOS/Info.plist $(APP)/Contents/Info.plist; \
	codesign --force -s - --identifier io.github.jason920612.KritaCL $(APP); \
	codesign --verify --strict $(APP)

run: app
	open $(APP)

.PHONY: bench bench-history bench-swap bench-swap-a4 bench-large
bench-large: build/clself
	@set -eu; \
	dir=$$(mktemp -d "$$PWD/build/large.XXXXXXXX"); \
	trap 'rm -rf "$$dir"' EXIT; \
	$(CL) build a4-tests.clproj benchLargeCanvas --allow-procedures -o "$$dir/run"; \
	for mode in 4k a3 8k; do \
	    echo "$$mode"; \
	    /usr/bin/time -l "$$dir/run" --$$mode >"$$dir/measure" 2>&1 || { cat "$$dir/measure"; exit 1; }; \
	    grep -E ' OK$$| real |peak memory footprint' "$$dir/measure"; \
	done

# Optional full A4 replay. Record one CRC per plane and one for the
# composite at each step instead of writing 10 GB of uncompressed traces.
bench-swap-a4: build/clself
	@set -eu; \
	dir=$$(mktemp -d "$$PWD/build/swap-a4.XXXXXXXX"); \
	trap 'rm -rf "$$dir"' EXIT; \
	$(CL) build swap-bench.clproj runSwapA4 --allow-procedures -o "$$dir/run"; \
	for mode in reference medium low; do \
	    "$$dir/run" --$$mode >"$$dir/$$mode.log" || { tail -4 "$$dir/$$mode.log"; exit 1; }; \
	    grep '^A4CRC ' "$$dir/$$mode.log" >"$$dir/$$mode.crc"; \
	    test "$$(wc -l <"$$dir/$$mode.crc")" -eq 72; \
	    cmp "$$dir/reference.crc" "$$dir/$$mode.crc"; \
	    tail -3 "$$dir/$$mode.log"; \
	done; \
	echo "A4 checksums match at all 72 checkpoints"

bench-swap: build/clself
	@set -eu; \
	dir=$$(mktemp -d "$$PWD/build/swap-bench.XXXXXXXX"); \
	trap 'rm -f "$$dir/trace.bin" "$$dir/run"; rmdir "$$dir"' EXIT; \
	$(CL) build swap-bench.clproj runSwapBench --allow-procedures -o "$$dir/run"; \
	(cd "$$dir" && ./run --reference && ./run --medium && ./run --low)

bench-history: build/clself
	@set -eu; \
	$(CL) build benchmark.clproj runHistoryBench --allow-procedures -o build/bench-history-$$$$; \
	mv build/bench-history-$$$$ build/bench-history; \
	build/bench-history

bench: build/clself bench-history bench-swap
	@set -eu; \
	$(CL) build benchmark.clproj runBench --allow-procedures -o build/bench-$$$$; \
	mv build/bench-$$$$ build/bench; \
	build/bench --tiles; \
	build/bench

# Reuse one stroke sequence and one VM counter reader with both engines.
# Only the baseline's test driver changes. Leave its src/ tree untouched.
.PHONY: bench-compare compare-tiles
DENSE_REF := 3cfe25fbc2bd5eb24eb209261387fac17684d123
bench-compare: build/clself
	@set -eu; \
	ref=$(DENSE_REF); \
	git cat-file -e "$$ref^{commit}" 2>/dev/null || { echo 'Fetch v0.30.0 first (git fetch origin tag v0.30.0)'; exit 1; }; \
	dir=$$(mktemp -d "$$PWD/build/compare.XXXXXXXX"); \
	git archive "$$ref" src brushes tests/plane_history.cl benchmark.clproj >"$$dir/baseline.tar"; \
	tar -xf "$$dir/baseline.tar" -C "$$dir"; \
	cat tests/benchmark.cl src/footprint.cl tests/bench_tiles.cl tests/bench_dense.cl >"$$dir/tests/benchmark.cl"; \
	(cd "$$dir" && "$(CURDIR)/build/clself" build benchmark.clproj runBench --allow-procedures -o dense); \
	$(CL) build benchmark.clproj runBench --allow-procedures -o "$$dir/sparse"; \
	for i in 1 2 3; do \
	    echo "v0.30.0 ($$i/3)"; "$$dir/dense" --tiles; \
	    echo "Current ($$i/3)"; "$$dir/sparse" --tiles; \
	done

# The two source trees and all binary captures are private to this run.
compare-tiles: build/clself
	@set -eu; \
	git cat-file -e "$(DENSE_REF)^{commit}" 2>/dev/null || { echo 'Fetch v0.30.0 first (git fetch origin tag v0.30.0)'; exit 1; }; \
	dir=$$(mktemp -d "$$PWD/build/pixels.XXXXXXXX"); \
	mkdir "$$dir/old" "$$dir/new"; \
	git archive $(DENSE_REF) src brushes KritaCL.clproj >"$$dir/baseline.tar"; \
	tar -xf "$$dir/baseline.tar" -C "$$dir/old"; \
	cp -R src brushes KritaCL.clproj "$$dir/new/"; \
	for name in old new; do \
	    dest="$$dir/$$name"; \
	    cp tests/tile_trace.cl tests/tile_bytes.cl "$$dest/"; \
	    if test "$$name" = old; then cat tests/tile_legacy.cl >>"$$dest/tile_bytes.cl"; fi; \
	    sed '$$d' "$$dest/KritaCL.clproj" >"$$dest/replay.clproj"; \
	    echo ', "tile_trace.cl", "tile_bytes.cl" ];' >>"$$dest/replay.clproj"; \
	    (cd "$$dest" && "$(CURDIR)/build/clself" build replay.clproj replayTiles --allow-procedures -o replay && ./replay cold); \
	done; \
	(cd "$$dir/new" && ./replay pinned); \
	cmp "$$dir/old/pixels.bin" "$$dir/new/pixels.bin"; \
	cmp "$$dir/old/pixels.bin" "$$dir/new/pinned.bin"; \
	echo '27 checkpoints and 7,542,207 bytes match v0.30.0 for cold and pinned layers'

check: build/clself
	@set -eu; \
	$(CL) check src/paint_math.cl --strict; \
	$(CL) check src/filter_math.cl --strict; \
	$(CL) check benchmark.clproj > /dev/null; \
	for source in brushes/*.cl; do $(CL) check "$$source" --strict; done; \
	for name in native callback paint controller filter import clipboard ora kra kra-read animation export vector text color affine cursor document canvas view engines effects dock folders selection feather mask kra-mask language warp psd adjust path ramp a4 tiles history swap layers save kpp dynamics special natural myb colorize matte clone link fill-panel generated; do \
	    entry=main; if test "$$name" = native; then entry=probe; fi; \
	    if test "$$name" = import; then entry=testImport; fi; \
	    if test "$$name" = ora; then entry=testOra; fi; \
	    if test "$$name" = kra; then entry=testKra; fi; \
	    if test "$$name" = kra-read; then entry=testKraRead; fi; \
	    if test "$$name" = export; then entry=testExport; fi; \
	    if test "$$name" = document; then entry=testDocument; fi; \
	    if test "$$name" = canvas; then entry=testCanvas; fi; \
	    if test "$$name" = view; then entry=testView; fi; \
	    if test "$$name" = engines; then entry=testEngines; fi; \
	    if test "$$name" = effects; then entry=testEffects; fi; \
	    if test "$$name" = dock; then entry=testDock; fi; \
	    if test "$$name" = folders; then entry=testFolders; fi; \
	    if test "$$name" = selection; then entry=testSelection; fi; \
	    if test "$$name" = feather; then entry=testFeather; fi; \
	    if test "$$name" = mask; then entry=testMask; fi; \
	    if test "$$name" = kra-mask; then entry=testKraMasks; fi; \
	    if test "$$name" = language; then entry=testLanguage; fi; \
	    if test "$$name" = warp; then entry=testWarp; fi; \
	    if test "$$name" = psd; then entry=testPSD; fi; \
	    if test "$$name" = adjust; then entry=testAdjust; fi; \
	    if test "$$name" = path; then entry=testPath; fi; \
	    if test "$$name" = ramp; then entry=testRamp; fi; \
	    if test "$$name" = a4; then entry=testA4; fi; \
	    if test "$$name" = tiles; then entry=testTiles; fi; \
	    if test "$$name" = history; then entry=testHistory; fi; \
	    if test "$$name" = swap; then entry=testSwap; fi; \
	    if test "$$name" = save; then entry=testSave; fi; \
	    if test "$$name" = kpp; then entry=testKpp; fi; \
	    if test "$$name" = dynamics; then entry=testDynamics; fi; \
	    if test "$$name" = special; then entry=testSpecial; fi; \
	    if test "$$name" = natural; then entry=testNatural; fi; \
	    if test "$$name" = myb; then entry=testMyb; fi; \
	    if test "$$name" = matte; then entry=testMatte; fi; \
	    if test "$$name" = layers; then entry=testManyLayers; fi; \
	    if test "$$name" = clone; then entry=testCloneLayer; fi; \
	    if test "$$name" = link; then entry=testLinked; fi; \
	    if test "$$name" = fill-panel; then entry=testFillPanel; fi; \
	    if test "$$name" = generated; then entry=testSourceEdits; fi; \
	    $(CL) build "$$name-tests.clproj" "$$entry" --allow-procedures -o build/check-$$name-$$$$; \
	    mv build/check-$$name-$$$$ build/check-$$name; \
	    if test "$$name" = link; then (cd build && ulimit -n 64 && ./check-link); \
	    elif test "$$name" = generated; then build/check-generated "$$PWD/docs/courier.png"; \
	    else build/check-$$name; fi; \
	done; \
	for entry in testSourcePanel testFillCore testOraSources; do \
	    name=generated; if test "$$entry" = testSourcePanel; then name=fill-panel; fi; \
	    $(CL) build "$$name-tests.clproj" "$$entry" --allow-procedures -o build/$$entry-$$$$; \
	    mv build/$$entry-$$$$ build/$$entry; \
	    build/$$entry; \
	done

smoke: app example
	$(BIN) --smoke
	$(BIN) --smoke-open build/landscape.ora
	$(BIN) --smoke-open build/twilight.psd
	$(BIN) --smoke-example
	$(BIN) --smoke-motion
	$(BIN) --smoke-halo
	$(BIN) --smoke-mask
	$(BIN) --smoke-transform
	$(BIN) --smoke-filters
	$(BIN) --smoke-curves
	$(BIN) --smoke-gradient
	$(BIN) --smoke-postcard
	$(BIN) --smoke-courier
	$(BIN) --smoke-kites
	$(BIN) --smoke-open build/aurora-300ppi.kra
	$(BIN) --smoke-kra-save
	$(BIN) --smoke-kpp
	$(BIN) --smoke-myb
	$(BIN) --smoke-open build/crane.svg
	$(BIN) --smoke-english -KritaCL.InterfaceLanguage en
	@set -eu; \
	$(CL) build language-tests.clproj smokeLanguage --allow-procedures -o build/smoke-language-$$$$; \
	mv build/smoke-language-$$$$ build/smoke-language; \
	build/smoke-language
	@set -eu; \
	$(CL) build warp-tests.clproj smokeWarp --allow-procedures -o build/smoke-warp-$$$$; \
	mv build/smoke-warp-$$$$ build/smoke-warp; \
	build/smoke-warp
	@set -eu; \
	$(CL) build canvas-tests.clproj smokeCanvas --allow-procedures -o build/smoke-canvas-$$$$; \
	mv build/smoke-canvas-$$$$ build/smoke-canvas; \
	build/smoke-canvas

.PHONY: example package
example: build/example build/aurora.ora build/aurora-300ppi.kra build/crane.svg build/halo.ora build/twilight.ora build/twilight.kra build/twilight.psd build/motion.png build/brushes.png build/effects.png
	build/example
	build/example --halo-preview
	build/example --mask-preview
	build/example --english
	build/example --transform
	build/example --filters
	build/example --crane-preview
	build/example --aurora-preview

# The standalone preset pack and the distributed app carry the same
# Codelang-generated thumbnails. Do not include any local brush library.
.PHONY: package-myb
package-myb: $(MYB_PRESETS) $(MYB_PREVIEWS)
	@set -eu; \
	stage=$$(mktemp -d "$$PWD/build/myb-pack.XXXXXXXX"); \
	trap 'rm -rf "$$stage"' EXIT; \
	cp $(MYB_PRESETS) $(MYB_PREVIEWS) "$$stage/"; \
	( cd "$$stage" && export TZ=UTC LC_ALL=C && \
	    chmod 644 *.myb *.png && touch -t 202001010000.00 *.myb *.png && \
	    zip -X -q Reeds-MyPaint.zip Reeds.myb Reeds_prev.png ReedsWet.myb ReedsWet_prev.png ); \
	unzip -tq "$$stage/Reeds-MyPaint.zip"; \
	mv "$$stage/Reeds-MyPaint.zip" build/Reeds-MyPaint.zip

package: app package-myb
	@set -eu; \
	codesign --verify --strict $(APP); \
	stage=$$(mktemp -d "$$PWD/build/package.XXXXXXXX"); \
	trap 'rm -rf "$$stage"' EXIT; \
	ditto --norsrc --noextattr $(APP) "$$stage/KritaCL.app"; \
	( cd "$$stage" && export TZ=UTC LC_ALL=C && \
	    find KritaCL.app -exec touch -t 202001010000.00 {} + && \
	    find KritaCL.app -print | sort | zip -X -q KritaCL-arm64.zip -@ ); \
	ditto -x -k "$$stage/KritaCL-arm64.zip" "$$stage/extracted"; \
	codesign --verify --strict "$$stage/extracted/KritaCL.app"; \
	diff -rq $(APP) "$$stage/extracted/KritaCL.app"; \
	mv "$$stage/KritaCL-arm64.zip" build/KritaCL-arm64.zip; \
	unzip -tq build/KritaCL-arm64.zip; \
	shasum -a 256 build/KritaCL-arm64.zip

# Opt-in. Keep Krita's preferences, swap and resource database in a
# disposable home. Use only local fixtures produced by this checkout.
KRITA_BIN ?= /Applications/Krita.app/Contents/MacOS/krita
.PHONY: interop
interop: build/clself example-beacon build/crane.svg build/sample.ora build/halo.ora build/twilight.kra build/twilight.psd
	@set -eu; \
	test -x "$(KRITA_BIN)" || { echo 'Set KRITA_BIN to an installed Krita executable.'; exit 1; }; \
	stage=$$(mktemp -d "$$PWD/build/interop.XXXXXXXX"); \
	trap 'rm -rf "$$stage"' EXIT; \
	$(CL) build interop.clproj checkNativeKrita --allow-procedures -o "$$stage/check"; \
	mkdir "$$stage/home" "$$stage/tmp" "$$stage/cache" "$$stage/data" "$$stage/config" "$$stage/run"; \
	chmod 700 "$$stage/run"; \
	export CFFIXED_USER_HOME="$$stage/home" HOME="$$stage/home" TMPDIR="$$stage/tmp/" QT_QPA_PLATFORM=offscreen; \
	export XDG_RUNTIME_DIR="$$stage/run" XDG_CONFIG_HOME="$$stage/config" XDG_DATA_HOME="$$stage/data" XDG_CACHE_HOME="$$stage/cache"; \
	krita_export() { \
	    "$(KRITA_BIN)" --nosplash --export --export-filename "$$2" "$$1" >"$$stage/export.log" 2>&1 && test -s "$$2" || \
	        { tail -20 "$$stage/export.log"; return 1; }; \
	}; \
	"$(KRITA_BIN)" --version 2>&1 | tail -1; \
	template="$$(dirname "$(KRITA_BIN)")/../Resources/krita/templates/design/.source/DesignpresentationA4portrait_2480x3508_300dpiRGB_8bit_.kra"; \
	if test -f "$$template"; then "$$stage/check" a4-template verify "$$template"; fi; \
	for layout in portrait landscape; do \
	    name="$$stage/a4-$$layout"; \
	    "$$stage/check" "a4-$$layout" write "$$name.kra"; \
	    krita_export "$$name.kra" "$$name-native.kra"; \
	    "$$stage/check" "a4-$$layout" "$$name-native.kra" "$$name-edited.kra"; \
	    krita_export "$$name-edited.kra" "$$name-final.kra"; \
	    "$$stage/check" "a4-$$layout" verify "$$name-final.kra"; \
	done; \
	krita_export "$$PWD/build/beacon.kra" "$$stage/beacon.png"; \
	"$$stage/check" compare-beacon "$$PWD/build/beacon.kra" "$$stage/beacon.png"; \
	krita_export "$$PWD/build/beacon.kra" "$$stage/beacon-native.kra"; \
	"$$stage/check" read-beacon "$$PWD/build/beacon.kra" "$$stage/beacon-native.kra"; \
	krita_export "$$PWD/build/crane.svg" "$$stage/crane.png"; \
	"$$stage/check" compare-svg "$$PWD/build/crane.svg" "$$stage/crane.png"; \
	original="$$PWD/build/sample.ora"; \
	krita_export "$$original" "$$stage/ora.png"; \
	"$$stage/check" compare "$$original" "$$stage/ora.png"; \
	krita_export "$$PWD/build/halo.ora" "$$stage/halo.png"; \
	"$$stage/check" compare "$$PWD/build/halo.ora" "$$stage/halo.png"; \
	krita_export "$$PWD/build/twilight.ora" "$$stage/twilight.png"; \
	"$$stage/check" compare "$$PWD/build/twilight.ora" "$$stage/twilight.png"; \
	krita_export "$$PWD/build/twilight.kra" "$$stage/masked.png"; \
	"$$stage/check" compare "$$PWD/build/twilight.ora" "$$stage/masked.png"; \
	krita_export "$$PWD/build/twilight.kra" "$$stage/sky.kra"; \
	"$$stage/check" read "$$PWD/build/twilight.ora" "$$stage/sky.kra"; \
	krita_export "$$PWD/build/twilight.psd" "$$stage/psd.png"; \
	"$$stage/check" compare "$$PWD/build/twilight.ora" "$$stage/psd.png"; \
	krita_export "$$PWD/build/twilight.psd" "$$stage/psd-sky.kra"; \
	"$$stage/check" read "$$PWD/build/twilight.ora" "$$stage/psd-sky.kra"; \
	krita_export "$$PWD/build/twilight.kra" "$$stage/native-sky.psd"; \
	"$$stage/check" read-psd "$$PWD/build/twilight.ora" "$$stage/native-sky.psd"; \
	"$$stage/check" write-psd "$$original" "$$stage/landscape.psd"; \
	krita_export "$$stage/landscape.psd" "$$stage/psd-landscape.png"; \
	"$$stage/check" compare "$$original" "$$stage/psd-landscape.png"; \
	krita_export "$$stage/landscape.psd" "$$stage/psd-landscape.kra"; \
	"$$stage/check" read "$$original" "$$stage/psd-landscape.kra"; \
	krita_export "$$original" "$$stage/native-landscape.psd"; \
	"$$stage/check" read-psd "$$original" "$$stage/native-landscape.psd"; \
	"$$stage/check" write-psd blend "$$stage/blend.psd"; \
	krita_export "$$stage/blend.psd" "$$stage/psd-blend.png"; \
	"$$stage/check" compare blend "$$stage/psd-blend.png"; \
	for fixture in "$$original" blend masks; do \
	    if test "$$fixture" = "$$original"; then name=landscape; else name="$$fixture"; fi; \
	    "$$stage/check" write "$$fixture" "$$stage/$$name.kra"; \
	    krita_export "$$stage/$$name.kra" "$$stage/$$name.png"; \
	    "$$stage/check" compare "$$fixture" "$$stage/$$name.png"; \
	    krita_export "$$stage/$$name.kra" "$$stage/$$name-native.kra"; \
	    "$$stage/check" read "$$fixture" "$$stage/$$name-native.kra"; \
	done; \
	"$$stage/check" save-masks "$$stage/masks.kra" "$$stage/masks-direct.kra"; \
	"$$stage/check" copy-masks "$$stage/masks-native.kra" "$$stage/masks-copy.kra"; \
	for mode in direct copy; do \
	    krita_export "$$stage/masks-$$mode.kra" "$$stage/masks-$$mode-final.kra"; \
	    "$$stage/check" read edited-masks "$$stage/masks-$$mode-final.kra"; \
	done
