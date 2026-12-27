import SwiftUI
import UIKit

enum Theme {
    static let green = Color(red: 0.071, green: 0.565, blue: 0.353)
    static let deep = Color(red: 0.039, green: 0.302, blue: 0.196)
    static let sun = Color(red: 0.98, green: 0.84, blue: 0.50)
    static let bg = dynamic(0xFFFFFF, 0x17191A)
    static let card = dynamic(0xFFFFFF, 0x202123)
    static let soft = dynamic(0xF4F4F5, 0x2A2B2E)
    static let line = dynamic(0xE8E8EB, 0x35363A)
    static let text = dynamic(0x0B0B0C, 0xF3F3F4)
    static let mute = dynamic(0x6B6B74, 0x9B9BA4)
    static let gradient = LinearGradient(colors: [Color(red: 0.098, green: 0.60, blue: 0.38), Color(red: 0.055, green: 0.455, blue: 0.278)],
                                         startPoint: .top, endPoint: .bottom)

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255,
                  blue: CGFloat(hex & 255) / 255, alpha: 1)
    }
}

enum FontStyleName: String { case regular = "Regular", medium = "Medium", bold = "Bold" }

extension Font {
    static func kurdeng(_ size: CGFloat, _ weight: FontStyleName = .regular) -> Font {
        .custom("Vazirmatn-" + weight.rawValue, size: size)
    }
}

enum Haptic {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func done() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

struct Press: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// The letter K made of two arrows.
struct KMark: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height, lw = w * 0.14
            func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * w, y: y * h) }
            let style = StrokeStyle(lineWidth: lw, lineCap: .round, lineJoin: .round)
            var stem = Path()
            stem.move(to: p(0.12, 0.08)); stem.addLine(to: p(0.12, 0.92))
            var up = Path()
            up.move(to: p(0.36, 0.50)); up.addLine(to: p(0.88, 0.10))
            up.move(to: p(0.60, 0.10)); up.addLine(to: p(0.88, 0.10)); up.addLine(to: p(0.88, 0.38))
            var down = Path()
            down.move(to: p(0.50, 0.56)); down.addLine(to: p(0.88, 0.90))
            down.move(to: p(0.60, 0.90)); down.addLine(to: p(0.88, 0.90)); down.addLine(to: p(0.88, 0.62))
            ctx.stroke(down, with: .color(Theme.sun), style: style)
            ctx.stroke(stem, with: .color(.white), style: style)
            ctx.stroke(up, with: .color(.white), style: style)
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

struct FlagView: View {
    let lang: Lang
    var body: some View {
        if lang.flag == "KU" {
            ZStack {
                VStack(spacing: 0) {
                    Color(red: 0.93, green: 0.11, blue: 0.14)
                    Color.white
                    Color(red: 0.15, green: 0.55, blue: 0.22)
                }
                Image(systemName: "sun.max.fill").font(.system(size: 8)).foregroundStyle(Color(red: 0.99, green: 0.74, blue: 0.07))
            }
            .frame(width: 22, height: 15)
            .clipShape(RoundedRectangle(cornerRadius: 3))
            .overlay(RoundedRectangle(cornerRadius: 3).stroke(Color.black.opacity(0.08)))
        } else {
            Text(lang.flag).font(.system(size: 19))
        }
    }
}
