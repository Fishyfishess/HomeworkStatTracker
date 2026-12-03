//
//  ContentView.swift
//  HomeworkStatTracker
//
//  Created by ALVIN WEI on 10/26/26.
//

import SwiftUI
import SwiftData

@Observable
class appData {
    static var shared = appData()
    private init() {}

    var toDoList: [Homework] = []
    var subjects: [Subject] = [
        Subject(subject: "English"),
        Subject(subject: "Math"),
        Subject(subject: "Computer science"),
        Subject(subject: "Science"),
        Subject(subject: "Social science")
    ]
    var saved = false
    var showDailyQuote = true

    var totalCompletedCount: Int {
        subjects.reduce(0) { $0 + $1.homework.count }
    }

    var totalTimeSpentMinutes: Int {
        subjects.reduce(0) { $0 + $1.totalTimeSpent }
    }

    func subject(named name: String) -> Subject? {
        subjects.first { $0.subject.caseInsensitiveCompare(name) == .orderedSame }
    }

    func addCompletedHomework(_ item: Homework) {
        if let targetSubject = subject(named: item.subject) {
            targetSubject.homework.append(item)
        }
    }

    func removeFromToDo(uid: UUID) {
        toDoList.removeAll { $0.uid == uid }
    }

    func formattedDuration(minutes: Int) -> String {
        if minutes < 60 {
            return "\(minutes)m"
        }
        let hours = minutes / 60
        let remaining = minutes % 60
        return remaining == 0 ? "\(hours)h" : "\(hours)h \(remaining)m"
    }

    func loadSampleData() {
        let calendar = Calendar.current
        let today = Date.now

        if toDoList.isEmpty {
            toDoList = [
                Homework(
                    homeworkType: "Essay",
                    homeworkName: "Rhetorical Analysis Draft",
                    homeworkRating: -1,
                    homeworkDifficulty: -1,
                    subject: "English",
                    dueDate: calendar.date(byAdding: .day, value: 0, to: today) ?? today,
                    timeSpent: 0
                ),
                Homework(
                    homeworkType: "Webassign",
                    homeworkName: "Calculus Chain Rule Set",
                    homeworkRating: -1,
                    homeworkDifficulty: -1,
                    subject: "Math",
                    dueDate: calendar.date(byAdding: .day, value: 1, to: today) ?? today,
                    timeSpent: 0
                ),
                Homework(
                    homeworkType: "kill the bugs",
                    homeworkName: "Linked List Debugging Lab",
                    homeworkRating: -1,
                    homeworkDifficulty: -1,
                    subject: "Computer science",
                    dueDate: calendar.date(byAdding: .day, value: 3, to: today) ?? today,
                    timeSpent: 0
                )
            ]
        }

        if totalCompletedCount == 0 {
            let samples = [
                Homework(
                    homeworkType: "Essay",
                    homeworkName: "Poetry Reflection",
                    homeworkRating: 4,
                    homeworkDifficulty: 3,
                    subject: "English",
                    dueDate: calendar.date(byAdding: .day, value: -3, to: today) ?? today,
                    timeSpent: 50
                ),
                Homework(
                    homeworkType: "Webassign",
                    homeworkName: "Limits & Continuity",
                    homeworkRating: 3,
                    homeworkDifficulty: 4,
                    subject: "Math",
                    dueDate: calendar.date(byAdding: .day, value: -2, to: today) ?? today,
                    timeSpent: 40
                ),
                Homework(
                    homeworkType: "Worksheet",
                    homeworkName: "Stoichiometry Practice",
                    homeworkRating: 4,
                    homeworkDifficulty: 3,
                    subject: "Science",
                    dueDate: calendar.date(byAdding: .day, value: -4, to: today) ?? today,
                    timeSpent: 35
                ),
                Homework(
                    homeworkType: "Reading",
                    homeworkName: "Chapter 7 Primary Sources",
                    homeworkRating: 5,
                    homeworkDifficulty: 2,
                    subject: "Social science",
                    dueDate: calendar.date(byAdding: .day, value: -1, to: today) ?? today,
                    timeSpent: 25
                )
            ]
            for sample in samples {
                addCompletedHomework(sample)
            }
        }
    }

    func clearAllData() {
        toDoList.removeAll()
        for subject in subjects {
            subject.homework.removeAll()
        }
    }
}

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Home", systemImage: "house.fill", value: 0) {
                HomeTabView(selectedTab: $selectedTab)
            }

            Tab("Add", systemImage: "plus.circle.fill", value: 1) {
                addHomeworkView()
            }

            Tab("Upload", systemImage: "arrow.up.doc.fill", value: 2) {
                uploadHomeworkView()
            }

            Tab("Settings", systemImage: "gearshape.fill", value: 3) {
                settingsView()
            }
        }
        .tint(AppTheme.accent)
    }
}

private struct HomeTabView: View {
    @Binding var selectedTab: Int
    @State private var selectedSubjectFilter: String? = nil
    @State private var quoteIndex = 0

    private let dailyQuotes: [String] = [
        "Small, steady sessions beat last-minute cramming.",
        "Focus on progress, not perfection.",
        "Every completed task builds momentum.",
        "Track your effort today to plan smarter tomorrow.",
        "Start with the hardest ten minutes first."
    ]

