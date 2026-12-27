# Run from the KritaCL root with make -f toolchain/Makefile.
# Offline: make -f toolchain/Makefile CL_ROOT=../cl
# CL_ROOT must contain the pinned Git commit and its verified build/clself.
# Export the commit without touching the working tree, including local edits.
CL_REV := 6478cca3404a642930e7876abbbb7800cb53cd34
CL_SOURCE_SHA := cf86bf9c46b57030c6760ec3f89d69477f817c3f10e812b8b2a17982b804faec
CL_RELEASE := codelang-1.245.1-macos-arm64
CL_RELEASE_SHA := 9bfeddaf55ab45ab8675ca725311280ffda12b6d4fd66c47490e9820093ac237
CL_SEED_SHA := 1352149f4503f3dc38b1bb20d9273d1f94b2808dcaa0a15a7a262cd7e411a208
CL_STOCK_SHA := b42e9a552055438753ec43420d72ae286b2a8a3d8bae55ddebcab81f83c72501

# Check the upstream baseline before regenerating the reviewed desktop manifests.
# At most 240 members, 1 MiB each, 2 MiB aggregate. Even the last EOF
# (240 * 1100000 + 1048577) has an i32 token header (position * 8 + 4).
# The 2048 definition rows include a checked prefix of at most 1024.
# Statement, dependency, expression, token and native image limits stay fixed.
CL_UPSTREAM_CONTRACTS_SHA := 5b56cfd46fc440e7b45308a104927d0d5c0f72011d46c3e2a319fa2561ecca4b
CL_CONTRACTS_SHA := 1c7eb3a716d9e822731f5130b4e35adcec39f60810a3871ea4304e3029577c7d
CL_EFFECTS_SHA := 335dbcd2154f6c99b7ce75ecd0114486a01321aa9fb7fd1eddd530a54bf924c0
CL_LIMITS_SHA := 10d0770a2fd49ba956d4936d406ff43bf69edbe05f60b2688a760021eef9db83

build/clself: toolchain/Makefile toolchain/desktop.patch toolchain/abi.cl toolchain/capacity.cl
	@set -eu; \
	test "$$(uname -sm)" = 'Darwin arm64' || { echo 'Apple Silicon macOS required' >&2; exit 1; }; \
	mkdir -p build; \
	root=$$PWD; \
	stage=$$(mktemp -d "$$root/build/bootstrap.XXXXXXXX"); \
	trap 'rm -rf "$$stage"' EXIT; \
	trap 'exit 1' HUP INT TERM; \
	check_sha() { printf '%s  %s\n' "$$1" "$$2" | shasum -a 256 -c -; }; \
	if test -n "$${CL_ROOT:-}"; then \
	    git -C "$$CL_ROOT" archive --format=tar $(CL_REV) compiler > "$$stage/source.tar"; \
	    cp "$$CL_ROOT/build/clself" "$$stage/stock"; \
	    cd "$$stage"; \
	    tar -xf source.tar; \
	else \
	    cd "$$stage"; \
	    curl -fsSL --retry 2 -o source.tgz https://codeload.github.com/jason920612/codelang/tar.gz/$(CL_REV); \
	    check_sha $(CL_SOURCE_SHA) source.tgz; \
	    tar -xf source.tgz --strip-components 1 codelang-$(CL_REV)/compiler; \
	    curl -fsSL --retry 2 -o release.tgz https://github.com/jason920612/codelang/releases/download/v1.245.1/$(CL_RELEASE).tar.gz; \
	    check_sha $(CL_RELEASE_SHA) release.tgz; \
	    tar -xf release.tgz --strip-components 1 $(CL_RELEASE)/clself; \
	    check_sha $(CL_SEED_SHA) clself; \
	    ./clself build compiler/macos.clproj machine --allow-procedures --self -o next; \
	    ./next build compiler/macos.clproj machine --allow-procedures --self -o stock; \
	fi; \
	check_sha $(CL_STOCK_SHA) stock; \
	patch -s -F0 -p1 < "$$root/toolchain/desktop.patch"; \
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
	codesign --verify --strict rebuilt; \
	$(call verify_capacity,$$PWD/rebuilt); \
	mv rebuilt "$$root/$@"

.PHONY: check-toolchain
check-toolchain: build/clself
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
	echo 'Desktop capacity checks passed')
endef
