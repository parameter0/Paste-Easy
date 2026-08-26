import Carbon.HIToolbox
import Foundation

enum HotKeyModifier: String, Codable, CaseIterable, Hashable {
    case command
    case option
    case control
    case shift

    var label: String {
        switch self {
        case .command: return "Command"
        case .option: return "Option"
        case .control: return "Control"
        case .shift: return "Shift"
        }
    }

    var carbonFlag: UInt32 {
        switch self {
        case .command: return UInt32(cmdKey)
        case .option: return UInt32(optionKey)
        case .control: return UInt32(controlKey)
        case .shift: return UInt32(shiftKey)
        }
    }
}

enum HotKeyKey: String, Codable, CaseIterable, Hashable {
    case a, b, c, d, e, f, g, h, i, j, k, l, m, n, o, p, q, r, s, t, u, v, w, x, y, z
    case zero, one, two, three, four, five, six, seven, eight, nine
    case space, tab, returnKey, escape
    case f1, f2, f3, f4, f5, f6, f7, f8, f9, f10, f11, f12

    var label: String {
        switch self {
        case .zero: return "0"
        case .one: return "1"
        case .two: return "2"
        case .three: return "3"
        case .four: return "4"
        case .five: return "5"
        case .six: return "6"
        case .seven: return "7"
        case .eight: return "8"
        case .nine: return "9"
        case .space: return "Space"
        case .tab: return "Tab"
        case .returnKey: return "Return"
        case .escape: return "Escape"
        case .f1: return "F1"
        case .f2: return "F2"
        case .f3: return "F3"
        case .f4: return "F4"
        case .f5: return "F5"
        case .f6: return "F6"
        case .f7: return "F7"
        case .f8: return "F8"
        case .f9: return "F9"
        case .f10: return "F10"
        case .f11: return "F11"
        case .f12: return "F12"
        default:
            return rawValue.uppercased()
        }
    }

    var keyCode: UInt16 {
        switch self {
        case .a: return UInt16(kVK_ANSI_A)
        case .b: return UInt16(kVK_ANSI_B)
        case .c: return UInt16(kVK_ANSI_C)
        case .d: return UInt16(kVK_ANSI_D)
        case .e: return UInt16(kVK_ANSI_E)
        case .f: return UInt16(kVK_ANSI_F)
        case .g: return UInt16(kVK_ANSI_G)
        case .h: return UInt16(kVK_ANSI_H)
        case .i: return UInt16(kVK_ANSI_I)
        case .j: return UInt16(kVK_ANSI_J)
        case .k: return UInt16(kVK_ANSI_K)
        case .l: return UInt16(kVK_ANSI_L)
        case .m: return UInt16(kVK_ANSI_M)
        case .n: return UInt16(kVK_ANSI_N)
        case .o: return UInt16(kVK_ANSI_O)
        case .p: return UInt16(kVK_ANSI_P)
        case .q: return UInt16(kVK_ANSI_Q)
        case .r: return UInt16(kVK_ANSI_R)
        case .s: return UInt16(kVK_ANSI_S)
        case .t: return UInt16(kVK_ANSI_T)
        case .u: return UInt16(kVK_ANSI_U)
        case .v: return UInt16(kVK_ANSI_V)
        case .w: return UInt16(kVK_ANSI_W)
        case .x: return UInt16(kVK_ANSI_X)
        case .y: return UInt16(kVK_ANSI_Y)
        case .z: return UInt16(kVK_ANSI_Z)
        case .zero: return UInt16(kVK_ANSI_0)
        case .one: return UInt16(kVK_ANSI_1)
        case .two: return UInt16(kVK_ANSI_2)
        case .three: return UInt16(kVK_ANSI_3)
        case .four: return UInt16(kVK_ANSI_4)
        case .five: return UInt16(kVK_ANSI_5)
        case .six: return UInt16(kVK_ANSI_6)
        case .seven: return UInt16(kVK_ANSI_7)
        case .eight: return UInt16(kVK_ANSI_8)
        case .nine: return UInt16(kVK_ANSI_9)
        case .space: return UInt16(kVK_Space)
        case .tab: return UInt16(kVK_Tab)
        case .returnKey: return UInt16(kVK_Return)
        case .escape: return UInt16(kVK_Escape)
        case .f1: return UInt16(kVK_F1)
        case .f2: return UInt16(kVK_F2)
        case .f3: return UInt16(kVK_F3)
        case .f4: return UInt16(kVK_F4)
        case .f5: return UInt16(kVK_F5)
        case .f6: return UInt16(kVK_F6)
        case .f7: return UInt16(kVK_F7)
        case .f8: return UInt16(kVK_F8)
        case .f9: return UInt16(kVK_F9)
        case .f10: return UInt16(kVK_F10)
        case .f11: return UInt16(kVK_F11)
        case .f12: return UInt16(kVK_F12)
        }
    }
}

struct HotKeySettings: Codable, Equatable {
    var key: HotKeyKey
    var modifiers: Set<HotKeyModifier>

    static let `default` = HotKeySettings(key: .v, modifiers: [.option])

    var displayTitle: String {
        let modifierText = modifiers
            .sorted { $0.label < $1.label }
            .map(\ .label)
            .joined(separator: "+")

        if modifierText.isEmpty {
            return key.label
        }

        return modifierText + "+" + key.label
    }

    var carbonModifiers: UInt32 {
        modifiers.reduce(0) { result, modifier in
            result | modifier.carbonFlag
        }
    }
}

struct AppSettings: Codable, Equatable {
    var hotKey: HotKeySettings = .default
    var historyLimit: Int = 50
}
