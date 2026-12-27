# Run from the KritaCL root with make -f toolchain/Makefile.
# Offline: make -f toolchain/Makefile CL_ROOT=../cl
# CL_ROOT must contain the pinned Git commit and its verified build/clself.
# Export the commit without touching the working tree, including local edits.
CL_VERSION := 1.387
CL_REV := 4d83712acfd23244d9fcd08a665ed6069121eae9
CL_SOURCE_SHA := f0854ed4a8108e6a4a4a86650caa47e9cc54db584863ec8f008fe72bb862a0b5
CL_STOCK_SHA := b2d0f20dec7ae3fe923c8f10d6d959805fb90d67d83a628fcf646da90ad354cd
# Stock still emits a two-bank publisher. The first pass builds the
# compiler that can emit a four-bank publisher for the next two passes.
CL_DESKTOP_SEED_SHA := 2360099d2c28e5bd0978d1d2f8d2803b288614f981db868ef17f8c4d1a1de527
CL_DESKTOP_SHA := 3cb774c124c338387dbe853d12d115ee1e8ebdec7fd0d7bdef941c52fa53c413

# The published Apple Silicon seed exhausts its expression table while
# compiling the current compiler. The first bridge lacks the proof budget
# for 1.387. Verified 1.381 compiles the first pass. The new Mac runtime
# requires a second pass to match the upstream bootstrap digest.
CL_STOCK_SEED_SHA := a0f363b451df97768b3bfc190faf1e64477428b643f0f4edffde7a18680d9d4a
CL_BRIDGE_REV := 6478cca3404a642930e7876abbbb7800cb53cd34
CL_BRIDGE_SHA := cf86bf9c46b57030c6760ec3f89d69477f817c3f10e812b8b2a17982b804faec
CL_PROOF_REV := e315dbe2826cfef0845c69e1eef3ca21fc108263
CL_PROOF_SHA := 42e115d400bc5cf93a31af0f2c8e1ee161dee4dc5d41a9c884f2bbd62ab3c24d
CL_PROOF_STOCK_SHA := e1434af5516ab815e464618040c0f92e2b0ea869c789dff80433002a084dcd3b
CL_RELEASE := codelang-1.245.1-macos-arm64
CL_RELEASE_SHA := 9bfeddaf55ab45ab8675ca725311280ffda12b6d4fd66c47490e9820093ac237
CL_SEED_SHA := 1352149f4503f3dc38b1bb20d9273d1f94b2808dcaa0a15a7a262cd7e411a208
CL_BRIDGE_STOCK_SHA := b42e9a552055438753ec43420d72ae286b2a8a3d8bae55ddebcab81f83c72501

# Check the upstream baseline before regenerating the reviewed desktop manifests.
# At most 240 members, 1 MiB each, 4 MiB aggregate. Even the last EOF
# (240 * 1100000 + 1048577) has an i32 token header (position * 8 + 4).
# The 4096 definition rows include a checked prefix of at most 1024.
# Raw statements extend the table to 65535 entries. Checked statements
# keep their 16383-row limit so array descriptors never alias parameters.
# Dependency lists, including their terminators, share 131071 slots.
# The checked prefix still fits in 65535 slots and 131071 expressions.
# Raw procedures may extend the expression graph to 262143 nodes.
# Native images, including signatures, have four 1 MiB banks.
# The token and literal data limits stay fixed.
CL_UPSTREAM_CONTRACTS_SHA := bab8f0d2eea46fad6c7af9bfb4500f207f5bc238c04753430bf613321f3c2862
CL_CONTRACTS_SHA := 6771c6d3c54957f1e14568908446ee23a55e4a36f38359d8cdb2b289df1d3194
CL_EFFECTS_SHA := b3fe2f5fe826d059cb65764a803d2889c113ce3b1de4f3d630a86a3da875a39f
CL_LIMITS_SHA := 7eef3d1642eb3ec4edc22fc83766022fcb0dec1838c812fc86665b826b0efb91

