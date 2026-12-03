//
//  ThemeAndComponents.swift
//  HomeworkStatTracker
//
//  Shared design tokens, subject styling, and reusable UI components.
//

import SwiftUI

enum AppTheme {
    static let accent = Color.indigo
    static let cardCornerRadius: CGFloat = 18
    static let controlCornerRadius: CGFloat = 14

    static let ratingLabels: [Int: String] = [
        1: "Disliked",
        2: "Meh",
        3: "Okay",
        4: "Good",
        5: "Loved It"
    ]

    static let difficultyLabels: [Int: String] = [
        1: "Very Easy",
        2: "Easy",
        3: "Moderate",
        4: "Hard",
        5: "Very Hard"
    ]

    static func displayTitleFont(size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .serif)
    }

    static func subtitleSerifFont(size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .serif)
    }
}

struct SubjectVisual {
    let name: String
    let displayName: String
    let icon: String
    let color: Color
    let defaultTypes: [String]

    static let all: [SubjectVisual] = [
        SubjectVisual(
            name: "English",
            displayName: "English",
            icon: "book.closed.fill",
            color: .indigo,
            defaultTypes: ["Essay", "Reading", "Worksheet", "Presentation", "Project"]
        ),
        SubjectVisual(
            name: "Math",
            displayName: "Math",
            icon: "function",
            color: .blue,
            defaultTypes: ["Webassign", "Worksheet", "Problem Set", "Quiz Prep", "Project"]
        ),
        SubjectVisual(
            name: "Science",
            displayName: "Science",
            icon: "flask.fill",
            color: .green,
            defaultTypes: ["Worksheet", "Lab Report", "Reading", "Quiz Prep", "Project"]
        ),
        SubjectVisual(
            name: "Social science",
            displayName: "Social Science",
            icon: "globe.americas.fill",
            color: .orange,
            defaultTypes: ["Reading", "Essay", "Worksheet", "Research", "Presentation"]
        ),
        SubjectVisual(
            name: "Computer science",
            displayName: "Computer Science",
            icon: "chevron.left.forwardslash.chevron.right",
            color: .teal,
            defaultTypes: ["kill the bugs", "Coding Lab", "Project", "Reading", "Quiz Prep"]
        )
    ]

    static func forName(_ name: String) -> SubjectVisual {
        all.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }
            ?? SubjectVisual(
                name: name,
                displayName: name,
                icon: "folder.fill",
                color: .gray,
                defaultTypes: []
            )
    }
}

struct CardSurfaceModifier: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
            )
    }
}

extension View {
    func cardSurface(padding: CGFloat = 16) -> some View {
        modifier(CardSurfaceModifier(padding: padding))
    }
}

struct SubjectBadge: View {
    let subject: String
    var size: CGFloat = 40

    private var style: SubjectVisual {
        SubjectVisual.forName(subject)
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
                .fill(style.color.opacity(0.14))
                .frame(width: size, height: size)
            Image(systemName: style.icon)
                .font(.system(size: size * 0.44, weight: .semibold))
                .foregroundStyle(style.color)
        }
    }
}

struct TagPill: View {
    let text: String
    var color: Color = .secondary
    var icon: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let icon {
                Image(systemName: icon)
                    .font(.caption2.weight(.semibold))
            }
            Text(text)
                .font(.caption.weight(.medium))
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(color.opacity(0.12))
        .foregroundStyle(color)
        .clipShape(Capsule())
    }
}

struct DueDateStatusBadge: View {
    let dueDate: Date

    private var status: (label: String, color: Color, icon: String) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let target = calendar.startOfDay(for: dueDate)
        let days = calendar.dateComponents([.day], from: today, to: target).day ?? 0

        if days < 0 {
            return ("Overdue", .red, "exclamationmark.circle.fill")
        } else if days == 0 {
            return ("Due Today", .orange, "clock.badge.exclamationmark.fill")
        } else if days == 1 {
            return ("Tomorrow", .yellow.opacity(0.9), "calendar.badge.clock")
        } else if days <= 3 {
            return ("In \(days) days", .blue, "calendar")
        } else {
            return (dueDate.formatted(date: .abbreviated, time: .omitted), .secondary, "calendar")
        }
    }

    var body: some View {
        let info = status
        HStack(spacing: 4) {
            Image(systemName: info.icon)
                .font(.caption2.weight(.semibold))
            Text(info.label)
                .font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(info.color.opacity(0.14))
        .foregroundStyle(info.color == .yellow.opacity(0.9) ? Color.orange : info.color)
        .clipShape(Capsule())
    }
}

struct StatMetricTile: View {
    let title: String
    let value: String
    let subtitle: String?
    let icon: String
    let color: Color

