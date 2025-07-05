#!/bin/sh

TOOLCHAIN_DATE=$(date +%Y-%m-%d)
TOOLCHAIN_NAME=swift-LOCAL-${TOOLCHAIN_DATE}-a
SHORT_DATE=$(date +%Y%m%d)

cd ../build
rm -fr swift-nightly-install-osx

(../swift//utils/build-script --sccache '--swift-install-components=autolink-driver;back-deployment;compiler;clang-resource-dir-symlink;libexec;stdlib;sdk-overlay;static-mirror-lib;toolchain-tools;license;sourcekit-xpc-service;sourcekit-inproc;swift-remote-mirror;swift-remote-mirror-headers' '--llvm-install-components=llvm-ar;llvm-ranlib;llvm-cov;llvm-profdata;llvm-objdump;llvm-objcopy;llvm-symbolizer;IndexStore;clang;clang-resource-headers;builtins;runtimes;clangd;libclang;dsymutil;LTO;clang-features-file;lld' --ios --tvos --watchos --xros --lldb --llbuild --swiftpm --swift-driver --swiftsyntax --swift-testing --swift-testing-macros --swiftformat --playgroundsupport --indexstore-db --sourcekit-lsp --swiftdocc --wasmkit --release-debuginfo --compiler-vendor=apple --infer-cross-compile-hosts-on-darwin --lldb-use-system-debugserver --lldb-build-type=Release --build-ninja --build-swift-stdlib-unittest-extra --build-embedded-stdlib-cross-compiling --skip-build-benchmarks '--extra-cmake-options=-DLLDB_FRAMEWORK_COPY_SWIFT_RESOURCES=0 -DCMAKE_C_FLAGS="-gline-tables-only" -DCMAKE_CXX_FLAGS="-gline-tables-only"' '--extra-dsymutil-args="--verify-dwarf=none"' --install-llvm --install-static-linux-config --install-swift --install-lldb --install-llbuild --install-swiftpm --install-swift-driver --install-swiftsyntax --install-swift-testing --install-swift-testing-macros --install-playgroundsupport --install-sourcekit-lsp --install-swiftformat --install-swiftdocc --install-destdir=/Users/spse/src/swift-project/build/swift-nightly-install-osx --install-prefix=/Library/Developer/Toolchains/${TOOLCHAIN_NAME}.xctoolchain/usr --toolchain-benchmarks --reconfigure --installable-package=/Users/spse/src/swift-project/build/${TOOLCHAIN_NAME}-osx.tar.gz  --darwin-toolchain-bundle-identifier=buildbot_osx_package.${SHORT_DATE} "--darwin-toolchain-display-name=Local Swift Development Snapshot ${TOOLCHAIN_DATE}" '--darwin-toolchain-display-name-short=Local Swift Development Snapshot' --darwin-toolchain-name=${TOOLCHAIN_NAME} --darwin-toolchain-version=5.8.${SHORT_DATE} --darwin-toolchain-alias=Local --darwin-toolchain-require-use-os-runtime=0 --build-subdir=buildbot_osx --ios --tvos --watchos  --lldb-test-swift-only '--lit-args=-v --time-tests' --installable-package=/Users/spse/src/swift-project/build/${TOOLCHAIN_NAME}-osx.tar.gz --no-assertions --skip-test-swift --skip-test-swiftpm --skip-test-swift-driver --skip-test-llbuild --skip-test-lldb --skip-test-cmark --skip-test-playgroundsupport --skip-test-swiftsyntax --skip-test-swiftformat --skip-test-skstresstester --skip-test-swiftdocc --skip-build-ios --skip-test-ios --skip-build-lldb '--extra-cmake-options=-DCMAKE_ZLIB_ROOT=/usr/local -DCMAKE_ZSTD_ROOT=/usr/local -Dzstd_INCLUDE_DIR=/usr/local/include -Dzstd_LIBRARY=/usr/local/lib/libzstd.dylib -Dzstd_STATIC_LIBRARY=/usr/local/lib/libzstd.a -DLLVM_USE_STATIC_ZSTD:BOOL=TRUE -DLLDB_INCLUDE_TESTS:BOOL=FALSE -DSWIFT_ENABLE_EXPERIMENTAL_CONCURRENCY:BOOL=TRUE' 2>&1|tee toolchain-osx.log) || exit 1

#exit
# from
# time utils/build-toolchain buildbot_osx_package  -a 2>&1|tee ../toolchain.log

# Fixup libswiftUnicodeDataTables.a to be a proper ELF file

LIB_FILE=swift-nightly-install-osx/Library/Developer/Toolchains/swift-LOCAL-${TOOLCHAIN_DATE}-a.xctoolchain/usr/lib/swift/embedded/x86_64-unknown-none-elf-kernel/libswiftUnicodeDataTables.a
BUILD_DIR=../build/buildbot_osx/swift-macosx-arm64/
rm  ${LIB_FILE}
llvm-ar rcs ${LIB_FILE} ${BUILD_DIR}/stdlib/public/stubs/Unicode/CMakeFiles/embedded-unicode-x86_64-unknown-none-elf-kernel.dir/*.cpp.o

pushd /Users/spse/src/swift-project/build/swift-nightly-install-osx
rm ${TOOLCHAIN_NAME}-osx.tar.gz
tar -c -v -z -f ../${TOOLCHAIN_NAME}-osx.tar.gz Library/Developer/Toolchains/${TOOLCHAIN_NAME}.xctoolchain
popd
