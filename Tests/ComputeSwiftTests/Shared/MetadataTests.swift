import Algorithms
import Testing

@Suite
struct MetadataTests {
    func hashableConformance() {
        func hashValue<T>(of value: T) -> Int where T: Hashable {
            value.hashValue
        }
        let metadata = Metadata(TestClass.self)
        #expect(hashValue(of: metadata) == metadata.hashValue)
        
    }
    
    func customStringConvertibleConformance() {
        func description<T>(of value: T) -> String where T: CustomStringConvertible {
            value.description
        }
        let metadata = Metadata(TestClass.self)
        #expect(description(of: metadata) == metadata.description)
        
    }
    
    @Test(
        arguments: Array<(Any.Type, String)> {
            (TestClass.self, "TestClass")
            (TestStruct.self, "TestStruct")
            (TestEnum.self, "TestEnum")
            (TestTaggedEnum.self, "TestTaggedEnum")
            (TestIndirectEnum.self, "TestIndirectEnum")
            (TestOptionalClass.self, "Optional<TestClass>")
            (TestOptionalStruct.self, "Optional<TestStruct>")
            #if canImport(CoreFoundation)
            (TestForeignClass.self, "CFDateRef")
            #endif
            (TestTuple.self, "(String, Int)")
            (TestFunction.self, "(String) -> Int")
            (TestExistential.self, "Hashable")
            (TestConstrainedExistential.self, "any Sequence<Self.Sequence.Element == String>")
            (TestComposedExistential.self, "CustomStringConvertible & Hashable")
            (TestMetatype.self, "TestClass.Type")
            #if canImport(Darwin)
            (TestObjCClass.self, "NSDate")
            #endif
            (TestExistentialMetatype.self, "Hashable.Protocol")
            (TestNamespace.TestNestedStruct.self, "TestNamespace.TestNestedStruct")
            (
                TestGenericStruct<String>.self, "TestGenericStruct<String>"
            )
            (
                TestGenericStruct<String>.TestNestedGenericStruct<Int>.self,
                "TestGenericStruct<String>.TestNestedGenericStruct<Int>"
            )
            (TestPackedGenericStruct<String, Int>.self, "TestPackedGenericStruct<Pack{String, Int}>")
        }
    )
    func description(of type: Any.Type, equals expectedDescription: String) {
        #expect(Metadata(type).description == expectedDescription)
    }

    @Test(
        arguments: Array<(Any.Type, Metadata.Kind)> {
            (TestClass.self, Metadata.Kind.class)
            (TestStruct.self, Metadata.Kind.struct)
            (TestEnum.self, Metadata.Kind.enum)
            (TestTaggedEnum.self, Metadata.Kind.enum)
            (TestIndirectEnum.self, Metadata.Kind.enum)
            (TestOptionalClass.self, Metadata.Kind.optional)
            (TestOptionalStruct.self, Metadata.Kind.optional)
            #if canImport(CoreFoundation)
            (TestForeignClass.self, Metadata.Kind.none)
            #endif
            (TestTuple.self, Metadata.Kind.tuple)
            (TestFunction.self, Metadata.Kind.function)
            (TestExistential.self, Metadata.Kind.existential)
            (TestConstrainedExistential.self, Metadata.Kind.none)
            (TestComposedExistential.self, Metadata.Kind.existential)
            (TestMetatype.self, Metadata.Kind.metatype)
            #if canImport(Darwin)
            (TestObjCClass.self, Metadata.Kind.none)
            #endif
            (TestExistentialMetatype.self, Metadata.Kind.metatype)
            (TestNamespace.TestNestedStruct.self, Metadata.Kind.struct)
            (TestGenericStruct<String>.self, Metadata.Kind.struct)
            (
                TestGenericStruct<String>.TestNestedGenericStruct<Int>.self,
                Metadata.Kind.struct
            )
            (TestPackedGenericStruct<String, Int>.self, Metadata.Kind.struct)
        }
    )
    func kind(of type: Any.Type, equals expectedKind: Metadata.Kind) {
        #expect(Metadata(type).kind == expectedKind)
    }

    @Suite
    struct SignatureTests {
        func equatableConformance() {
            func areEqual<T>(lhs: T, rhs: T) -> Bool where T: Equatable {
                lhs == rhs
            }
            let signature1 = Metadata(TestClass.self).signature
            let signature2 = Metadata(TestStruct.self).signature
            #expect(areEqual(lhs: signature1, rhs: signature1) == true)
            #expect(areEqual(lhs: signature1, rhs: signature2) == false)
        }
        
