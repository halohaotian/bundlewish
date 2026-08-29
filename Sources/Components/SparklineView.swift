// SparklineView — small hand-drawn-feel price history curve.
// Uses SwiftUI Path with cubic Bezier interpolation. No chart library.

import SwiftUI

struct SparklineView: View {
    /// (date, price) tuples; if fewer than 2 points, shows a flat dot
    let points: [(date: Date, price: Decimal)]
    var lineColor: Color = Theme.accent
    var fillColor: Color? = nil

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let path = makePath(in: geo.size, fill: true) {
                    path
                        .fill(Theme.accentSoft.opacity(0.4))
                }
                if let path = makePath(in: geo.size, fill: false) {
                    path
                        .stroke(lineColor, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                }
            }
        }
    }

    private func makePath(in size: CGSize, fill: Bool) -> Path? {
        guard points.count >= 2 else { return nil }
        let prices = points.map { NSDecimalNumber(decimal: $0.price).doubleValue }
        guard let minP = prices.min(), let maxP = prices.max() else { return nil }
        let range = max(maxP - minP, 0.0001)
        let stepX = size.width / CGFloat(max(points.count - 1, 1))

        let pts: [CGPoint] = prices.enumerated().map { idx, p in
            let x = CGFloat(idx) * stepX
            let y = size.height - CGFloat((p - minP) / range) * size.height
            return CGPoint(x: x, y: y)
        }

        var path = Path()
        path.move(to: pts[0])
        // Cubic Bezier smoothing — "hand-drawn" feel
        for i in 1..<pts.count {
            let prev = pts[i - 1]
            let curr = pts[i]
            let mid1 = CGPoint(x: (prev.x + curr.x) / 2, y: prev.y)
            let mid2 = CGPoint(x: (prev.x + curr.x) / 2, y: curr.y)
            path.addCurve(to: curr, control1: mid1, control2: mid2)
        }

        if fill {
            path.addLine(to: CGPoint(x: pts.last!.x, y: size.height))
            path.addLine(to: CGPoint(x: pts.first!.x, y: size.height))
            path.closeSubpath()
        }
        return path
    }
}

#Preview {
    VStack(spacing: 24) {
        SparklineView(points: [
            (.now.addingTimeInterval(-86400 * 30), 199.99),
            (.now.addingTimeInterval(-86400 * 20), 189.99),
            (.now.addingTimeInterval(-86400 * 10), 184.99),
            (.now, 179.99),
        ])
        .frame(width: 100, height: 40)
    }
    .padding()
    .background(Theme.paperLight)
}
