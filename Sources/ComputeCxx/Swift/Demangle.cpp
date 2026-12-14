#include "Demangle.h"

#include <cstdint>

namespace IAG {
namespace swift {
namespace demangle {

llvm::StringRef make_symbolic_mangled_name_string_ref(const char *base) {
    if (!base) {
        return {};
    }

    auto end = base;
    while (*end != '\0') {
        // Skip over symbolic references.
        if (*end >= '\x01' && *end <= '\x17') {
            end += sizeof(uint32_t);
        } else if (*end >= '\x18' && *end <= '\x1F') {
            end += sizeof(void *);
        }
        ++end;
    }
    return llvm::StringRef(base, end - base);
}

} // namespace demangle
} // namespace swift
} // namespace IAG