# Upstream has filled all 64 members accepted by its stock compiler.
# Append the Darwin procedures to the final lowering unit in staging.
build/clself: toolchain/Makefile toolchain/desktop.patch toolchain/statements.patch toolchain/dependencies.patch toolchain/expressions.patch toolchain/native.patch toolchain/definitions.patch toolchain/abi.cl toolchain/capacity.cl toolchain/lanes.cl toolchain/heap.cl
	@set -eu; \
	test "$$(uname -sm)" = 'Darwin arm64' || { echo 'Apple Silicon macOS required' >&2; exit 1; }; \
	mkdir -p build; \
	root=$$PWD; \
	stage=$$(mktemp -d "$$root/build/bootstrap.XXXXXXXX"); \
	trap 'rm -rf "$$stage"' EXIT; \
	trap 'exit 1' HUP INT TERM; \
	check_sha() { printf '%s  %s\n' "$$1" "$$2" | shasum -a 256 -c -; }; \
	if test -n "$${CL_ROOT:-}"; then \
	    git -C "$$CL_ROOT" archive --format=tar $(CL_REV) compiler bootstrap/macos-arm64.sha256 > "$$stage/source.tar"; \
	    cp "$$CL_ROOT/build/clself" "$$stage/stock"; \
	    cd "$$stage"; \
	    tar -xf source.tar; \
	else \
	    cd "$$stage"; \
	    curl -fsSL --retry 2 -o source.tgz https://codeload.github.com/jason920612/codelang/tar.gz/$(CL_REV); \
	    check_sha $(CL_SOURCE_SHA) source.tgz; \
	    tar -xf source.tgz --strip-components 1 codelang-$(CL_REV)/compiler codelang-$(CL_REV)/bootstrap/macos-arm64.sha256; \
	    mkdir bridge; \
	    cd bridge; \
	    curl -fsSL --retry 2 -o bridge.tgz https://codeload.github.com/jason920612/codelang/tar.gz/$(CL_BRIDGE_REV); \
	    check_sha $(CL_BRIDGE_SHA) bridge.tgz; \
	    tar -xf bridge.tgz --strip-components 1 codelang-$(CL_BRIDGE_REV)/compiler; \
	    curl -fsSL --retry 2 -o release.tgz https://github.com/jason920612/codelang/releases/download/v1.245.1/$(CL_RELEASE).tar.gz; \
	    check_sha $(CL_RELEASE_SHA) release.tgz; \
	    tar -xf release.tgz --strip-components 1 $(CL_RELEASE)/clself; \
	    check_sha $(CL_SEED_SHA) clself; \
	    ./clself build compiler/macos.clproj machine --allow-procedures --self -o next; \
	    ./next build compiler/macos.clproj machine --allow-procedures --self -o stock; \
	    check_sha $(CL_BRIDGE_STOCK_SHA) stock; \
	    cd ..; \
	    mkdir proof; \
	    cd proof; \
	    curl -fsSL --retry 2 -o proof.tgz https://codeload.github.com/jason920612/codelang/tar.gz/$(CL_PROOF_REV); \
	    check_sha $(CL_PROOF_SHA) proof.tgz; \
	    tar -xf proof.tgz --strip-components 1 codelang-$(CL_PROOF_REV)/compiler; \
	    ../bridge/stock build compiler/macos.clproj machine --allow-procedures --self -o stock; \
	    check_sha $(CL_PROOF_STOCK_SHA) stock; \
	    cd ..; \
	    ./proof/stock build compiler/macos.clproj machine --allow-procedures --self -o stock-seed; \
	    check_sha $(CL_STOCK_SEED_SHA) stock-seed; \
	    codesign --verify --strict stock-seed; \
	    ./stock-seed build compiler/macos.clproj machine --allow-procedures --self -o stock; \
	fi; \
	check_sha $(CL_STOCK_SHA) stock; \
	./stock build compiler/macos.clproj machine --allow-procedures --self -o clself-macos-arm64; \
	shasum -a 256 -c bootstrap/macos-arm64.sha256; \
	cmp stock clself-macos-arm64; \
	codesign --verify --strict stock; \
	patch -s -F0 -p1 < "$$root/toolchain/desktop.patch"; \
	patch -s -F0 -p1 < "$$root/toolchain/statements.patch"; \
	patch -s -F0 -p1 < "$$root/toolchain/dependencies.patch"; \
	patch -s -F0 -p1 < "$$root/toolchain/expressions.patch"; \
	patch -s -F0 -p1 < "$$root/toolchain/native.patch"; \
	patch -s -F0 -p1 < "$$root/toolchain/definitions.patch"; \
	cat "$$root/toolchain/abi.cl" >> compiler/macos/lowering.cl; \
	check_sha $(CL_UPSTREAM_CONTRACTS_SHA) compiler/macos_contracts.json; \
	./stock preview-contracts compiler/macos.clproj > compiler/macos_contracts.json; \
	check_sha $(CL_CONTRACTS_SHA) compiler/macos_contracts.json; \
	./stock preview-effects compiler/macos.clproj > compiler/macos_effects.json; \
	check_sha $(CL_EFFECTS_SHA) compiler/macos_effects.json; \
	./stock exemptions compiler/macos.clproj > compiler/macos.clproj.limits.json; \
	check_sha $(CL_LIMITS_SHA) compiler/macos.clproj.limits.json; \
	./stock build compiler/macos.clproj machine --allow-procedures --self -o desktop-seed; \
	check_sha $(CL_DESKTOP_SEED_SHA) desktop-seed; \
	codesign --verify --strict desktop-seed; \
	./desktop-seed build compiler/macos.clproj machine --allow-procedures --self -o desktop; \
	./desktop build compiler/macos.clproj machine --allow-procedures --self -o rebuilt; \
	cmp desktop rebuilt; \
	check_sha $(CL_DESKTOP_SHA) rebuilt; \
	codesign --verify --strict rebuilt; \
	$(call verify_capacity,$$PWD/rebuilt); \
	mv rebuilt "$$root/$@"

