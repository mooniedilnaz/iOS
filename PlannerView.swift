//
//  PlannerView.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI

struct PlannerScreen: View {
    @StateObject private var viewModel: PlannerViewModel
    @State private var showAssist = false

    init(container: AppDependencyContainer) {
        _viewModel = StateObject(wrappedValue: PlannerViewModel(network: container.network, language: container.language))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppLayout.section) {
                    Text(AppLanguage.localized("planner.hint"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    TextField(AppLanguage.localized("planner.prompt_placeholder"), text: $viewModel.prompt, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(2 ... 5)
                        .accessibilityIdentifier(AccessibilityId.plannerPrompt)

                    Button {
                        viewModel.generate()
                    } label: {
                        if viewModel.isLoading {
                            ProgressView().frame(maxWidth: .infinity)
                        } else {
                            Text(AppLanguage.localized("planner.generate"))
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(TravelDiscoveryTheme.accent)
                    .disabled(viewModel.isLoading)
                    .accessibilityIdentifier(AccessibilityId.plannerGenerate)

                    if let error = viewModel.errorMessage {
                        Text(error).font(.footnote).foregroundStyle(.red)
                    }

                    if let plan = viewModel.plan {
                        planView(plan)
                    }
                }
                .wanderScreenPadding()
                .wanderTabScrollInsets()
            }
            .navigationTitle("tab.planner")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAssist = true
                    } label: {
                        Image(systemName: "bubble.left.and.bubble.right")
                    }
                }
            }
            .sheet(isPresented: $showAssist) {
                AssistChatScreen(isSheet: true)
            }
        }
    }

    @ViewBuilder
    private func planView(_ plan: ItineraryPlan) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(plan.summary).font(.body)
            Text(plan.budgetHint).font(.footnote).foregroundStyle(.secondary)
            ForEach(plan.days) { day in
                VStack(alignment: .leading, spacing: 8) {
                    Text(day.title).font(.headline)
                    ForEach(day.blocks) { block in
                        HStack(alignment: .top, spacing: 10) {
                            Text(block.time).font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(block.title).font(.subheadline.weight(.semibold))
                                Text(block.detail).font(.caption).foregroundStyle(.secondary)
                                Text(block.estimatedCost).font(.caption2)
                            }
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
    }
}
