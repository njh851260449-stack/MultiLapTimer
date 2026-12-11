import SwiftUI

struct TimeDisplayView: View {
    let text: String
    let color: Color
    let font: TimeFont
    let height: CGFloat

    var body: some View {
        Group {
            switch font {
            case .seven:
                Canvas { context, size in
                    drawSevenSegment(context: &context, size: size)
                }
            case .mono, .rounded:
                Text(text)
                    .font(.system(
                        size: max(20, height * 0.58),
                        weight: .bold,
                        design: font == .mono ? .monospaced : .rounded
                    ))
                    .minimumScaleFactor(0.30)
                    .lineLimit(1)
                    .padding(.horizontal, 4)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .foregroundStyle(color)
            }
        }
        .frame(height: height)
        .accessibilityLabel(text)
    }

    private static let segments: [[Bool]] = [
        [true, true, true, true, true, true, false],   // 0
        [false, true, true, false, false, false, false], // 1
        [true, true, false, true, true, false, true],  // 2
        [true, true, true, true, false, false, true],  // 3
        [false, true, true, false, false, true, true], // 4
        [true, false, true, true, false, true, true],  // 5
        [true, false, true, true, true, true, true],   // 6
        [true, true, true, false, false, false, false],// 7
        [true, true, true, true, true, true, true],    // 8
        [true, true, true, true, false, true, true]    // 9
    ]

    private func drawSevenSegment(context: inout GraphicsContext, size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        let characters = Array(text)
        let availableWidth = size.width
        let availableHeight = size.height
        let digitHeight = availableHeight * 0.76
        let digitWidth = digitHeight * 0.54
        let gap = availableHeight * 0.035
        let separatorWidth = availableHeight * 0.13

        let digitCount = characters.filter { $0.isNumber }.count
        let separatorCount = characters.filter { $0 == ":" || $0 == "." }.count
        let totalWidth = CGFloat(digitCount) * digitWidth
            + CGFloat(max(0, digitCount + separatorCount - 1)) * gap
            + CGFloat(separatorCount) * separatorWidth
        var x = (availableWidth - totalWidth) / 2
        let top = (availableHeight - digitHeight) / 2

        for character in characters {
            if let digit = character.wholeNumberValue {
                drawDigit(context: &context, digit: digit, x: x, y: top,
                          width: digitWidth, height: digitHeight)
                x += digitWidth + gap
            } else if character == ":" {
                drawColon(context: &context, x: x + separatorWidth / 2,
                          top: top, height: digitHeight)
                x += separatorWidth + gap
            } else if character == "." {
                drawDot(context: &context, x: x + separatorWidth / 2,
                        top: top, height: digitHeight)
                x += separatorWidth + gap
            }
        }
    }

    private func drawDigit(context: inout GraphicsContext, digit: Int, x: CGFloat,
                           y: CGFloat, width: CGFloat, height: CGFloat) {
        let active = Self.segments[digit]
        let thickness = max(2, height * 0.125)
        var x0 = x + thickness * 0.05
        var x1 = x + width - thickness * 0.05
        let y0 = y + thickness * 0.05
        let y1 = y + height - thickness * 0.05
        let mid = (y0 + y1) / 2

        if digit == 1 {
            let barLeft = x + (width - thickness) / 2
            x0 = barLeft
            x1 = barLeft + thickness
        }

        if active[0] { horizontal(context: &context, x0: x0, x1: x1, centerY: y0, t: thickness) }
        if active[6] { horizontal(context: &context, x0: x0, x1: x1, centerY: mid, t: thickness) }
        if active[3] { horizontal(context: &context, x0: x0, x1: x1, centerY: y1, t: thickness) }
        if active[5] { vertical(context: &context, x: x0, y0: y0, y1: mid, t: thickness) }
        if active[1] { vertical(context: &context, x: x1 - thickness, y0: y0, y1: mid, t: thickness) }
        if active[4] { vertical(context: &context, x: x0, y0: mid, y1: y1, t: thickness) }
        if active[2] { vertical(context: &context, x: x1 - thickness, y0: mid, y1: y1, t: thickness) }
    }

    private func horizontal(context: inout GraphicsContext, x0: CGFloat, x1: CGFloat,
                            centerY: CGFloat, t: CGFloat) {
        let rect = CGRect(x: x0, y: centerY - t / 2, width: max(0, x1 - x0), height: t)
        context.fill(Path(roundedRect: rect, cornerRadius: t * 0.22), with: .color(color))
    }

    private func vertical(context: inout GraphicsContext, x: CGFloat, y0: CGFloat,
                          y1: CGFloat, t: CGFloat) {
        let overlap = t * 0.08
        let rect = CGRect(x: x, y: y0 - overlap, width: t,
                          height: max(0, y1 - y0 + overlap * 2))
        context.fill(Path(roundedRect: rect, cornerRadius: t * 0.22), with: .color(color))
    }

    private func drawColon(context: inout GraphicsContext, x: CGFloat, top: CGFloat,
                           height: CGFloat) {
        let radius = max(2.2, height * 0.072)
        let y1 = top + height * 0.33
        let y2 = top + height * 0.67
        context.fill(
            Path(ellipseIn: CGRect(x: x - radius, y: y1 - radius,
                                   width: radius * 2, height: radius * 2)),
            with: .color(color)
        )
        context.fill(
            Path(ellipseIn: CGRect(x: x - radius, y: y2 - radius,
                                   width: radius * 2, height: radius * 2)),
            with: .color(color)
        )
    }

    private func drawDot(context: inout GraphicsContext, x: CGFloat, top: CGFloat,
                         height: CGFloat) {
        let radius = max(2.2, height * 0.064)
        let y = top + height * 0.90
        context.fill(
            Path(ellipseIn: CGRect(x: x - radius, y: y - radius,
                                   width: radius * 2, height: radius * 2)),
            with: .color(color)
        )
    }
}