.PHONY: check-toolchain toolchain-version
toolchain-version: build/clself
	@printf '%s  %s\n' "$(CL_DESKTOP_SHA)" "$<" | shasum -a 256 -c -
	@echo "Codelang $(CL_VERSION) + KritaCL Darwin arm64 ($(CL_REV))"

check-toolchain: toolchain-version
	@$(call verify_capacity,$$PWD/build/clself)

# Run the same Codelang fixtures before installing a candidate and on
# demand. A subshell keeps the bootstrap directory and cleanup trap intact.
define verify_capacity
(set -eu; \
	compiler="$(1)"; \
	work=$$(mktemp -d "$${TMPDIR:-/tmp}/KritaCL.capacity.XXXXXXXX"); \
	trap 'rm -rf "$$work"' EXIT; \
	trap 'exit 1' HUP INT TERM; \
	cd "$$work"; \
	reject() { \
	    input=$$1; expected=$$2; shift 2; \
	    if "$$compiler" check "$$input" "$$@" >out 2>err; then \
	        echo "Expected compiler to reject $$input" >&2; exit 1; \
	    else status=$$?; fi; \
	    if test "$$status" -ne 1 || ! grep -Fq "$$expected" err; then \
	        cat err >&2; exit 1; \
	    fi; \
	}; \
	"$$compiler" build "$(CURDIR)/toolchain/capacity.cl" capacity --allow-procedures -o capacity; \
	for file in first.cl member2.cl last.cl limit.clproj extra.clproj raw.cl checked.cl members diagnostic; do \
	    ./capacity "$$file" > "$$file"; \
	done; \
	while IFS= read -r name; do : > "$$name"; done < members; \
	./capacity page > member3.cl; \
	cp member3.cl member4.cl; \
	test "$$(wc -c < member3.cl)" -eq 1048576; \
	test "$$(cat first.cl member2.cl member3.cl member4.cl last.cl | wc -c)" -eq 4194304; \
	"$$compiler" check limit.clproj > out; \
	grep -Fqx 'EXEMPT 4095 procedures, 0 buffers; dependencies checked' out; \
	"$$compiler" graph limit.clproj > graph.json; \
	"$$compiler" check graph.json > again; \
	cmp out again; \
	reject limit.clproj unverified-forbidden --strict; \
	"$$compiler" build limit.clproj runProbe --allow-procedures -o probe; \
	codesign --verify --strict probe; \
	"$$compiler" build graph.json runProbe --allow-procedures -o graphProbe; \
	cmp probe graphProbe; \
	./probe; \
	./capacity text.cl > text.cl; \
	"$$compiler" build text.cl textProbe --allow-procedures -o textProbe; \
	./textProbe > emitted; \
	printf ok > expected; \
	cmp emitted expected; \
	./capacity byte > member5.cl; \
	reject limit.clproj 'last.cl:1: limit project bytes'; \
	: > member5.cl; \
	./capacity byte >> member4.cl; \
	reject limit.clproj 'runtime: expected text up to 1 MiB without NUL'; \
	cp member3.cl member4.cl; \
	reject extra.clproj ': limit'; \
	./capacity procedure >> first.cl; \
	: > member2.cl; \
	reject limit.clproj "$$(cat diagnostic)"; \
	: > first.cl; \
	cp "$(CURDIR)/toolchain/heap.cl" last.cl; \
	"$$compiler" check limit.clproj --strict > out; \
	"$$compiler" build limit.clproj farHeap --strict -o heapProbe; \
	test "$$(./heapProbe 0)" = 0; \
	test "$$(./heapProbe 1)" = 7; \
	test "$$(./heapProbe 1048576)" = 7; \
	"$$compiler" graph limit.clproj --strict > heap.json; \
	grep -Fq '["move","n"]' heap.json; \
	"$$compiler" build heap.json farHeap --strict -o heapGraph; \
	cmp heapProbe heapGraph; \
	sed '/var tail/s/owned/samples/g' "$(CURDIR)/toolchain/heap.cl" > last.cl; \
	reject limit.clproj 'last.cl:12: released samples' --strict; \
	"$$compiler" check raw.cl > out; \
	grep -Fqx 'EXEMPT 4096 procedures, 0 buffers; dependencies checked' out; \
	head -n 2048 raw.cl > half.cl; \
	"$$compiler" check half.cl > out; \
	grep -Fqx 'EXEMPT 2048 procedures, 0 buffers; dependencies checked' out; \
	cat checked.cl > prefix.cl; \
	head -n 3072 raw.cl >> prefix.cl; \
	"$$compiler" graph prefix.cl > prefix.json; \
	"$$compiler" check prefix.json > out; \
	grep -Fqx 'VERIFIED checked1024 implements Check1024 (1 symbolic path)' out; \
	grep -Fqx 'EXEMPT 3072 procedures, 0 buffers; dependencies checked' out; \
	"$$compiler" build prefix.json raw3072 --allow-procedures -o fromLast; \
	./fromLast; \
	./capacity procedure >> prefix.cl; \
	reject prefix.cl 'prefix.cl:5121: limit oneMore'; \
	./capacity procedure >> raw.cl; \
	reject raw.cl 'raw.cl:4097: limit oneMore'; \
	"$$compiler" check checked.cl --strict > out; \
	./capacity function >> checked.cl; \
	reject checked.cl ': limit' --strict; \
	./capacity rows > rows.cl; \
	"$$compiler" graph rows.cl > rows.json; \
	"$$compiler" build rows.cl rowProbe --allow-procedures -o rowSource; \
	"$$compiler" build rows.json rowProbe --allow-procedures -o rowGraph; \
	cmp rowSource rowGraph; \
	./rowSource; \
	./capacity high-rows > high-rows.cl; \
	"$$compiler" exemptions high-rows.cl > counts; \
	grep -Fq '"lastRow":{"statements":65533,"expressions":131074,"dependencySlots":65545}' counts; \
	"$$compiler" source high-rows.cl > normalized.cl; \
	"$$compiler" build high-rows.cl lastRow --allow-procedures -o highRows; \
	"$$compiler" build normalized.cl lastRow --allow-procedures -o highAfterPrint; \
	cmp highRows highAfterPrint; \
	./highRows; \
	if ./highRows overlap >out 2>err; then \
	    echo 'Expected runtime to reject overlapping updates' >&2; exit 1; \
	else status=$$?; fi; \
	test "$$status" -eq 1 && grep -Fqx 'runtime: update-alias' err || { cat err >&2; exit 1; }; \
	./capacity row-alias > rows.cl; \
	reject rows.cl 'rows.cl:65536: update-alias send'; \
	./capacity row-context > rows.cl; \
	reject rows.cl 'rows.cl:65536: update-context send'; \
	./capacity overflow > rows.cl; \
	reject rows.cl 'rows.cl:65537: limit ['; \
	./capacity checked-rows > checked-rows.cl; \
	reject checked-rows.cl 'checked-rows.cl:16386: limit' --strict; \
	./capacity edges > edges.cl; \
	"$$compiler" effects edges.cl > effects; \
	grep -Fq '"reads":["q0","q1","q2","q3","q4","q5","q6","q7"],"writes":["q7"],"calls":["sink","dense"]' effects; \
	"$$compiler" source edges.cl > expanded.cl; \
	"$$compiler" build edges.cl edgeProbe --allow-procedures -o edgeProbe; \
	"$$compiler" build expanded.cl edgeProbe --allow-procedures -o expanded; \
	cmp edgeProbe expanded; \
	./edgeProbe; \
	./capacity next-edge >> edges.cl; \
	reject edges.cl 'edges.cl:13112: limit'; \
	./capacity overflow-edges > edges.cl; \
	reject edges.cl 'edges.cl:13112: limit'; \
	./capacity missing-edge > edges.cl; \
	reject edges.cl 'edges.cl:13111: missing-dependency q7'; \
	./capacity duplicate-edge > edges.cl; \
	reject edges.cl 'edges.cl:13111: duplicate q0'; \
	./capacity checked-edges > checked-edges.cl; \
	"$$compiler" check checked-edges.cl --strict > out; \
	grep -Fqx 'VERIFIED testChecked127 implements Checked127 (1 symbolic path)' out; \
	./capacity checked-edge-overflow > checked-edges.cl; \
	reject checked-edges.cl 'checked-edges.cl:13364: limit' --strict; \
	cp "$(CURDIR)/toolchain/lanes.cl" lanes.cl; \
	"$$compiler" build lanes.cl maskRamp --strict -o ramp; \
	for step in 0 1 17 63; do test "$$(./ramp $$step)" -eq $$((10 * step)); done; \
	"$$compiler" graph lanes.cl --strict > lanes.json; \
	"$$compiler" build lanes.json maskRamp --strict -o replay; \
	cmp ramp replay; \
	sed 's/coverage\[0,4\]/coverage[0,3]/' lanes.cl > bad-width.cl; \
	reject bad-width.cl 'lane-width' --strict; \
	./capacity expressions > expressions.cl; \
	"$$compiler" exemptions expressions.cl > counts; \
	grep -Fq '"lowerBank":{"statements":5244,"expressions":131070,"dependencySlots":10489}' counts; \
	grep -Fq '"upperBank":{"statements":5243,"expressions":131051,"dependencySlots":10487}' counts; \
	"$$compiler" graph expressions.cl > expressions.json; \
	"$$compiler" source expressions.cl > roundtrip.cl; \
	"$$compiler" build expressions.cl expressionProbe --allow-procedures -o fromSource; \
	"$$compiler" build expressions.json expressionProbe --allow-procedures -o fromGraph; \
	"$$compiler" build roundtrip.cl expressionProbe --allow-procedures -o afterPrint; \
	cmp fromSource fromGraph; \
	cmp fromSource afterPrint; \
	./fromSource; \
	./capacity expression-overflow > expressions.cl; \
	reject expressions.cl 'expressions.cl:10494: limit expressions'; \
	./capacity checked-expressions > checked-expressions.cl; \
	"$$compiler" check checked-expressions.cl --strict > out; \
	grep -Fqx 'VERIFIED test90 implements Check90 (1 symbolic path)' out; \
	./capacity checked-expression-overflow > checked-expressions.cl; \
	reject checked-expressions.cl 'checked-expressions.cl:14796: limit expressions' --strict; \
	./capacity high-views > high.cl; \
	"$$compiler" build high.cl transferProbe --allow-procedures -o highViews; \
	./highViews; \
	./capacity high-alias > high.cl; \
	reject high.cl 'high.cl:5255: update-alias send'; \
	./capacity image > image.cl; \
	"$$compiler" build image.cl imageProbe --allow-procedures -o image; \
	test "$$(wc -c < image)" -eq 4194176; \
	codesign --verify --strict image; \
	./image; \
	./capacity image-overflow > image.cl; \
	if "$$compiler" build image.cl imageProbe --allow-procedures -o oversized >out 2>err; then \
	    echo 'Expected compiler to reject an oversized image' >&2; exit 1; \
	else status=$$?; fi; \
	test "$$status" -eq 1 && test ! -e oversized && grep -Fqx 'macos-arm64 image too large' err || { cat err >&2; exit 1; }; \
	echo 'Desktop capacity checks passed')
endef
