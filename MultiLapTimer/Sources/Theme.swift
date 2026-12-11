import SwiftUI
import UIKit

enum Theme {
    static let background = Color(hex: "#05080B")!
    static let backgroundTop = Color(hex: "#08131A")!
    static let panel = Color(hex: "#0C1218")!
    static let panelRaised = Color(hex: "#101923")!
    static let border = Color(hex: "#1C2B35")!
    static let borderSoft = Color(hex: "#142028")!
    static let text = Color(hex: "#F2F7FA")!
    static let textSoft = Color(hex: "#B5C5CF")!
    static let muted = Color(hex: "#7F929E")!
    static let cyan = Color(hex: "#00E5FF")!
    static let green = Color(hex: "#3BE39A")!
    static let amber = Color(hex: "#FFB454")!
    static let red = Color(hex: "#FF6172")!

    static var screenGradient: LinearGradient {
        LinearGradient(
            colors: [backgroundTop, background, Color(hex: "#020405")!],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

extension Color {
    init?(hex: String) {
        var value = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("#") {
            value.removeFirst()
        }
        guard value.count == 6, let number = UInt64(value, radix: 16) else {
            return nil
        }
        let red = Double((number >> 16) & 0xFF) / 255.0
        let green = Double((number >> 8) & 0xFF) / 255.0
        let blue = Double(number & 0xFF) / 255.0
        self = Color(red: red, green: green, blue: blue)
    }

    var hexString: String {
        let uiColor = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        guard uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return Stopwatch.defaultColorHex
        }
        return String(
            format: "#%02X%02X%02X",
            Int((red * 255).rounded()),
            Int((green * 255).rounded()),
            Int((blue * 255).rounded())
        )
    }

    func dimmed(_ factor: Double) -> Color {
        let uiColor = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        guard uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return self
        }
        let f = CGFloat(min(max(factor, 0), 1))
        return Color(
            red: Double(red * f),
            green: Double(green * f),
            blue: Double(blue * f),
            opacity: Double(alpha)
        )
    }
}

extension Color {
    static func accent(for stopwatch: Stopwatch) -> Color {
        Color(hex: stopwatch.colorHex) ?? Theme.cyan
    }
}

struct CardSurface: ViewModifier {
    var stroke: Color
    var lineWidth: CGFloat = 1

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Theme.panel)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(stroke, lineWidth: lineWidth)
            )
    }
}

extension View {
    func cardSurface(stroke: Color) -> some View {
        modifier(CardSurface(stroke: stroke))
    }
}
