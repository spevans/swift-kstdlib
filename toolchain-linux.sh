#!/bin/sh


# cd ~/src/swift-project && docker run --rm -v `pwd`:/swift-project -w /swift-project/build -it kstdlib-builder

ARCH=$(arch)
NOW=$(date +%Y-%m-%d)
TOOLCHAIN_DATE=${TOOLCHAIN_DATE:-$NOW}
echo Toolchain date: $TOOLCHAIN_DATE
TOOLCHAIN_NAME=swift-${ARCH}-${TOOLCHAIN_DATE}-a

cd /swift-project/build
rm -rf swift-nightly-install-linux

../swift/utils/build-script -j2 '--swift-install-components=autolink-driver;compiler;clang-resource-dir-symlink;libexec;stdlib;swift-remote-mirror;sdk-overlay;static-mirror-lib;toolchain-tools;license;sourcekit-inproc' '--llvm-install-components=llvm-ar;llvm-ranlib;llvm-cov;llvm-profdata;llvm-objdump;llvm-objcopy;llvm-symbolizer;IndexStore;clang;clang-resource-headers;builtins;runtimes;clangd;libclang;lld;LTO;clang-features-file' --llbuild --swiftpm --swift-driver --swift-testing --swift-testing-macros --xctest --swiftdocc --swiftformat --build-ninja --install-llvm --install-static-linux-config --install-swift --install-lldb --install-llbuild --install-swiftpm --install-swift-driver --install-swiftsyntax --install-swift-testing --install-swift-testing-macros --install-xctest --install-prefix=/usr --install-sourcekit-lsp --install-swiftformat --install-swiftdocc --build-swift-static-stdlib --build-swift-static-sdk-overlay --build-swift-stdlib-unittest-extra --build-embedded-stdlib-cross-compiling --skip-build-benchmarks  --install-destdir=/swift-project/build/swift-nightly-install-linux --installable-package=/swift-project/build/${TOOLCHAIN_NAME}-linux.tar.gz --relocate-xdg-cache-home-under-build-subdir --build-subdir=buildbot_linux --lldb --release --test --validation-test --test-optimized --foundation --libdispatch --indexstore-db --sourcekit-lsp --swiftdocc '--lit-args=-v --time-tests' --foundation-tests-build-type=Debug --lldb-test-swift-only --install-foundation --install-libdispatch --install-swiftformat --reconfigure '--llvm-cmake-options=-DCROSS_TOOLCHAIN_FLAGS_LLVM_NATIVE= -DCMAKE_C_COMPILER=clang;-DCMAKE_CXX_COMPILER=clang++ -DCLANG_DEFAULT_LINKER=gold' --no-assertions --skip-test-cmark --skip-test-lldb --skip-test-swift --skip-test-llbuild --skip-test-swiftpm --skip-test-swift-driver --skip-test-xctest --skip-test-foundation --skip-test-libdispatch --skip-test-playgroundsupport --skip-test-indexstore-db --skip-test-sourcekit-lsp --skip-test-swiftdocc --skip-test-wasm-stdlib --skip-test-swiftformat 2>&1|tee toolchain-linux.log
