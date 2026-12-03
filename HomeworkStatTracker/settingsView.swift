//
//  settingsView.swift
//  HomeworkStatTracker
//
//  Created by Alvin Wei on 11/18/26.
//

import SwiftUI

struct settingsView: View {
    @State private var showClearConfirm = false
    @State private var showSampleLoadedBanner = false

    private var data: appData { appData.shared }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 10) {
                        StatMetricTile(
                            title: "Completed",
                            value: "\(data.totalCompletedCount)",
                            icon: "checkmark.seal.fill",
                            color: .green
                        )
                        StatMetricTile(
                            title: "Pending",
                            value: "\(data.toDoList.count)",
                            icon: "checklist",
                            color: .indigo
                        )
                        StatMetricTile(
                            title: "Study Time",
                            value: data.formattedDuration(minutes: data.totalTimeSpentMinutes),
                            icon: "clock.fill",
                            color: .orange
                        )
                    }
                    .listRowInsets(EdgeInsets(top: 10, leading: 0, bottom: 10, trailing: 0))
                    .listRowBackground(Color.clear)
                }

                Section("History & Insights") {
                    NavigationLink {
                        PastSubjectsListView()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "clock.arrow.circlepath")
                                .font(.title3)
                                .foregroundStyle(AppTheme.accent)
                                .frame(width: 34, height: 34)
                                .background(AppTheme.accent.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text("View Past Entries")
                                    .font(.body.weight(.semibold))
                                Text("Browse completed assignments by subject")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text("\(data.totalCompletedCount)")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                }

                Section("Subject Breakdown") {
                    ForEach(data.subjects, id: \.subject) { subject in
                        let style = SubjectVisual.forName(subject.subject)
                        NavigationLink {
                            SubjectEntriesView(subject: subject)
                        } label: {
                            HStack(spacing: 12) {
                                SubjectBadge(subject: subject.subject, size: 36)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(style.displayName)
                                        .font(.subheadline.weight(.semibold))
                                    if subject.homework.isEmpty {
                                        Text("No entries logged")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    } else {
                                        Text("\(subject.homework.count) logged • \(data.formattedDuration(minutes: subject.totalTimeSpent))")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }

                                Spacer()

                                if subject.homework.count > 0 {
                                    TagPill(
                                        text: "\(subject.overallAverageRating.formatted(.number.precision(.fractionLength(1)))) ★",
                                        color: .amberAccent
                                    )
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }

                Section("Preferences") {
                    Toggle(
                        "Show Daily Quote on Home",
                        systemImage: "quote.bubble.fill",
                        isOn: Binding(
                            get: { data.showDailyQuote },
                            set: { data.showDailyQuote = $0 }
                        )
                    )
                }

                Section("Demo & Data") {
                    Button {
                        withAnimation {
                            data.loadSampleData()
                            showSampleLoadedBanner = true
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            withAnimation {
                                showSampleLoadedBanner = false
                            }
                        }
                    } label: {
                        Label("Load Sample Assignments", systemImage: "sparkles")
                    }

                    Button(role: .destructive) {
                        showClearConfirm = true
                    } label: {
                        Label("Clear All Data", systemImage: "trash")
                    }
                    .disabled(data.toDoList.isEmpty && data.totalCompletedCount == 0)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Settings")
            .overlay(alignment: .top) {
                if showSampleLoadedBanner {
                    SuccessBanner(message: "Sample data loaded")
                        .padding(.horizontal)
                        .padding(.top, 8)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .confirmationDialog(
                "Clear all pending and completed homework?",
                isPresented: $showClearConfirm,
                titleVisibility: .visible
            ) {
                Button("Clear Everything", role: .destructive) {
                    withAnimation {
                        data.clearAllData()
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }
}

private struct PastSubjectsListView: View {
    private var subjects: [Subject] { appData.shared.subjects }

    var body: some View {
        List {
            ForEach(subjects, id: \.subject) { subject in
                let style = SubjectVisual.forName(subject.subject)
                NavigationLink {
                    SubjectEntriesView(subject: subject)
                } label: {
                    HStack(spacing: 12) {
                        SubjectBadge(subject: subject.subject, size: 40)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(style.displayName)
                                .font(.headline)
                            Text("\(subject.homework.count) completed assignment\(subject.homework.count == 1 ? "" : "s")")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        if subject.totalTimeSpent > 0 {
                            TagPill(
                                text: appData.shared.formattedDuration(minutes: subject.totalTimeSpent),
                                color: style.color,
                                icon: "clock.fill"
                            )
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Past Entries")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct SubjectEntriesView: View {
    let subject: Subject

    private var style: SubjectVisual {
        SubjectVisual.forName(subject.subject)
    }

    private var sortedEntries: [Homework] {
        subject.homework.sorted { $0.dueDate > $1.dueDate }
    }

    var body: some View {
        Group {
            if sortedEntries.isEmpty {
                ContentUnavailableView(
                    "No \(style.displayName) Entries",
                    systemImage: style.icon,
                    description: Text("Completed or uploaded \(style.displayName.lowercased()) assignments will appear here.")
                )
            } else {
                List {
                    ForEach(sortedEntries, id: \.uid) { homework in
                        NavigationLink {
                            PastHomeworkDetailView(homework: homework)
                        } label: {
                            HStack(spacing: 12) {
                                SubjectBadge(subject: homework.subject, size: 38)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(homework.homeworkName)
                                        .font(.headline)
                                        .lineLimit(1)

                                    HStack(spacing: 6) {
                                        TagPill(text: homework.homeworkType, color: style.color)
                                        Text(homework.dueDate.formatted(date: .abbreviated, time: .omitted))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 3) {
                                    Text("\(homework.homeworkRating) ★")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(Color.amberAccent)
                                    Text("\(homework.timeSpent)m")
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                withAnimation {
                                    subject.homework.removeAll { $0.uid == homework.uid }
                                }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle(style.displayName)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct PastHomeworkDetailView: View {
    let homework: Homework

    private var style: SubjectVisual {
        SubjectVisual.forName(homework.subject)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 12) {
                        SubjectBadge(subject: homework.subject, size: 50)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(style.displayName)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(style.color)
                            Text(homework.homeworkName)
                                .font(AppTheme.displayTitleFont(size: 24))
                        }

                        Spacer(minLength: 0)
                    }

                    Divider()

                    HStack {
                        TagPill(text: homework.homeworkType, color: style.color, icon: "tag.fill")
                        Spacer()
                        Label(
                            homework.dueDate.formatted(date: .abbreviated, time: .omitted),
                            systemImage: "calendar"
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                }
                .cardSurface()

                VStack(alignment: .leading, spacing: 12) {
                    Text("Recorded Stats")
                        .font(.headline)

                    HStack(spacing: 10) {
                        StatMetricTile(
                            title: "Rating",
                            value: "\(homework.homeworkRating)/5",
                            subtitle: AppTheme.ratingLabels[homework.homeworkRating],
                            icon: "star.fill",
                            color: .amberAccent
                        )
                        StatMetricTile(
                            title: "Difficulty",
                            value: "\(homework.homeworkDifficulty)/5",
                            subtitle: AppTheme.difficultyLabels[homework.homeworkDifficulty],
                            icon: "gauge.with.needle.fill",
                            color: .orange
                        )
                        StatMetricTile(
                            title: "Time Spent",
                            value: "\(homework.timeSpent)m",
                            subtitle: "minutes",
                            icon: "clock.fill",
                            color: .indigo
                        )
                    }
                }
                .cardSurface()
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Entry Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    settingsView()
}
