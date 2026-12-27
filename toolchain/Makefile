# Run from the KritaCL root with make -f toolchain/Makefile.
# Offline: make -f toolchain/Makefile CL_ROOT=../cl
# CL_ROOT must contain the pinned Git commit and its verified build/clself.
# Export the commit without touching the working tree, including local edits.
CL_VERSION := 1.369
CL_REV := 6bdb153a52c4667d52d568bd64bf91ccb897a8de
CL_SOURCE_SHA := cb4a82626c3bb26748de226e535e3a885cd1fd0631cca0e9daa1f18524a7aa54
CL_STOCK_SHA := 95a1d4ce96fbadfd937a94e4909924f5b80cb8f72f0faab8de1372dc65454c0d
CL_DESKTOP_SHA := b45caa01608ea65cbb1135f31c090ea6e778bc33d46822c3ac16337a6b80ad61

# The published Apple Silicon seed exhausts its expression table while
# compiling v1.369 directly. Bootstrap the last pinned Mac compiler first.
CL_BRIDGE_REV := 6478cca3404a642930e7876abbbb7800cb53cd34
CL_BRIDGE_SHA := cf86bf9c46b57030c6760ec3f89d69477f817c3f10e812b8b2a17982b804faec
CL_RELEASE := codelang-1.245.1-macos-arm64
CL_RELEASE_SHA := 9bfeddaf55ab45ab8675ca725311280ffda12b6d4fd66c47490e9820093ac237
CL_SEED_SHA := 1352149f4503f3dc38b1bb20d9273d1f94b2808dcaa0a15a7a262cd7e411a208
CL_BRIDGE_STOCK_SHA := b42e9a552055438753ec43420d72ae286b2a8a3d8bae55ddebcab81f83c72501

# Check the upstream baseline before regenerating the reviewed desktop manifests.
# At most 240 members, 1 MiB each, 2 MiB aggregate. Even the last EOF
# (240 * 1100000 + 1048577) has an i32 token header (position * 8 + 4).
# The 2048 definition rows include a checked prefix of at most 1024.
# Raw statements extend the table to 32767 entries. Checked statements
# keep their 16383-row limit so array descriptors never alias parameters.
# Dependency lists, including their terminators, share 131071 slots.
# The checked prefix still fits in 65535 slots. Expression, token and
# native image limits stay fixed.
CL_UPSTREAM_CONTRACTS_SHA := 031c5199590887b05266738afcd282872beba04e23c77e13b4e39a267d3780ba
CL_CONTRACTS_SHA := dd8b85b7cbfcd0d7b6179f269ef4e8b17fe3e3c742b29abee97368c84f8902de
CL_EFFECTS_SHA := 0075517d062d36b8feb3d1b80bb4d5383b1d4b47f82afefe40e6b9a0a3fb02fe
CL_LIMITS_SHA := 144261be04b444bf81c7bb12d3ae33925d7dc781fcafad78947df12300a23c35

build/clself: toolchain/Makefile toolchain/desktop.patch toolchain/statements.patch toolchain/dependencies.patch toolchain/abi.cl toolchain/capacity.cl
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
	    ./bridge/stock build compiler/macos.clproj machine --allow-procedures --self -o stock; \
	fi; \
	check_sha $(CL_STOCK_SHA) stock; \
	./stock build compiler/macos.clproj machine --allow-procedures --self -o clself-macos-arm64; \
	shasum -a 256 -c bootstrap/macos-arm64.sha256; \
	cmp stock clself-macos-arm64; \
	codesign --verify --strict stock; \
	patch -s -F0 -p1 < "$$root/toolchain/desktop.patch"; \
	patch -s -F0 -p1 < "$$root/toolchain/statements.patch"; \
	patch -s -F0 -p1 < "$$root/toolchain/dependencies.patch"; \
	cp "$$root/toolchain/abi.cl" compiler/macos/desktop.cl; \
	check_sha $(CL_UPSTREAM_CONTRACTS_SHA) compiler/macos_contracts.json; \
	./stock preview-contracts compiler/macos.clproj > compiler/macos_contracts.json; \
	check_sha $(CL_CONTRACTS_SHA) compiler/macos_contracts.json; \
	./stock preview-effects compiler/macos.clproj > compiler/macos_effects.json; \
	check_sha $(CL_EFFECTS_SHA) compiler/macos_effects.json; \
	./stock exemptions compiler/macos.clproj > compiler/macos.clproj.limits.json; \
	check_sha $(CL_LIMITS_SHA) compiler/macos.clproj.limits.json; \
	./stock build compiler/macos.clproj machine --allow-procedures --self -o desktop; \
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
	"$$compiler" check limit.clproj > out; \
	grep -Fqx 'EXEMPT 2047 procedures, 0 buffers; dependencies checked' out; \
	"$$compiler" graph limit.clproj > graph.json; \
	"$$compiler" check graph.json > again; \
	cmp out again; \
	reject limit.clproj unverified-forbidden --strict; \
	"$$compiler" build limit.clproj runProbe --allow-procedures -o probe; \
	codesign --verify --strict probe; \
	./probe; \
	./capacity byte > member3.cl; \
	reject limit.clproj 'limit project bytes'; \
	: > member3.cl; \
	reject extra.clproj ': limit'; \
	./capacity procedure >> first.cl; \
	: > member2.cl; \
	reject limit.clproj "$$(cat diagnostic)"; \
	"$$compiler" check raw.cl > out; \
	grep -Fqx 'EXEMPT 2048 procedures, 0 buffers; dependencies checked' out; \
	"$$compiler" check checked.cl --strict > out; \
	./capacity function >> checked.cl; \
	reject checked.cl ': limit' --strict; \
	./capacity rows > rows.cl; \
	"$$compiler" graph rows.cl > rows.json; \
	"$$compiler" build rows.cl rowProbe --allow-procedures -o rowSource; \
	"$$compiler" build rows.json rowProbe --allow-procedures -o rowGraph; \
	cmp rowSource rowGraph; \
	./rowSource; \
	./capacity overflow > rows.cl; \
	reject rows.cl ': limit'; \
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
	echo 'Desktop capacity checks passed')
endef
