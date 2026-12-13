import SwiftUI

struct PastelPill: View {
    let text: String
    var icon: String? = nil
    let tint: Color
    let ink: Color

    var body: some View {
        HStack(spacing: 5) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
            }
            Text(text)
                .font(AorFont.thaiBody(13.5, weight: .semibold))
                .lineLimit(1)
        }
        .foregroundStyle(ink)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Capsule().fill(tint))
    }
}

struct PrimaryCoralButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button {
            Haptic.medium()
            action()
        } label: {
            HStack(spacing: 9) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 17, weight: .bold))
                }
                Text(title)
                    .font(AorFont.thaiTitle(18, weight: .bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Capsule().fill(AorColor.coralAccent))
            .shadow(color: AorColor.coralAccent.opacity(0.28), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(ScalePressButtonStyle())
    }
}

struct SecondaryOutlineButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button {
            Haptic.light()
            action()
        } label: {
            HStack(spacing: 7) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                }
                Text(title)
                    .font(AorFont.thaiBody(16, weight: .semibold))
            }
            .foregroundStyle(AorColor.textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Capsule().fill(AorColor.cardSurface))
            .overlay(Capsule().strokeBorder(AorColor.borderCard, lineWidth: 1.25))
        }
        .buttonStyle(ScalePressButtonStyle())
    }
}

struct ScalePressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}
