//
//  addHomework.swift
//  HomeworkStatTracker
//
//  Created by ALVIN WEI on 10/27/26.
//

import SwiftUI
import SwiftData

struct addHomeworkView: View {
    @State private var selectedSubject = ""
    @State private var selectedHomeworkType = ""
    @State private var selectedDueDate = Date.now
    @State private var homeworkName = ""
    @State private var plsFillOutAllFields = false
    @State private var showSuccessBanner = false
    @State private var lastAddedName = ""
    @State private var addCount = 0

    private var activeTint: Color {
        selectedSubject.isEmpty ? AppTheme.accent : SubjectVisual.forName(selectedSubject).color
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Add New Homework")
                            .font(AppTheme.displayTitleFont(size: 30))
                        Text("Schedule an upcoming assignment on your to-do list.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    HomeworkBasicsCard(
                        homeworkName: $homeworkName,
                        selectedSubject: $selectedSubject,
                        selectedHomeworkType: $selectedHomeworkType,
                        selectedDueDate: $selectedDueDate
                    )

                    Button {
                        addHomework()
                    } label: {
                        Label("Add to To-Do List", systemImage: "plus.circle.fill")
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
                    SuccessBanner(message: "Added \"\(lastAddedName)\"")
                        .padding(.horizontal)
                        .padding(.top, 8)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .alert("Missing Information", isPresented: $plsFillOutAllFields) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Please enter an assignment name and choose a subject and homework type.")
            }
            .sensoryFeedback(.success, trigger: addCount)
        }
    }

    private func addHomework() {
        let trimmedName = homeworkName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, !selectedSubject.isEmpty, !selectedHomeworkType.isEmpty else {
            plsFillOutAllFields = true
            return
        }

        let item = Homework(
            homeworkType: selectedHomeworkType,
            homeworkName: trimmedName,
            homeworkRating: -1,
            homeworkDifficulty: -1,
            subject: selectedSubject,
            dueDate: selectedDueDate,
            timeSpent: 0
        )
        appData.shared.toDoList.append(item)

        lastAddedName = trimmedName
        selectedSubject = ""
        selectedHomeworkType = ""
        selectedDueDate = .now
        homeworkName = ""
        addCount += 1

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
    addHomeworkView()
}