        @Test(
            "Metadata for nominal type has a valid signature",
            arguments: Array<(Any.Type, Bool)> {
                (TestClass.self, true)
                (TestStruct.self, true)
                (TestEnum.self, true)
                (TestTaggedEnum.self, true)
                (TestIndirectEnum.self, true)
                (TestOptionalClass.self, true)
                (TestOptionalStruct.self, true)
                #if canImport(CoreFoundation)
                (TestForeignClass.self, false)
                #endif
                (TestTuple.self, false)
                (TestFunction.self, false)
                (TestExistential.self, false)
                (TestConstrainedExistential.self, false)
                (TestComposedExistential.self, false)
                (TestMetatype.self, false)
                #if canImport(Darwin)
                (TestObjCClass.self, false)
                #endif
                (TestExistentialMetatype.self, false)
                (TestNamespace.self, true)
                (TestNamespace.TestNestedStruct.self, true)
                (
                    TestGenericStruct<String>.TestNestedGenericStruct<Int>.self,
                    true
                )
                (TestPackedGenericStruct<String, Int>.self, true)
            }
        )
        func signature(of type: Any.Type, isValid: Bool) {
            if isValid {
                #expect(Metadata(type).signature != Signature())
            } else {
                #expect(Metadata(type).signature == Signature())
            }
        }

        func signaturesAreUnique() {
            var signatures: [Signature] = []

            signatures.append(Metadata(TestClass.self).signature)
            signatures.append(Metadata(TestStruct.self).signature)
            signatures.append(Metadata(TestEnum.self).signature)
            signatures.append(Metadata(TestTaggedEnum.self).signature)
            signatures.append(Metadata(TestIndirectEnum.self).signature)
            signatures.append(Metadata(TestOptionalClass.self).signature)
            signatures.append(Metadata(TestOptionalStruct.self).signature)
            signatures.append(Metadata(TestNamespace.TestNestedStruct.self).signature)
            signatures.append(Metadata(TestGenericStruct<String>.self).signature)
            signatures.append(Metadata(TestGenericStruct<Int>.self).signature)
            signatures.append(Metadata(TestGenericStruct<String>.TestNestedGenericStruct<String>.self).signature)
            signatures.append(Metadata(TestGenericStruct<String>.TestNestedGenericStruct<Int>.self).signature)
            signatures.append(Metadata(TestGenericStruct<Int>.TestNestedGenericStruct<String>.self).signature)
            signatures.append(Metadata(TestGenericStruct<Int>.TestNestedGenericStruct<Int>.self).signature)
            signatures.append(Metadata(TestPackedGenericStruct<String, Int>.self).signature)
            signatures.append(Metadata(TestPackedGenericStruct<String, Int, Bool>.self).signature)

            for combination in signatures.combinations(ofCount: 2) {
                #expect(combination[0] != combination[1])
            }
        }

    }

    @Suite
    struct DescriptorTests {

        @Test(
            "Metadata for nominal type has a descriptor",
            arguments: Array<(Any.Type, Bool)> {
                (TestClass.self, true)
                (TestStruct.self, true)
                (TestEnum.self, true)
                (TestTaggedEnum.self, true)
                (TestIndirectEnum.self, true)
                (TestOptionalClass.self, true)
                (TestOptionalStruct.self, true)
                #if canImport(CoreFoundation)
                (TestForeignClass.self, false)
                #endif
                (TestTuple.self, false)
                (TestFunction.self, false)
                (TestExistential.self, false)
                (TestConstrainedExistential.self, false)
                (TestComposedExistential.self, false)
                (TestMetatype.self, false)
                #if canImport(Darwin)
                (TestObjCClass.self, false)
                #endif
                (TestExistentialMetatype.self, false)
                (TestNamespace.TestNestedStruct.self, true)
                (TestGenericStruct<String>.self, true)
                (
                    TestGenericStruct<String>.TestNestedGenericStruct<Int>.self,
                    true
                )
                (TestPackedGenericStruct<String, Int>.self, true)
            }
        )
        func descriptor(of type: Any.Type, hasDescriptor: Bool) {
            if hasDescriptor {
                #expect(Metadata(type).descriptor != nil)
            } else {
                #expect(Metadata(type).descriptor == nil)
            }
        }