    private var data: appData { appData.shared }

    private var sortedHomework: [Homework] {
        let base = data.toDoList.sorted { $0.dueDate < $1.dueDate }
        guard let filter = selectedSubjectFilter else { return base }
        return base.filter { $0.subject == filter }
    }

    private var activeSubjectsInToDo: [String] {
        let present = Set(data.toDoList.map(\.subject))
        return SubjectVisual.all.map(\.name).filter { present.contains($0) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    headerCard
                        .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }

                if activeSubjectsInToDo.count > 1 {
                    Section {
                        subjectFilterStrip
                            .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 4, trailing: 0))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                }

                if sortedHomework.isEmpty {
                    Section {
                        emptyStateCard
                            .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                } else {
                    Section {
                        ForEach(sortedHomework, id: \.uid) { homework in
                            NavigationLink {
                                HomeworkDetailView(homework: homework)
                            } label: {
                                HomeworkRowCard(homework: homework)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    withAnimation {
                                        data.removeFromToDo(uid: homework.uid)
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    } header: {
                        HStack {
                            Text("Pending Assignments")
                                .font(.footnote.weight(.semibold))
                            Spacer()
                            Text("\(sortedHomework.count)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AppTheme.accent)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: .now) ?? 0
                quoteIndex = dayOfYear % dailyQuotes.count
            }
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()).uppercased())
                    .font(.caption.weight(.semibold))
                    .tracking(0.8)
                    .foregroundStyle(AppTheme.accent)

                Text("Today's Homework")
                    .font(AppTheme.displayTitleFont(size: 32))
                    .foregroundStyle(.primary)
            }

            if data.showDailyQuote {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        quoteIndex = (quoteIndex + 1) % dailyQuotes.count
                    }
                } label: {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "quote.opening")
                            .font(.caption)
                            .foregroundStyle(AppTheme.accent)
                            .padding(.top, 2)
                        Text(dailyQuotes[quoteIndex])
                            .font(AppTheme.subtitleSerifFont(size: 15))
                            .italic()
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .padding(12)
                    .background(AppTheme.accent.opacity(0.07))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 10) {
                StatMetricTile(
                    title: "To Do",
                    value: "\(data.toDoList.count)",
                    icon: "checklist",
                    color: .indigo
                )
                StatMetricTile(
                    title: "Completed",
                    value: "\(data.totalCompletedCount)",
                    icon: "checkmark.seal.fill",
                    color: .green
                )
                StatMetricTile(
                    title: "Logged",
                    value: data.formattedDuration(minutes: data.totalTimeSpentMinutes),
                    icon: "clock.fill",
                    color: .orange
                )
            }
        }
        .cardSurface(padding: 16)
    }

    private var subjectFilterStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(title: "All", color: AppTheme.accent, isSelected: selectedSubjectFilter == nil) {
                    selectedSubjectFilter = nil
                }

                ForEach(activeSubjectsInToDo, id: \.self) { subjectName in
                    let style = SubjectVisual.forName(subjectName)
                    filterChip(
                        title: style.displayName,
                        color: style.color,
                        isSelected: selectedSubjectFilter == subjectName
                    ) {
                        selectedSubjectFilter = (selectedSubjectFilter == subjectName) ? nil : subjectName
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private func filterChip(title: String, color: Color, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.snappy(duration: 0.2)) {
                action()
            }
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(isSelected ? color : Color(.secondarySystemGroupedBackground))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(isSelected ? color : Color.primary.opacity(0.08), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private var emptyStateCard: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(AppTheme.accent.opacity(0.12))
                    .frame(width: 72, height: 72)
                Image(systemName: "books.vertical.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(AppTheme.accent)
            }

            VStack(spacing: 6) {
                Text(selectedSubjectFilter == nil ? "All Caught Up" : "No Homework in Filter")
                    .font(AppTheme.displayTitleFont(size: 22))
                Text(
                    selectedSubjectFilter == nil
                    ? "Your to-do list is clear. Add an upcoming assignment or log past homework to track your stats."
                    : "No pending assignments match the selected subject."
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            }

            if selectedSubjectFilter == nil {
                HStack(spacing: 10) {
                    Button {
                        selectedTab = 1
                    } label: {
                        Label("Add Homework", systemImage: "plus")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        selectedTab = 2
                    } label: {
                        Label("Upload Past", systemImage: "square.and.arrow.up")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.bordered)
                }
            } else {
                Button("Show All Subjects") {
                    withAnimation {
                        selectedSubjectFilter = nil
                    }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(.vertical, 24)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .cardSurface(padding: 16)
    }
}

private struct HomeworkRowCard: View {
    let homework: Homework

    private var style: SubjectVisual {
        SubjectVisual.forName(homework.subject)
    }

    var body: some View {
        HStack(spacing: 12) {
            SubjectBadge(subject: homework.subject, size: 42)

            VStack(alignment: .leading, spacing: 5) {
                Text(homework.homeworkName)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(style.displayName)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                    TagPill(text: homework.homeworkType, color: style.color)
                }
            }

            Spacer(minLength: 6)

            DueDateStatusBadge(dueDate: homework.dueDate)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
}
