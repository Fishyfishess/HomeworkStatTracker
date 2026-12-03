//
//  uploadHomework.swift
//  HomeworkStatTracker
//
//  Created by ALVIN WEI on 10/27/26.
//

import SwiftUI
import SwiftData

struct uploadHomeworkView: View {
    @State private var selectedSubject = ""
    @State private var selectedHomeworkType = ""
    @State private var selectedDueDate = Date.now
    @State private var homeworkName = ""
    @State private var selectedDifficulty: Int? = nil
    @State private var selectedRating: Int? = nil
    @State private var selectedTimeSpent = ""

    @State private var intPlsAlert = false
    @State private var plsEnterAllFields = false
    @State private var showSuccessBanner = false
    @State private var lastUploadedName = ""
    @State private var uploadCount = 0

    private var activeTint: Color {
        selectedSubject.isEmpty ? AppTheme.accent : SubjectVisual.forName(selectedSubject).color
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Upload Past Homework")
                            .font(AppTheme.displayTitleFont(size: 30))
                        Text("Log previously completed assignments to improve your subject averages.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    HomeworkBasicsCard(
                        homeworkName: $homeworkName,
                        selectedSubject: $selectedSubject,
                        selectedHomeworkType: $selectedHomeworkType,
                        selectedDueDate: $selectedDueDate
                    )

                    VStack(alignment: .leading, spacing: 18) {
                        ScalePillSelector(
                            title: "Personal Difficulty",
                            icon: "gauge.with.needle.fill",
                            accentColor: .orange,
                            labels: AppTheme.difficultyLabels,
                            selection: $selectedDifficulty
                        )

                        Divider()

                        ScalePillSelector(
                            title: "Homework Rating",
                            icon: "star.fill",
                            accentColor: .amberAccent,
                            labels: AppTheme.ratingLabels,
                            selection: $selectedRating
                        )

                        Divider()

                        TimeSpentInputSection(minutesText: $selectedTimeSpent, accentColor: activeTint)
                    }
                    .cardSurface()

                    Button {
                        uploadHomework()
                    } label: {
                        Label("Upload Homework", systemImage: "square.and.arrow.up.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(activeTint)
                }
                .padding()
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .overlay(alignment: .top) {
                if showSuccessBanner {
                    SuccessBanner(message: "Uploaded \"\(lastUploadedName)\"")
                        .padding(.horizontal)
                        .padding(.top, 8)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .alert("Invalid Time", isPresented: $intPlsAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Please enter a valid whole number of minutes (0 or greater).")
            }
            .alert("Missing Information", isPresented: $plsEnterAllFields) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Please complete every field before uploading.")
            }
            .sensoryFeedback(.success, trigger: uploadCount)
        }
    }

    private func uploadHomework() {
        let trimmedName = homeworkName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedTime = selectedTimeSpent.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty,
              !selectedSubject.isEmpty,
              !selectedHomeworkType.isEmpty,
              let difficulty = selectedDifficulty,
              let rating = selectedRating,
              !trimmedTime.isEmpty else {
            plsEnterAllFields = true
            return
        }

        guard let minutes = Int(trimmedTime), minutes >= 0 else {
            intPlsAlert = true
            return
        }

        let item = Homework(
            homeworkType: selectedHomeworkType,
            homeworkName: trimmedName,
            homeworkRating: rating,
            homeworkDifficulty: difficulty,
            subject: selectedSubject,
            dueDate: selectedDueDate,
            timeSpent: minutes
        )
        appData.shared.addCompletedHomework(item)

        lastUploadedName = trimmedName
        selectedSubject = ""
        selectedHomeworkType = ""
        selectedDueDate = .now
        homeworkName = ""
        selectedDifficulty = nil
        selectedRating = nil
        selectedTimeSpent = ""
        uploadCount += 1

        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            showSuccessBanner = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            withAnimation(.easeOut(duration: 0.25)) {
                showSuccessBanner = false
            }
        }
    }
}

#Preview {
    uploadHomeworkView()
}