        @Test(
            "Metadata for non-class nominal type has a nominal descriptor",
            arguments: Array<(Any.Type, Bool)> {
                (TestClass.self, false)
                (TestStruct.self, true)
                (TestEnum.self, true)
                (TestTaggedEnum.self, true)
                (TestIndirectEnum.self, true)
                (TestOptionalClass.self, true)
                (TestOptionalStruct.self, true)
                #if canImport(CoreFoundation)
                (TestForeignClass.self, false)
                #endif
                (TestTuple.self, false)
                (TestFunction.self, false)
                (TestExistential.self, false)
                (TestConstrainedExistential.self, false)
                (TestComposedExistential.self, false)
                (TestMetatype.self, false)
                #if canImport(Darwin)
                (TestObjCClass.self, false)
                #endif
                (TestExistentialMetatype.self, false)
                (TestNamespace.TestNestedStruct.self, true)
                (TestGenericStruct<String>.self, true)
                (
                    TestGenericStruct<String>.TestNestedGenericStruct<Int>.self,
                    true
                )
                (TestPackedGenericStruct<String, Int>.self, true)
            }
        )
        func nominalDescriptor(of type: Any.Type, hasNominalDescriptor: Bool) {
            if hasNominalDescriptor {
                #expect(Metadata(type).nominalDescriptor != nil)
            } else {
                #expect(Metadata(type).nominalDescriptor == nil)
            }
        }

        @Test(
            "Metadata for nominal type has a nominal descriptor name",
            arguments: Array<(Any.Type, String?)> {
                (TestClass.self, nil as String?)
                (TestStruct.self, "TestStruct")
                (TestEnum.self, "TestEnum")
                (TestTaggedEnum.self, "TestTaggedEnum")
                (TestIndirectEnum.self, "TestIndirectEnum")
                (TestOptionalClass.self, "Optional")
                (TestOptionalStruct.self, "Optional")
                #if canImport(CoreFoundation)
                (TestForeignClass.self, nil as String?)
                #endif
                (TestTuple.self, nil as String?)
                (TestFunction.self, nil as String?)
                (TestExistential.self, nil as String?)
                (TestConstrainedExistential.self, nil as String?)
                (TestComposedExistential.self, nil as String?)
                (TestMetatype.self, nil as String?)
                #if canImport(Darwin)
                (TestObjCClass.self, nil as String?)
                #endif
                (TestExistentialMetatype.self, nil as String?)
                (TestNamespace.TestNestedStruct.self, "TestNestedStruct")
                (TestGenericStruct<String>.self, "TestGenericStruct")
                (
                    TestGenericStruct<String>.TestNestedGenericStruct<Int>.self,
                    "TestNestedGenericStruct"
                )
                (TestPackedGenericStruct<String, Int>.self, "TestPackedGenericStruct")
            }
        )
        func nominalDescriptorName(of type: Any.Type, equals expectedNominalDescriptorName: String?) {
            if let expectedNominalDescriptorName {
                let nominalDescriptorName = Metadata(type).nominalDescriptorName.map { String(cString: $0) }
                #expect(nominalDescriptorName == expectedNominalDescriptorName)
            } else {
                #expect(Metadata(type).nominalDescriptorName == nil)
            }
        }
    }

    @Suite
    struct GlobalForEachFieldTests {

        struct StructFields {
            var first: Int = 0
            var second: Float = 0.0
            var third: Double = 0.0
        }

        @Test
        func enumeratesStructFields() {
            var fields: [(String, Int, any Any.Type)] = []
            forEachField(of: StructFields.self) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
            }

            #expect(fields.count == 3)

            #expect(fields[0].0 == "first")
            #expect(fields[0].1 == 0)
            #expect(fields[0].2 as Any.Type == Int.self)
            #expect(fields[1].0 == "second")
            #expect(fields[1].1 == 8)
            #expect(fields[1].2 as Any.Type == Float.self)
            #expect(fields[2].0 == "third")
            #expect(fields[2].1 == 16)
            #expect(fields[2].2 as Any.Type == Double.self)
        }

        struct NestedStructFields {
            var nested: StructFields
        }

        @Test
        func doesNotEnumerateNestedStructFields() {
            var fields: [(String, Int, any Any.Type)] = []
            forEachField(of: NestedStructFields.self) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
            }

            #expect(fields.count == 1)

