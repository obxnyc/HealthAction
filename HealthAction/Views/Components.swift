import SwiftUI

/// A titled card container.
struct Card<Content: View>: View {
    var title: String?
    var accessory: AnyView?
    @ViewBuilder var content: Content

    init(_ title: String? = nil, accessory: AnyView? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.accessory = accessory
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if title != nil || accessory != nil {
                HStack {
                    if let title {
                        Text(title.uppercased())
                            .font(.caption.weight(.bold))
                            .tracking(1.5)
                            .foregroundStyle(Theme.chalkDim)
                    }
                    Spacer()
                    if let accessory { accessory }
                }
            }
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}

/// A single scoreboard stat: big number over a label.
struct StatTile: View {
    var value: String
    var label: String
    var tint: Color = Theme.chalk

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(Theme.scoreboard(30))
                .foregroundStyle(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(label.uppercased())
                .font(.caption2.weight(.semibold))
                .tracking(1)
                .foregroundStyle(Theme.chalkDim)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .cardSurface(cornerRadius: 14)
    }
}

/// A labeled progress bar that fills with gold (or a custom tint).
struct TargetBar: View {
    var label: String
    var value: Double
    var target: Double
    var unit: String
    var tint: Color = Theme.gold
    /// When true, being over target is shown as danger (e.g. calories).
    var overIsBad: Bool = false

    private var fraction: Double {
        guard target > 0 else { return 0 }
        return min(1, max(0, value / target))
    }

    private var isOver: Bool { value > target && target > 0 }

    private var barColor: Color {
        if isOver && overIsBad { return Theme.danger }
        return tint
    }

    var body: some View {
        VStack(spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(label)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.chalk)
                Spacer()
                Text("\(Int(value.rounded())) / \(Int(target.rounded())) \(unit)")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(isOver && overIsBad ? Theme.danger : Theme.chalkDim)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.10))
                    Capsule()
                        .fill(barColor)
                        .frame(width: max(6, geo.size.width * fraction))
                }
            }
            .frame(height: 10)
        }
    }
}

/// A pill toggle used for habit checkboxes.
struct HabitToggle: View {
    var habit: Habit
    var isOn: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isOn ? Theme.gold : Theme.chalkDim)
                Image(systemName: habit.symbol)
                    .font(.footnote)
                    .foregroundStyle(isOn ? Theme.chalk : Theme.chalkDim)
                Text(habit.title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Theme.chalk)
                Spacer()
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .background(isOn ? Theme.gold.opacity(0.12) : Theme.surfaceHigh,
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isOn ? Theme.gold.opacity(0.5) : Theme.hairline, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

/// A circular progress ring, used for steps.
struct ProgressRing: View {
    var fraction: Double
    var lineWidth: CGFloat = 12
    var tint: Color = Theme.gold

    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.10), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(1, max(0, fraction)))
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

/// Formatting helpers shared across screens.
enum Fmt {
    static func weight(_ value: Double?) -> String {
        guard let value else { return "—" }
        return String(format: "%.1f", value)
    }

    static func int(_ value: Int?) -> String {
        guard let value else { return "—" }
        return value.formatted()
    }

    static func signedLbs(_ value: Double) -> String {
        String(format: "%.1f", value)
    }
}
