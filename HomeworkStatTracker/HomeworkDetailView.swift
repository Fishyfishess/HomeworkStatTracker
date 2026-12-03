//
//  HomeworkDetailView.swift
//  HomeworkStatTracker
//
//  Created by ALVIN WEI on 10/30/26.
//

import SwiftUI
import SwiftData

struct HomeworkDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @State var homework: Homework

    @State private var selectedRating: Int? = nil
    @State private var selectedDifficulty: Int? = nil
    @State private var thisTimeSpent = ""
    @State private var showSubmissionForm = false

    @State private var intPlsAlert = false
    @State private var plsEnterAllFields = false
    @State private var showDeleteConfirm = false
    @State private var didComplete = false

    private var subjectStyle: SubjectVisual {
        SubjectVisual.forName(homework.subject)
    }

    private var matchingSubject: Subject? {
        appData.shared.subject(named: homework.subject)
    }

    private var completedCountForType: Int {
        matchingSubject?.completedCount(for: homework.homeworkType) ?? 0
    }

    private var avgRating: Double {
        matchingSubject?.analyzeRating(homeworkType: homework.homeworkType) ?? 0
    }

    private var avgDifficulty: Double {
        matchingSubject?.analyzeDifficulty(homeworkType: homework.homeworkType) ?? 0
    }

    private var avgTimeSpent: Double {
        matchingSubject?.analyzeTimeSpent(homeworkType: homework.homeworkType) ?? 0
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                heroCard
                statsCard

                if showSubmissionForm {
                    submissionCard
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                } else {
                    actionButtons
                }
            }
            .padding()
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Assignment")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Image(systemName: "trash")
                }
                .accessibilityLabel("Delete Assignment")
            }
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
        }
        .alert("Invalid Time", isPresented: $intPlsAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please enter a valid whole number of minutes (0 or greater).")
        }
        .alert("Missing Details", isPresented: $plsEnterAllFields) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please select a rating, difficulty, and time spent before finishing.")
        }
        .confirmationDialog(
            "Remove this assignment from your to-do list?",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete Assignment", role: .destructive) {
                appData.shared.removeFromToDo(uid: homework.uid)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
        .sensoryFeedback(.success, trigger: didComplete)
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                SubjectBadge(subject: homework.subject, size: 50)

                VStack(alignment: .leading, spacing: 4) {
                    Text(subjectStyle.displayName)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(subjectStyle.color)

                    Text(homework.homeworkName)
                        .font(AppTheme.displayTitleFont(size: 24))
                        .foregroundStyle(.primary)
                }

                Spacer(minLength: 0)
            }

            Divider()

            HStack(spacing: 10) {
                TagPill(text: homework.homeworkType, color: subjectStyle.color, icon: "tag.fill")
                DueDateStatusBadge(dueDate: homework.dueDate)
                Spacer()
                Text(homework.dueDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .cardSurface()
    }

    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Type Insights")
                        .font(.headline)
                    Text("\(homework.homeworkType) in \(subjectStyle.displayName)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if completedCountForType > 0 {
                    TagPill(
                        text: "\(completedCountForType) logged",
                        color: .secondary,
                        icon: "chart.bar.fill"
                    )
                }
            }

            if completedCountForType == 0 {
                HStack(spacing: 12) {
                    Image(systemName: "chart.bar.xaxis")
                        .font(.title2)
                        .foregroundStyle(subjectStyle.color)
                        .frame(width: 40, height: 40)
                        .background(subjectStyle.color.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    Text("Not enough data yet. Averages for \(homework.homeworkType) will appear once you complete your first one.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.tertiarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            } else {
                HStack(spacing: 10) {
                    StatMetricTile(
                        title: "Avg Rating",
                        value: "\(avgRating.formatted(.number.precision(.fractionLength(1))))/5",
                        icon: "star.fill",
                        color: .amberAccent
                    )
                    StatMetricTile(
                        title: "Difficulty",
                        value: "\(avgDifficulty.formatted(.number.precision(.fractionLength(1))))/5",
                        icon: "gauge.with.needle.fill",
                        color: .orange
                    )
                    StatMetricTile(
                        title: "Avg Time",
                        value: "\(Int(avgTimeSpent.rounded()))m",
                        icon: "clock.fill",
                        color: .indigo
                    )
                }
            }
        }
        .cardSurface()
    }

    private var actionButtons: some View {
        VStack(spacing: 10) {
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                    showSubmissionForm = true
                }
            } label: {
                Label("Complete & Log Assignment", systemImage: "checkmark.circle.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(subjectStyle.color)
        }
    }

    private var submissionCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Log Completion")
                    .font(AppTheme.displayTitleFont(size: 20))
                Spacer()
                Button("Cancel") {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                        showSubmissionForm = false
                    }
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            }

            ScalePillSelector(
                title: "Your Rating",
                icon: "star.fill",
                accentColor: .amberAccent,
                labels: AppTheme.ratingLabels,
                selection: $selectedRating
            )

            Divider()

            ScalePillSelector(
                title: "Difficulty",
                icon: "gauge.with.needle.fill",
                accentColor: .orange,
                labels: AppTheme.difficultyLabels,
                selection: $selectedDifficulty
            )

            Divider()

            TimeSpentInputSection(minutesText: $thisTimeSpent, accentColor: subjectStyle.color)

            Button {
                submitHomework()
            } label: {
                Label("Finish & Save", systemImage: "checkmark.seal.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(subjectStyle.color)
        }
        .cardSurface()
    }

    private func submitHomework() {
        guard let rating = selectedRating,
              let difficulty = selectedDifficulty,
              !thisTimeSpent.trimmingCharacters(in: .whitespaces).isEmpty else {
            plsEnterAllFields = true
            return
        }

        guard let minutes = Int(thisTimeSpent.trimmingCharacters(in: .whitespaces)), minutes >= 0 else {
            intPlsAlert = true
            return
        }

        homework.homeworkRating = rating
        homework.homeworkDifficulty = difficulty
        homework.timeSpent = minutes

        appData.shared.addCompletedHomework(homework)
        appData.shared.removeFromToDo(uid: homework.uid)
        didComplete.toggle()
        dismiss()
    }
}

extension Color {
    static let amberAccent = Color(red: 0.90, green: 0.62, blue: 0.08)
}

#Preview {
    NavigationStack {
        HomeworkDetailView(
            homework: Homework(
                homeworkType: "Essay",
                homeworkName: "Rhetorical Analysis",
                homeworkRating: -1,
                homeworkDifficulty: -1,
                subject: "English",
                dueDate: .now,
                timeSpent: 0
            )
        )
    }
}