            #expect(fields[0].0 == "nested")
            #expect(fields[0].1 == 0)
            #expect(fields[0].2 as Any.Type == StructFields.self)
        }

        class ClassFields {
            var first: Int = 0
            var second: Float = 0.0
            var third: Double = 0.0
        }

        @Test
        func doesNotEnumerateClassFields() {
            var fields: [(String, Int, any Any.Type)] = []
            forEachField(of: ClassFields.self) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
            }

            #expect(fields.count == 0)
        }

        class NestedClassFields {
            var nested: ClassFields = ClassFields()
        }

        @Test
        func doesNotEnumerateNestedClassFields() {
            var fields: [(String, Int, any Any.Type)] = []
            forEachField(of: NestedClassFields.self) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
            }

            #expect(fields.count == 0)
        }

        enum EnumFields {
            case first
            case second(Int)
            case third(Double)
        }

        @Test
        func doesNotEnumerateEnumFields() {
            var fields: [(String, Int, any Any.Type)] = []
            forEachField(of: EnumFields.self) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
            }

            #expect(fields.count == 0)
        }

        enum NestedEnumFields {
            case nested(EnumFields)
        }

        @Test
        func doesNotEnumerateNestedEnumFields() {
            var fields: [(String, Int, any Any.Type)] = []
            forEachField(of: EnumFields.self) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
            }

            #expect(fields.count == 0)
        }

        typealias TupleFields = (Int, Float, Double)

        @Test
        func doesNotEnumeratesTupleFields() {
            var fields: [(String, Int, any Any.Type)] = []
            forEachField(of: TupleFields.self) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
            }

            #expect(fields.count == 0)
        }

    }

    @Suite
    struct ForEachFieldTests {

        struct StructFields {
            var first: Int = 0
            var second: Float = 0.0
            var third: Double = 0.0
        }

        @Test
        func enumeratesStructFields() {
            let options: Metadata.ApplyOptions = []

            var fields: [(String, Int, any Any.Type)] = []
            let finished = Metadata(StructFields.self).forEachField(options: options) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
                return true
            }

            #expect(finished == true)
            #expect(fields.count == 3)

            #expect(fields[0].0 == "first")
            #expect(fields[0].1 == 0)
            #expect(fields[0].2 as Any.Type == Int.self)
            #expect(fields[1].0 == "second")
            #expect(fields[1].1 == 8)
            #expect(fields[1].2 as Any.Type == Float.self)
            #expect(fields[2].0 == "third")
            #expect(fields[2].1 == 16)
            #expect(fields[2].2 as Any.Type == Double.self)
        }

        @Test
        func doesNotEnumerateStructFieldsWhenEnumerateClassFieldsIsSpecified() {
            let options: Metadata.ApplyOptions = [.enumerateClassFields]

            var fields: [(String, Int, any Any.Type)] = []
            let finished = Metadata(StructFields.self).forEachField(options: options) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
                return true
            }

            #expect(finished == false)
            #expect(fields.count == 0)
        }

        @Test
        func doesNotEnumerateStructFieldsWhenEnumerateEnumCasesIsSpecified() {
            let options: Metadata.ApplyOptions = [.enumerateEnumCases]

            var fields: [(String, Int, any Any.Type)] = []
            let finished = Metadata(StructFields.self).forEachField(options: options) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
                return true
            }

            #expect(finished == false)
            #expect(fields.count == 0)
        }

        struct NestedStructFields {
            var nested: StructFields
        }

        @Test
        func doesNotEnumerateNestedStructFields() {
            let options: Metadata.ApplyOptions = []

            var fields: [(String, Int, any Any.Type)] = []
            let finished = Metadata(NestedStructFields.self).forEachField(options: options) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
                return true
            }

            #expect(finished == true)
            #expect(fields.count == 1)

            #expect(fields[0].0 == "nested")
            #expect(fields[0].1 == 0)
            #expect(fields[0].2 as Any.Type == StructFields.self)
        }

        class ClassFields {
            var first: Int = 0
            var second: Float = 0.0
            var third: Double = 0.0
        }

        @Test
        func doesNotEnumeratesClassFields() {
            let options: Metadata.ApplyOptions = []

            var fields: [(String, Int, any Any.Type)] = []
            let finished = Metadata(ClassFields.self).forEachField(options: options) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
                return true
            }

            #expect(finished == false)
            #expect(fields.count == 0)
        }

        @Test
        func enumeratesClassFieldsWhenEnumerateClassFieldsIsSpecified() {
            let options: Metadata.ApplyOptions = [.enumerateClassFields]

            var fields: [(String, Int, any Any.Type)] = []
            let finished = Metadata(ClassFields.self).forEachField(options: options) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
                return true
            }

            #expect(finished == true)
            #expect(fields.count == 3)

            #expect(fields[0].0 == "first")
            #expect(fields[0].1 == 16)
            #expect(fields[0].2 as Any.Type == Int.self)
            #expect(fields[1].0 == "second")
            #expect(fields[1].1 == 24)
            #expect(fields[1].2 as Any.Type == Float.self)
            #expect(fields[2].0 == "third")
            #expect(fields[2].1 == 32)
            #expect(fields[2].2 as Any.Type == Double.self)
        }

        class NestedClassFields {
            var nested: ClassFields = ClassFields()
        }

        @Test
        func doesNotEnumerateNestedClassFields() {
            let options: Metadata.ApplyOptions = [.enumerateClassFields]

            var fields: [(String, Int, any Any.Type)] = []
            let finished = Metadata(NestedClassFields.self).forEachField(options: options) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
                return true
            }

            #expect(finished == true)
            #expect(fields.count == 1)

            #expect(fields[0].0 == "nested")
            #expect(fields[0].1 == 16)
            #expect(fields[0].2 as Any.Type == ClassFields.self)
        }

        enum EnumFields {
            case first
            case second(Int)
            case third(Double)
        }

        @Test
        func doesNotEnumerateEnumFields() {
            let options: Metadata.ApplyOptions = []

            var fields: [(String, Int, any Any.Type)] = []
            let finished = Metadata(EnumFields.self).forEachField(options: options) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
                return true
            }

            #expect(finished == false)
            #expect(fields.count == 0)
        }

        @Test
        func enumeratesEnumFieldsWhenEnumerateEnumCasesIsSpecified() {
            let options: Metadata.ApplyOptions = [.enumerateEnumCases]

            var fields: [(String, Int, any Any.Type)] = []
            let finished = Metadata(EnumFields.self).forEachField(options: options) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
                return true
            }

            #expect(finished == true)
            #expect(fields.count == 2)

            #expect(fields[0].0 == "second")
            #expect(fields[0].1 == 0)
            #expect(fields[0].2 as Any.Type == Int.self)
            #expect(fields[1].0 == "third")
            #expect(fields[1].1 == 1)
            #expect(fields[1].2 as Any.Type == Double.self)
        }

        enum NestedEnumFields {
            case nested(EnumFields)
        }

        @Test
        func doesNotEnumerateNestedEnumFields() {
            let options: Metadata.ApplyOptions = [.enumerateEnumCases]

            var fields: [(String, Int, any Any.Type)] = []
            let finished = Metadata(NestedEnumFields.self).forEachField(options: options) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
                return true
            }

            #expect(finished == true)
            #expect(fields.count == 1)

            #expect(fields[0].0 == "nested")
            #expect(fields[0].1 == 0)
            #expect(fields[0].2 as Any.Type == EnumFields.self)
        }

        typealias TupleFields = (Int, Float, Double)

        @Test
        func doesNotEnumeratesTupleFields() {
            let options: Metadata.ApplyOptions = []

            var fields: [(String, Int, any Any.Type)] = []
            let finished = Metadata(TupleFields.self).forEachField(options: options) {
                fieldName,
                fieldOffset,
                fieldType in
                fields.append((String(cString: fieldName), fieldOffset, fieldType))
                return true
            }

            #expect(finished == false)
            #expect(fields.count == 0)
        }

    }

    @Suite
    struct EnumTests {

        @Test
        func withUnsafeMutablePointerToBasicEnum() {
            enum BasicEnum {
                case first
                case second
            }

            var value = BasicEnum.first
            var bodyCallCount = 0
            let finished = withUnsafePointerToEnumCase(of: &value) { _, _, _ in
                bodyCallCount += 1
            }

            #expect(finished == false)
            #expect(bodyCallCount == 0)
        }

        @Test
        func withUnsafeMutablePointerToIntEnum() {
            enum IntEnum: Int {
                case first = 1
                case second = 2
            }

            var value = IntEnum.first
            var bodyCallCount = 0
            let finished = withUnsafePointerToEnumCase(of: &value) { _, _, _ in
                bodyCallCount += 1
            }

            #expect(finished == false)
            #expect(bodyCallCount == 0)
        }

        @Test
        func withUnsafeMutablePointerToTaggedUnionEnum() {
            enum TaggedUnionEnum {
                case first
                case second(Int)
                case third(String)
            }

            var value1 = TaggedUnionEnum.first
            var bodyCallCount = 0
            let finished1 = withUnsafePointerToEnumCase(of: &value1) { _, _, _ in
                bodyCallCount += 1
            }

            #expect(finished1 == false)
            #expect(bodyCallCount == 0)

            var value2 = TaggedUnionEnum.second(1)
            var field2: (Int, any Any.Type, UnsafeRawPointer)?
            let finished2 = withUnsafePointerToEnumCase(of: &value2) { tag, fieldType, fieldValue in
                field2 = (tag, fieldType, fieldValue)
            }

            #expect(finished2 == true)
            #expect(field2 != nil)
            #expect(field2?.0 == 0)
            #expect(field2?.1 == Int.self)
            #expect(field2?.2.assumingMemoryBound(to: Int.self).pointee == 1)

            var value3 = TaggedUnionEnum.third("Test")

            var field3: (Int, any Any.Type, UnsafeRawPointer)?
            let finished3 = withUnsafePointerToEnumCase(of: &value3) { tag, fieldType, fieldValue in
                field3 = (tag, fieldType, fieldValue)
            }

            #expect(finished3 == true)
            #expect(field3 != nil)
            #expect(field3?.0 == 1)
            #expect(field3?.1 == String.self)
            #expect(field3?.2.assumingMemoryBound(to: String.self).pointee == "Test")
        }

        @Test
        func withUnsafeMutablePointerToIndirectEnum() {
            indirect enum IndirectEnum {
                case string(String)
                case indirectEnum(child: IndirectEnum)
            }

            var value1 = IndirectEnum.string("Test")

            var field1: (Int, any Any.Type, UnsafeRawPointer)?
            let finished1 = withUnsafePointerToEnumCase(of: &value1) { tag, fieldType, fieldValue in
                field1 = (tag, fieldType, fieldValue)
            }

            #expect(finished1 == true)
            #expect(field1 != nil)
            #expect(field1?.0 == 0)
            #expect(field1?.1 == String.self)
            #expect(field1?.2.assumingMemoryBound(to: String.self).pointee == "Test")

            var value2 = IndirectEnum.indirectEnum(child: .string("Test"))

            var field2: (Int, any Any.Type, UnsafeRawPointer)?
            let finished2 = withUnsafePointerToEnumCase(of: &value2) { tag, fieldType, fieldValue in
                field2 = (tag, fieldType, fieldValue)
            }

            #expect(finished2 == true)
            #expect(field2 != nil)
            #expect(field2?.0 == 1)
            // Cannot create a single-element tuple with an element label
            // #expect(field2?.1 == (child: IndirectEnum).self)
            if case .string(let string) = field2?.2.assumingMemoryBound(to: IndirectEnum.self).pointee {
                #expect(string == "Test")
            } else {
                #expect(Bool(false))
            }
        }


        @Test
        func withUnsafeMutablePointerToEnumCaseMutatesPayload() {
            enum TaggedUnionEnum: Equatable {
                case first
                case second(Int)
                case third(String)
            }

            var value = TaggedUnionEnum.second(1)
            var tag: Int?
            var fieldType: (any Any.Type)?
            let finished = withUnsafeMutablePointerToEnumCase(of: &value) { caseTag, caseFieldType, fieldValue in
                tag = caseTag
                fieldType = caseFieldType
                fieldValue.assumingMemoryBound(to: Int.self).pointee = 2
            }

            #expect(finished == true)
            #expect(tag == 0)
            #expect(fieldType == Int.self)
            #expect(value == .second(2))
        }

        @Test
        func withUnsafeMutablePointerToEnumCaseWithoutPayload() {
            enum TaggedUnionEnum {
                case first
                case second(Int)
            }

            var value = TaggedUnionEnum.first
            var bodyCallCount = 0
            let finished = withUnsafeMutablePointerToEnumCase(of: &value) { _, _, _ in
                bodyCallCount += 1
            }

            #expect(finished == false)
            #expect(bodyCallCount == 0)
        }

    }

}
