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
# With 128 members the largest source position is 128 * 2000000 + 1048577.
# Its token header (position * 8 + 4) still fits i32. The packed token
# (header * 65536 + 65535) stays i64. Only the files and tails tables grow.
CL_UPSTREAM_CONTRACTS_SHA := 5b56cfd46fc440e7b45308a104927d0d5c0f72011d46c3e2a319fa2561ecca4b
CL_CONTRACTS_SHA := 74c8b92a2c5d09b573c24ef17b16de67dd4ac7d0a31089c73b3b7aa95ed3643c
CL_EFFECTS_SHA := 2f8a3c7102ab2ff916ed59f8d9e6ade90b4eb56684f04968bf2dc9b90a446a95
CL_LIMITS_SHA := 585b3f4bb071e1515165ef1fb22bc0cdf78ce029ff80f2251d9b47f82036bfd9

build/clself: toolchain/Makefile toolchain/desktop.patch toolchain/abi.cl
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
	mv rebuilt "$$root/$@"
