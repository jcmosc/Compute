#pragma once

#include <llvm/ADT/StringRef.h>

namespace IAG {
namespace swift {
namespace demangle {

/// Form a StringRef around the mangled name starting at base, if the name may
/// contain symbolic references.
///
/// - SeeAlso: [Demangle.h](https://github.com/swiftlang/swift/blob/release/6.3/include/swift/Demangling/Demangle.h)
llvm::StringRef make_symbolic_mangled_name_string_ref(const char *base);

} // namespace demangle
} // namespace swift
} // namespace IAG
