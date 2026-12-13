import SwiftUI

enum MainTab: Hashable {
    case home
    case library
    case progress
}

struct ContentView: View {
    @Environment(WorkoutStore.self) private var store
    @State private var selectedTab: MainTab = .home
    @State private var activeProgram: WorkoutProgram? = nil
    @State private var inspectedProgram: WorkoutProgram? = nil
    @State private var inspectedExercise: Exercise? = nil

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(
                onSelectProgram: { program in
                    inspectedProgram = program
                },
                onStartProgramDirectly: { program in
                    activeProgram = program
                }
            )
            .tabItem {
                Label("เริ่มเล่น", systemImage: "flame.fill")
            }
            .tag(MainTab.home)

            ExerciseLibraryView(
                onSelectExercise: { exercise in
                    inspectedExercise = exercise
                }
            )
            .tabItem {
                Label("ท่าฝึก", systemImage: "figure.strengthtraining.traditional")
            }
            .tag(MainTab.library)

            ProgressViewTab(
                onQuickStart: {
                    activeProgram = WorkoutCatalog.quickWakeupProgram
                }
            )
            .tabItem {
                Label("สถิติ", systemImage: "chart.bar.fill")
            }
            .tag(MainTab.progress)
        }
        .tint(AorColor.coralAccent)
        .sheet(item: $inspectedProgram) { program in
            ProgramDetailSheet(
                program: program,
                onStart: {
                    inspectedProgram = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        activeProgram = program
                    }
                },
                onInspectExercise: { exercise in
                    inspectedProgram = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        inspectedExercise = exercise
                    }
                }
            )
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $inspectedExercise) { exercise in
            ExerciseDetailSheet(
                exercise: exercise,
                onPracticeSingle: {
                    inspectedExercise = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        activeProgram = WorkoutCatalog.singleExerciseProgram(for: exercise)
                    }
                }
            )
            .presentationDragIndicator(.visible)
        }
        .fullScreenCover(item: $activeProgram) { program in
            ActiveWorkoutView(program: program) {
                activeProgram = nil
            }
            .environment(store)
        }
    }
}
