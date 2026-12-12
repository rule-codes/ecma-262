import Byte

extension ECMA.`262`.Template {
    public struct Literal: Sendable, Hashable {
        public let characters: String

        public init(_ text: String) {
            guard Self.needsEscape(text) else {
                self.characters = text
                return
            }
            var bytes: [Byte] = []
            bytes.reserveCapacity(text.utf8.count * 2)
            var units = text.utf8.makeIterator()
            var pending = units.next()
            while let unit = pending {
                pending = units.next()
                switch unit {
                case UInt8(ascii: "\\"):
                    bytes.append(Byte(bitPattern: UInt8(ascii: "\\")))
                    bytes.append(Byte(bitPattern: unit))

                case UInt8(ascii: "`"):
                    bytes.append(Byte(bitPattern: UInt8(ascii: "\\")))
                    bytes.append(Byte(bitPattern: unit))

                case UInt8(ascii: "$") where pending == UInt8(ascii: "{"):
                    bytes.append(Byte(bitPattern: UInt8(ascii: "\\")))
                    bytes.append(Byte(bitPattern: unit))

                case UInt8(ascii: "\r"):
                    bytes.append(Byte(bitPattern: UInt8(ascii: "\\")))
                    bytes.append(Byte(bitPattern: UInt8(ascii: "r")))

                default:
                    bytes.append(Byte(bitPattern: unit))
                }
            }
            self.characters = String(decoding: bytes, as: UTF8.self)
        }

        private static func needsEscape(_ text: String) -> Bool {
            var units = text.utf8.makeIterator()
            var pending = units.next()
            while let unit = pending {
                pending = units.next()
                switch unit {
                case UInt8(ascii: "\\"), UInt8(ascii: "`"), UInt8(ascii: "\r"):
                    return true

                case UInt8(ascii: "$") where pending == UInt8(ascii: "{"):
                    return true

                default:
                    continue
                }
            }
            return false
        }
    }
}