    init(title: String, value: String, subtitle: String? = nil, icon: String, color: Color) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.icon = icon
        self.color = color
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(color)
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Text(value)
                .font(.system(.title3, design: .rounded, weight: .bold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            if let subtitle {
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct SubjectChipSelector: View {
    @Binding var selectedSubject: String
    var onSelect: ((SubjectVisual) -> Void)? = nil

    private let columns = [
        GridItem(.adaptive(minimum: 145), spacing: 10)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(SubjectVisual.all, id: \.name) { item in
                let isSelected = selectedSubject == item.name
                Button {
                    withAnimation(.snappy(duration: 0.2)) {
                        selectedSubject = item.name
                        onSelect?(item)
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: item.icon)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(isSelected ? .white : item.color)
                            .frame(width: 28, height: 28)
                            .background(isSelected ? Color.white.opacity(0.22) : item.color.opacity(0.14))
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                        Text(item.displayName)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(isSelected ? .white : .primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)

                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(isSelected ? item.color : Color(.tertiarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(isSelected ? item.color : Color.primary.opacity(0.06), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .sensoryFeedback(.selection, trigger: selectedSubject)
    }
}

struct ScalePillSelector: View {
    let title: String
    let icon: String
    let accentColor: Color
    let labels: [Int: String]
    @Binding var selection: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(title, systemImage: icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Spacer()
                if let selection, let caption = labels[selection] {
                    Text(caption)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(accentColor)
                } else {
                    Text("Select 1–5")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 8) {
                ForEach(1...5, id: \.self) { value in
                    let isSelected = selection == value
                    Button {
                        withAnimation(.snappy(duration: 0.18)) {
                            selection = value
                        }
                    } label: {
                        Text("\(value)")
                            .font(.system(.callout, design: .rounded, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(isSelected ? accentColor : Color(.tertiarySystemGroupedBackground))
                            .foregroundStyle(isSelected ? .white : .primary)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}

struct TimeSpentInputSection: View {
    @Binding var minutesText: String
    var accentColor: Color = AppTheme.accent
    private let presets = [15, 30, 45, 60, 90]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Time Spent", systemImage: "clock.fill")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text("minutes")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 10) {
                TextField("e.g. 45", text: $minutesText)
                    .keyboardType(.numberPad)
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Color(.tertiarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                if !minutesText.isEmpty {
                    Button {
                        minutesText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 8) {
                ForEach(presets, id: \.self) { mins in
                    let isSelected = Int(minutesText) == mins
                    Button {
                        withAnimation(.snappy(duration: 0.15)) {
                            minutesText = "\(mins)"
                        }
                    } label: {
                        Text("\(mins)m")
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(isSelected ? accentColor.opacity(0.16) : Color(.tertiarySystemGroupedBackground))
                            .foregroundStyle(isSelected ? accentColor : .secondary)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .strokeBorder(isSelected ? accentColor.opacity(0.5) : Color.clear, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct SuccessBanner: View {
    let message: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title3)
                .foregroundStyle(.green)
            Text(message)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.green.opacity(0.3), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
    }
}

struct HomeworkBasicsCard: View {
    @Binding var homeworkName: String
    @Binding var selectedSubject: String
    @Binding var selectedHomeworkType: String
    @Binding var selectedDueDate: Date

    private var currentSubjectStyle: SubjectVisual? {
        guard !selectedSubject.isEmpty else { return nil }
        return SubjectVisual.forName(selectedSubject)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Label("Assignment Name", systemImage: "pencil.line")
                    .font(.subheadline.weight(.semibold))
                TextField("e.g. Chapter 4 Essay", text: $homeworkName)
                    .submitLabel(.done)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Color(.tertiarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                Label("Subject", systemImage: "books.vertical.fill")
                    .font(.subheadline.weight(.semibold))

                SubjectChipSelector(selectedSubject: $selectedSubject) { style in
                    selectedHomeworkType = style.defaultTypes.first ?? ""
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Label("Homework Type", systemImage: "tag.fill")
                    .font(.subheadline.weight(.semibold))

                if let style = currentSubjectStyle {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 8)], spacing: 8) {
                        ForEach(style.defaultTypes, id: \.self) { type in
                            let isSelected = selectedHomeworkType == type
                            Button {
                                withAnimation(.snappy(duration: 0.18)) {
                                    selectedHomeworkType = type
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                        .font(.caption.weight(.semibold))
                                    Text(type)
                                        .font(.subheadline.weight(.semibold))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.85)
                                    Spacer(minLength: 0)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .frame(maxWidth: .infinity)
                                .background(isSelected ? style.color.opacity(0.16) : Color(.tertiarySystemGroupedBackground))
                                .foregroundStyle(isSelected ? style.color : .primary)
                                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                                        .strokeBorder(isSelected ? style.color.opacity(0.5) : Color.clear, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .sensoryFeedback(.selection, trigger: selectedHomeworkType)
                } else {
                    Text("Select a subject above to choose its homework type")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.tertiarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }

            Divider()

            HStack {
                Label("Due Date", systemImage: "calendar")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                DatePicker(
                    "Due Date",
                    selection: $selectedDueDate,
                    displayedComponents: .date
                )
                .labelsHidden()
                .datePickerStyle(.compact)
                .tint(currentSubjectStyle?.color ?? AppTheme.accent)
            }
        }
        .cardSurface()
    }
}
