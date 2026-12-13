import SwiftUI

struct ProgressViewTab: View {
    @Environment(WorkoutStore.self) private var store

    let onQuickStart: () -> Void

    private static let thaiDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "th_TH")
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("สถิติและความคืบหน้า")
                            .font(AorFont.thaiTitle(27, weight: .bold))
                            .foregroundStyle(AorColor.textPrimary)
                        Text("ฝึกสม่ำเสมอวันละ 10 นาที เห็นผลชัดใน 4 สัปดาห์")
                            .font(AorFont.thaiBody(15.5, weight: .regular))
                            .foregroundStyle(AorColor.textSecondary)
                    }

                    // Main KPI Tiles
                    HStack(spacing: 10) {
                        kpiTile(
                            value: "\(store.currentStreakDays)",
                            unit: "วันติดกัน",
                            icon: "flame.fill",
                            tint: AorColor.coralSoft,
                            ink: AorColor.coralAccentDark
                        )
                        kpiTile(
                            value: "\(store.totalSessions)",
                            unit: "ครั้งทั้งหมด",
                            icon: "checkmark.seal.fill",
                            tint: AorColor.mintTint,
                            ink: AorColor.mintInk
                        )
                        kpiTile(
                            value: "\(store.totalMinutes)",
                            unit: "นาทีรวม",
                            icon: "clock.fill",
                            tint: AorColor.skyTint,
                            ink: AorColor.skyInk
                        )
                    }

                    // 7-day calendar streak card
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("ความสม่ำเสมอ 7 วันล่าสุด")
                                .font(AorFont.thaiTitle(18, weight: .bold))
                                .foregroundStyle(AorColor.textPrimary)
                            Spacer()
                            if store.didWorkoutToday {
                                PastelPill(text: "วันนี้ครบแล้ว", tint: AorColor.mintTint, ink: AorColor.mintInk)
                            }
                        }

                        HStack(spacing: 8) {
                            ForEach(store.lastSevenDaysStatus, id: \.date) { day in
                                VStack(spacing: 6) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(day.completed ? AorColor.coralAccent : (day.isToday ? AorColor.coralSoft : AorColor.subtleSurface))
                                            .frame(height: 44)
                                        if day.completed {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 16, weight: .bold))
                                                .foregroundStyle(.white)
                                        } else {
                                            Text(day.isToday ? "•" : "")
                                                .font(.system(size: 20, weight: .bold))
                                                .foregroundStyle(AorColor.coralAccent)
                                        }
                                    }

                                    Text(day.label)
                                        .font(AorFont.thaiBody(13.5, weight: day.isToday ? .bold : .medium))
                                        .foregroundStyle(day.isToday ? AorColor.coralAccentDark : AorColor.textSecondary)
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                    .padding(18)
                    .aorCard(radius: 18, borderColor: AorColor.borderSubtle, lineWidth: 1)

                    // Arms vs Abs Muscle Balance Card
                    muscleBalanceCard

                    // Recent Sessions History
                    VStack(alignment: .leading, spacing: 12) {
                        Text("ประวัติการฝึก")
                            .font(AorFont.thaiTitle(20, weight: .bold))
                            .foregroundStyle(AorColor.textPrimary)

                        if store.history.isEmpty {
                            emptyHistoryCard
                        } else {
                            VStack(spacing: 12) {
                                ForEach(store.history) { record in
                                    historyRow(record)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 96)
            }
            .background(AorColor.canvasBackground.ignoresSafeArea())
            .navigationBarHidden(true)
        }
    }

    private func kpiTile(value: String, unit: String, icon: String, tint: Color, ink: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(ink)
                .frame(width: 34, height: 34)
                .background(Circle().fill(tint))

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(AorFont.numeric(28, weight: .heavy))
                    .foregroundStyle(AorColor.textPrimary)
                Text(unit)
                    .font(AorFont.thaiBody(13.5, weight: .semibold))
                    .foregroundStyle(AorColor.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .aorCard(radius: 18, borderColor: AorColor.borderSubtle, lineWidth: 1)
    }

    private var muscleBalanceCard: some View {
        let arms = store.totalArmsExercises
        let abs = store.totalAbsExercises
        let total = max(1, arms + abs)
        let armsRatio = Double(arms) / Double(total)

        return VStack(alignment: .leading, spacing: 12) {
            Text("สัดส่วนการฝึก แขน vs หน้าท้อง")
                .font(AorFont.thaiTitle(18, weight: .bold))
                .foregroundStyle(AorColor.textPrimary)

            GeometryReader { geo in
                HStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(AorColor.peachTint)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .strokeBorder(AorColor.peachInk.opacity(0.25), lineWidth: 1)
                        )
                        .frame(width: arms + abs == 0 ? geo.size.width * 0.49 : max(14, geo.size.width * armsRatio - 2))

                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(AorColor.skyTint)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .strokeBorder(AorColor.skyInk.opacity(0.25), lineWidth: 1)
                        )
                }
            }
            .frame(height: 18)

            HStack {
                HStack(spacing: 6) {
                    Circle().fill(AorColor.peachInk).frame(width: 9, height: 9)
                    Text("แขน: \(arms) ท่า")
                        .font(AorFont.thaiBody(14.5, weight: .semibold))
                        .foregroundStyle(AorColor.peachInk)
                }

                Spacer()

                HStack(spacing: 6) {
                    Circle().fill(AorColor.skyInk).frame(width: 9, height: 9)
                    Text("หน้าท้อง: \(abs) ท่า")
                        .font(AorFont.thaiBody(14.5, weight: .semibold))
                        .foregroundStyle(AorColor.skyInk)
                }
            }
        }
        .padding(18)
        .aorCard(radius: 18, borderColor: AorColor.borderSubtle, lineWidth: 1)
    }

    private var emptyHistoryCard: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(AorColor.coralSoft)
                    .frame(width: 64, height: 64)
                Image(systemName: "figure.strengthtraining.functional")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(AorColor.coralAccent)
            }

            VStack(spacing: 6) {
                Text("ยังไม่มีประวัติการฝึก")
                    .font(AorFont.thaiTitle(19, weight: .bold))
                    .foregroundStyle(AorColor.textPrimary)
                Text("เริ่มเซ็ตแรกแค่ 5 นาทีวันนี้ เพื่อบันทึกสถิติแรกของคุณ!")
                    .font(AorFont.thaiBody(15, weight: .regular))
                    .foregroundStyle(AorColor.textSecondary)
                    .multilineTextAlignment(.center)
                    .thaiLineSpacing(4)
            }

            PrimaryCoralButton(title: "เริ่มปลุกกล้าม 5 นาทีเลย", icon: "play.fill") {
                onQuickStart()
            }
            .padding(.top, 4)
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .aorCard(radius: 20, borderColor: AorColor.borderSubtle, lineWidth: 1)
    }

    private func historyRow(_ record: WorkoutSessionRecord) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(AorColor.mintTint)
                    .frame(width: 48, height: 48)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(AorColor.mintInk)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(record.programTitleThai)
                    .font(AorFont.thaiTitle(16.5, weight: .bold))
                    .foregroundStyle(AorColor.textPrimary)
                    .lineLimit(1)
                Text(Self.thaiDateFormatter.string(from: record.date))
                    .font(AorFont.thaiBody(13.5, weight: .medium))
                    .foregroundStyle(AorColor.textSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("\(record.durationMinutes) นาที")
                    .font(AorFont.thaiBody(15.5, weight: .bold))
                    .foregroundStyle(AorColor.coralAccent)
                Text("\(record.exercisesCompleted) ท่า")
                    .font(AorFont.thaiBody(13.5, weight: .medium))
                    .foregroundStyle(AorColor.textTertiary)
            }
        }
        .padding(14)
        .aorCard(radius: 16, borderColor: AorColor.borderSubtle, lineWidth: 1)
    }
}
