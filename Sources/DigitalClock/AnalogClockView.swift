import SwiftUI

/// Analog clock drawn with Canvas. The second hand moves smoothly.
struct AnalogClockView: View {
    let date: Date
    let theme: ClockTheme
    var size: CGFloat = 140

    var body: some View {
        Canvas { context, canvasSize in
            let center = CGPoint(
                x: canvasSize.width / 2, y: canvasSize.height / 2
            )
            let radius = min(canvasSize.width, canvasSize.height) / 2 - 2

            // Outer rim
            let face = Path(ellipseIn: CGRect(
                x: center.x - radius, y: center.y - radius,
                width: radius * 2, height: radius * 2
            ))
            context.stroke(
                face,
                with: .color(theme.secondary.opacity(0.55)),
                lineWidth: 1.5
            )

            // Tick marks
            for i in 0..<60 {
                let isHour = i % 5 == 0
                let angle = Angle.degrees(Double(i) * 6 - 90)
                let inner: CGFloat = isHour
                    ? radius - radius * 0.14
                    : radius - radius * 0.06
                let outer = radius - 2
                let p1 = point(center: center, radius: inner, angle: angle)
                let p2 = point(center: center, radius: outer, angle: angle)
                var path = Path()
                path.move(to: p1)
                path.addLine(to: p2)
                let tickColor = isHour
                    ? theme.primary
                    : theme.secondary.opacity(0.7)
                context.stroke(
                    path,
                    with: .color(tickColor),
                    lineWidth: isHour ? 2.5 : 1
                )
            }

            var cal = ClockFormatting.calendar
            cal.timeZone = .current
            let c = cal.dateComponents([.hour, .minute, .second], from: date)
            let frac = date.timeIntervalSince1970
                .truncatingRemainder(dividingBy: 1)
            let hour = Double((c.hour ?? 0) % 12)
                + Double(c.minute ?? 0) / 60.0
            let minute = Double(c.minute ?? 0) + Double(c.second ?? 0) / 60.0
            let second = Double(c.second ?? 0) + frac

            drawHand(
                context: &context, center: center, radius: radius,
                fraction: hour / 12.0, length: 0.55, width: 5,
                color: theme.primary
            )
            drawHand(
                context: &context, center: center, radius: radius,
                fraction: minute / 60.0, length: 0.80, width: 3.5,
                color: theme.primary
            )
            drawHand(
                context: &context, center: center, radius: radius,
                fraction: second / 60.0, length: 0.88, width: 1.5,
                color: theme.accent
            )

            // Center pin
            context.fill(
                Path(ellipseIn: CGRect(
                    x: center.x - 4, y: center.y - 4, width: 8, height: 8
                )),
                with: .color(theme.accent)
            )
        }
        .frame(width: size, height: size)
        .accessibilityLabel(Localization.text("Analog Clock"))
    }

    private func point(
        center: CGPoint, radius: CGFloat, angle: Angle
    ) -> CGPoint {
        CGPoint(
            x: center.x + radius * cos(angle.radians),
            y: center.y + radius * sin(angle.radians)
        )
    }

    private func drawHand(
        context: inout GraphicsContext,
        center: CGPoint,
        radius: CGFloat,
        fraction: Double,
        length: CGFloat,
        width: CGFloat,
        color: Color
    ) {
        let angle = Angle.degrees(fraction * 360 - 90)
        let tip = point(center: center, radius: radius * length, angle: angle)
        var path = Path()
        path.move(to: center)
        path.addLine(to: tip)
        context.stroke(
            path,
            with: .color(color),
            style: StrokeStyle(lineWidth: width, lineCap: .round)
        )
    }
}
