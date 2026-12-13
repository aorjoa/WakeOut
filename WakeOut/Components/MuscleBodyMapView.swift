import SwiftUI

/// Clean anatomical upper-body visual map (Front + Back views) highlighting primary and secondary target muscles in Thai.
struct MuscleBodyMapView: View {
    let primaryMuscles: [TargetMuscle]
    let secondaryMuscles: [TargetMuscle]

    private func colorFor(_ muscle: TargetMuscle) -> Color {
        if primaryMuscles.contains(muscle) {
            return AorColor.coralAccent
        }
        if secondaryMuscles.contains(muscle) {
            return Color(hex: 0xFFB09E)
        }
        return Color(hex: 0xDDDDE6)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("กล้ามเนื้อที่ได้ฝึก")
                    .font(AorFont.thaiTitle(18.5, weight: .bold))
                    .foregroundStyle(AorColor.textPrimary)

                Spacer()

                HStack(spacing: 12) {
                    legendDot(color: AorColor.coralAccent, text: "หลัก")
                    legendDot(color: Color(hex: 0xFFB09E), text: "รอง")
                }
            }

            HStack(spacing: 14) {
                VStack(spacing: 8) {
                    frontUpperBodyDiagram
                        .frame(height: 152)
                    Text("ด้านหน้า (หน้าแขน • ท้อง)")
                        .font(AorFont.thaiBody(13, weight: .semibold))
                        .foregroundStyle(AorColor.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(AorColor.canvasBackground)
                )

                VStack(spacing: 8) {
                    backUpperBodyDiagram
                        .frame(height: 152)
                    Text("ด้านหลัง (หลังแขน • ไหล่)")
                        .font(AorFont.thaiBody(13, weight: .semibold))
                        .foregroundStyle(AorColor.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(AorColor.canvasBackground)
                )
            }

            // Readable Thai Muscle Pills
            FlowTagLayout(spacing: 8) {
                ForEach(primaryMuscles) { muscle in
                    HStack(spacing: 6) {
                        Circle()
                            .fill(AorColor.coralAccent)
                            .frame(width: 8, height: 8)
                        Text(muscle.thaiName)
                            .font(AorFont.thaiBody(14, weight: .semibold))
                            .foregroundStyle(AorColor.coralAccentDark)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(AorColor.coralSoft))
                }

                ForEach(secondaryMuscles) { muscle in
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color(hex: 0xF09B88))
                            .frame(width: 8, height: 8)
                        Text(muscle.thaiName)
                            .font(AorFont.thaiBody(14, weight: .medium))
                            .foregroundStyle(AorColor.textSecondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(AorColor.subtleSurface))
                }
            }
        }
        .padding(16)
        .aorCard(radius: 16, borderColor: AorColor.borderSubtle, lineWidth: 1)
    }

    private func legendDot(color: Color, text: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 9, height: 9)
            Text(text)
                .font(AorFont.thaiBody(13.5, weight: .semibold))
                .foregroundStyle(AorColor.textSecondary)
        }
    }

    // MARK: - Front Silhouette

    private var frontUpperBodyDiagram: some View {
        Canvas { context, size in
            let cx = size.width / 2
            let scale = min(size.width / 130, size.height / 146)

            func pt(_ dx: CGFloat, _ dy: CGFloat) -> CGPoint {
                CGPoint(x: cx + dx * scale, y: 18 * scale + dy * scale)
            }

            // Head & Neck
            let headRect = CGRect(x: cx - 12 * scale, y: 4 * scale, width: 24 * scale, height: 24 * scale)
            context.fill(Path(ellipseIn: headRect), with: .color(Color(hex: 0xDDDDE6)))
            let neckRect = CGRect(x: cx - 5 * scale, y: 26 * scale, width: 10 * scale, height: 10 * scale)
            context.fill(Path(roundedRect: neckRect, cornerRadius: 3), with: .color(Color(hex: 0xDDDDE6)))

            // Torso base
            var torso = Path()
            torso.move(to: pt(-24, 18))
            torso.addLine(to: pt(24, 18))
            torso.addLine(to: pt(19, 98))
            torso.addLine(to: pt(-19, 98))
            torso.closeSubpath()
            context.fill(torso, with: .color(Color(hex: 0xE8E8F0)))

            // Shoulders (Deltoids)
            for side in [-1.0, 1.0] {
                let sRect = CGRect(
                    x: cx + CGFloat(side) * 28 * scale - 9 * scale,
                    y: 34 * scale,
                    width: 18 * scale,
                    height: 18 * scale
                )
                context.fill(Path(ellipseIn: sRect), with: .color(colorFor(.shoulders)))
            }

            // Chest (Pecs)
            for side in [-1.0, 1.0] {
                let cRect = CGRect(
                    x: cx + (side < 0 ? -19 : 2) * scale,
                    y: 40 * scale,
                    width: 17 * scale,
                    height: 15 * scale
                )
                context.fill(Path(roundedRect: cRect, cornerRadius: 5 * scale), with: .color(colorFor(.chest)))
            }

            // Biceps (Front upper arms)
            for side in [-1.0, 1.0] {
                let bRect = CGRect(
                    x: cx + CGFloat(side) * 32 * scale - 6.5 * scale,
                    y: 50 * scale,
                    width: 13 * scale,
                    height: 26 * scale
                )
                context.fill(Path(roundedRect: bRect, cornerRadius: 6 * scale), with: .color(colorFor(.biceps)))
            }

            // Forearms
            for side in [-1.0, 1.0] {
                let fRect = CGRect(
                    x: cx + CGFloat(side) * 35 * scale - 5.5 * scale,
                    y: 78 * scale,
                    width: 11 * scale,
                    height: 28 * scale
                )
                context.fill(Path(roundedRect: fRect, cornerRadius: 5 * scale), with: .color(colorFor(.forearms)))
            }

            // Upper Abs (4 crisp packs)
            for row in 0..<2 {
                for side in [-1, 1] {
                    let abRect = CGRect(
                        x: cx + (side < 0 ? -10.5 : 1.5) * scale,
                        y: (59 + CGFloat(row) * 13) * scale,
                        width: 9 * scale,
                        height: 10.5 * scale
                    )
                    context.fill(Path(roundedRect: abRect, cornerRadius: 3 * scale), with: .color(colorFor(.upperAbs)))
                }
            }

            // Lower Abs (2 packs + lower taper)
            for side in [-1, 1] {
                let lowRect = CGRect(
                    x: cx + (side < 0 ? -10 : 1.5) * scale,
                    y: 86 * scale,
                    width: 8.5 * scale,
                    height: 13 * scale
                )
                context.fill(Path(roundedRect: lowRect, cornerRadius: 3.5 * scale), with: .color(colorFor(.lowerAbs)))
            }

            // Obliques (side abs curves)
            for side in [-1.0, 1.0] {
                let oRect = CGRect(
                    x: cx + (side < 0 ? -18.5 : 12.5) * scale,
                    y: 62 * scale,
                    width: 6 * scale,
                    height: 31 * scale
                )
                context.fill(Path(roundedRect: oRect, cornerRadius: 3 * scale), with: .color(colorFor(.obliques)))
            }
        }
    }

    // MARK: - Back Silhouette

    private var backUpperBodyDiagram: some View {
        Canvas { context, size in
            let cx = size.width / 2
            let scale = min(size.width / 130, size.height / 146)

            func pt(_ dx: CGFloat, _ dy: CGFloat) -> CGPoint {
                CGPoint(x: cx + dx * scale, y: 18 * scale + dy * scale)
            }

            // Head & Neck
            let headRect = CGRect(x: cx - 12 * scale, y: 4 * scale, width: 24 * scale, height: 24 * scale)
            context.fill(Path(ellipseIn: headRect), with: .color(Color(hex: 0xDDDDE6)))
            let neckRect = CGRect(x: cx - 5 * scale, y: 26 * scale, width: 10 * scale, height: 10 * scale)
            context.fill(Path(roundedRect: neckRect, cornerRadius: 3), with: .color(Color(hex: 0xDDDDE6)))

            // Back torso silhouette
            var torso = Path()
            torso.move(to: pt(-24, 18))
            torso.addLine(to: pt(24, 18))
            torso.addLine(to: pt(19, 98))
            torso.addLine(to: pt(-19, 98))
            torso.closeSubpath()
            context.fill(torso, with: .color(Color(hex: 0xE8E8F0)))

            // Subtle spine line
            var spine = Path()
            spine.move(to: CGPoint(x: cx, y: 40 * scale))
            spine.addLine(to: CGPoint(x: cx, y: 102 * scale))
            context.stroke(spine, with: .color(.white.opacity(0.6)), style: StrokeStyle(lineWidth: 2 * scale, lineCap: .round))

            // Rear Shoulders
            for side in [-1.0, 1.0] {
                let sRect = CGRect(
                    x: cx + CGFloat(side) * 28 * scale - 9 * scale,
                    y: 34 * scale,
                    width: 18 * scale,
                    height: 18 * scale
                )
                context.fill(Path(ellipseIn: sRect), with: .color(colorFor(.shoulders)))
            }

            // Triceps (Back of upper arms — horseshoe emphasis!)
            for side in [-1.0, 1.0] {
                let tRect = CGRect(
                    x: cx + CGFloat(side) * 32 * scale - 7 * scale,
                    y: 50 * scale,
                    width: 14 * scale,
                    height: 27 * scale
                )
                context.fill(Path(roundedRect: tRect, cornerRadius: 6.5 * scale), with: .color(colorFor(.triceps)))
            }

            // Forearms
            for side in [-1.0, 1.0] {
                let fRect = CGRect(
                    x: cx + CGFloat(side) * 35 * scale - 5.5 * scale,
                    y: 79 * scale,
                    width: 11 * scale,
                    height: 27 * scale
                )
                context.fill(Path(roundedRect: fRect, cornerRadius: 5 * scale), with: .color(colorFor(.forearms)))
            }

            // Side Obliques visible from back edges
            for side in [-1.0, 1.0] {
                let oRect = CGRect(
                    x: cx + (side < 0 ? -18.5 : 13.5) * scale,
                    y: 72 * scale,
                    width: 5 * scale,
                    height: 24 * scale
                )
                context.fill(Path(roundedRect: oRect, cornerRadius: 2.5 * scale), with: .color(colorFor(.obliques)))
            }
        }
    }
}

/// Simple wrapping horizontal flow layout for Thai muscle tags.
struct FlowTagLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth && currentX > 0 {
                currentX = 0
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth.isFinite ? maxWidth : currentX, height: currentY + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > bounds.maxX && currentX > bounds.minX {
                currentX = bounds.minX
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: currentX, y: currentY), proposal: .unspecified)
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
