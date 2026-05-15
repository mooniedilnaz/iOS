//
//  AssistChatScreen.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI

private struct AssistBubble: Identifiable {
    enum Role { case user, assistant, typing }
    let id = UUID()
    let role: Role
    let text: String
}

struct AssistChatScreen: View {
    var isSheet: Bool = false

    @EnvironmentObject private var language: LanguageSettings
    @EnvironmentObject private var userLocation: UserLocationService
    @Environment(\.dismiss) private var dismiss
    @State private var input = ""
    @State private var bubbles: [AssistBubble] = []
    @State private var isThinking = false

    private let suggestions = [
        "assist.suggest.go",
        "assist.suggest.eat",
        "assist.suggest.free",
        "assist.suggest.route"
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text(AppLanguage.localized("assist.disclaimer"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)

                suggestionRow

                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 12) {
                            ForEach(bubbles) { bubble in
                                bubbleRow(bubble)
                                    .id(bubble.id)
                            }
                        }
                        .padding(16)
                    }
                    .onChange(of: bubbles.count) { _, _ in
                        if let last = bubbles.last {
                            withAnimation(.easeOut(duration: 0.2)) {
                                proxy.scrollTo(last.id, anchor: .bottom)
                            }
                        }
                    }
                }

                HStack(alignment: .bottom, spacing: 10) {
                    TextField(AppLanguage.localized("assist.placeholder"), text: $input, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(1 ... 4)
                        .accessibilityIdentifier(AccessibilityId.assistInput)
                    Button(AppLanguage.localized("assist.send")) { send() }
                        .buttonStyle(.borderedProminent)
                        .tint(TravelDiscoveryTheme.accent)
                        .disabled(isThinking)
                        .accessibilityIdentifier(AccessibilityId.assistSend)
                }
                .padding(16)
            }
            .navigationTitle(AppLanguage.localized("assist.title"))
            .toolbar {
                if isSheet {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(AppLanguage.localized("common.done")) { dismiss() }
                    }
                }
            }
            .accessibilityIdentifier(AccessibilityId.assistRoot)
            .onAppear { resetWelcomeIfNeeded() }
            .onChange(of: language.languageTag) { _, _ in
                resetWelcomeIfNeeded(force: true)
            }
        }
    }

    private var suggestionRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(suggestions, id: \.self) { key in
                    Button {
                        input = AppLanguage.localized(key)
                        send()
                    } label: {
                        Text(AppLanguage.localized(key))
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color(.secondarySystemBackground), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(isThinking)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
    }

    @ViewBuilder
    private func bubbleRow(_ bubble: AssistBubble) -> some View {
        HStack {
            if bubble.role == .user { Spacer(minLength: 40) }
            Group {
                if bubble.role == .typing {
                    HStack(spacing: 6) {
                        ProgressView()
                        Text(AppLanguage.localized("assist.typing"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text(bubble.text)
                        .font(.subheadline)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        bubble.role == .user
                            ? Color(.secondarySystemFill)
                            : Color(.tertiarySystemGroupedBackground)
                    )
            )
            .frame(maxWidth: 300, alignment: bubble.role == .user ? .trailing : .leading)
            if bubble.role != .user { Spacer(minLength: 40) }
        }
    }

    private func resetWelcomeIfNeeded(force: Bool = false) {
        if force || bubbles.isEmpty {
            bubbles = [AssistBubble(role: .assistant, text: AppLanguage.localized("assist.welcome"))]
        }
    }

    private func send() {
        let q = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty, !isThinking else { return }

        input = ""
        bubbles.append(AssistBubble(role: .user, text: q))
        let typing = AssistBubble(role: .typing, text: "")
        bubbles.append(typing)
        isThinking = true

        let answer = AssistBasicReplyEngine.reply(
            for: q,
            userCoordinate: userLocation.lastCoordinate
        )
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 650_000_000)
            bubbles.removeAll { $0.id == typing.id }
            bubbles.append(AssistBubble(role: .assistant, text: answer))
            isThinking = false
        }
    }
}
