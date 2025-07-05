Swift and stdlib suitable for x86_64 kernel coding

This is based on Embedded Swift with a few small changes. Embedded Swift allows
programs to be written that can run on bare metal as it excludes a lot of the
stdlib functionality that requires an underlying OS.

This repo is a fork of the apple/swift used for building [swift-project1]
(https://github.com/spevans/swift-project1) and contains three main changes:

1. An extra embdedded runtime `x86_64-unknown-none-elf-kernel`. This is based on
   the normal `x86_64-unknown-none-elf` with a change made to allow it to run in
   the upper half of the address space.

   This change is required as the top bit is used by Swift to signal that a
   pointer is immortal or not (ie will it be subject to ARC). This required
   inverting the meaning of the bit. The change is extended to the String
   type which requires similar handling due to its implementation of short
   strings that are permanently immortal.

   This change creates a target variant of `x86_64-unknown-none-elf-kernel`
   The extra files are as follows:

  Current files

```
usr/lib/swift/embedded/_Builtin_float.swiftmodule/x86_64-unknown-none-elf.swiftmodule
usr/lib/swift/embedded/_Volatile.swiftmodule/x86_64-unknown-none-elf.swiftmodule
usr/lib/swift/embedded/Synchronization.swiftmodule/x86_64-unknown-none-elf.swiftmodule
usr/lib/swift/embedded/_Concurrency.swiftmodule/x86_64-unknown-none-elf.swiftmodule
usr/lib/swift/embedded/Swift.swiftmodule/x86_64-unknown-none-elf.swiftmodule
```

  New files added in

```
usr/lib/swift/embedded/_Builtin_float.swiftmodule/x86_64-unknown-none-elf-kernel.swiftmodule
usr/lib/swift/embedded/_Volatile.swiftmodule/x86_64-unknown-none-elf-kernel.swiftmodule
usr/lib/swift/embedded/Synchronization.swiftmodule/x86_64-unknown-none-elf-kernel.swiftmodule
usr/lib/swift/embedded/_Concurrency.swiftmodule/x86_64-unknown-none-elf-kernel.swiftmodule
usr/lib/swift/embedded/Swift.swiftmodule/x86_64-unknown-none-elf-kernel.swiftmodule
```

2. Added a new frontend option `-embedded-runtime-variant`=<variant> which is
   appended to the end of the target triple name. So on an x86_64 target this
   would change from `x86_64-unknown-none-elf.swiftmodule` to
   `x86_64-unknown-none-elf-variant.swiftmodule`.

   When compiling using swiftc the option can be passed with
   -Xfrontend -embedded-runtime-variant=kernel  

3. A workaround was added for the file `x86_64-unknown-none-elf-kernel/libswiftUnicodeDataTables.a`
   as on macOS the output file is not ELF due to the wrong linker being used.
   This should be fixable within the CMakefile and currently it is probably
   broken for all embedded swift ELF targets. It does not occur on linux as
   and ELF linker is the default so the correct file format is produced by
   default. The change is just in a build script that fixes the file up after
   the toolchain has been built.

Current issues.

The enum tagging bits has been worked around by only using the low three bits
of the pointer, adjusting SWIFT_ABI_DEFAULT_64BIT_SPARE_BITS_MASK to
0x0000000000000007ULL. This does reduce the number of tagged pointers
that can be used in enum cases.

The bits that can be marked as spare are dependant on the alignment returned
from the malloc() implementaton. If it aligns to 16byte address then an
extra bit can be spared.

This mask is set in the TargetInfo used for code generation, and is activated
on the -Xfrontend -embedded-runtime-variant=kernel options for now.
A better solution may be possible in the future.


Background on the enum issue:
On x86_64, certain bits in the pointer are treated as spare bits eg
```
// Only the bottom 56 bits are used, and heap objects are eight-byte-aligned.
#define SWIFT_ABI_DEFAULT_64BIT_SPARE_BITS_MASK 0xFF00000000000007ULL
```

and so are used in enum cases to store the disciminator in some circumstances
where the payload in a reference. Although the bit is stil spare, because it is
inverted due to being used for the immortal bit, its value is flipped however
the compiler generates code that just assumes all of the bits should be cleared,
thus the pointer becomes invalid. This would require 1 of two possible fixes:

1. After the AND to clear the spare bits, perform an OR to set the top bit. This
   has the downside or requiring an extra instruction for all masking.
2. Mark the top bit as not spare, this has the disadvantage of losing 1 bit.

Neither solution is optimal but (2) may be prefered for simplicity.
There may also be other cases where the top bit being flipped casues issues
but so far no other cases have shown up.



A new branch is created each time the changes are rebased onto the latest swift
upstream master so that the changes are kept at the top of the commits, and to
make it easier to use an older version. The build script creates a tgz based on
the date to maintain multiple versions.

The rest of the swift repositories need to be checked out, this can be done with
`./utils/update-checkout --clone`.

To build  on macOS use `utils/build-toolchain buildbot_osx_package,no_assertions,no_test` and
on Linux use `utils/build-toolchain buildbot_linux -a`

