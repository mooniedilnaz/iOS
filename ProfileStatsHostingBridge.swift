//
//  ProfileStatsHostingBridge.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI
import UIKit

struct ProfileStatsHostingBridge: UIViewControllerRepresentable {
    let countriesVisited: Int
    let savedPlaces: Int
    let almatyPlaces: Int

    func makeUIViewController(context: Context) -> ProfileStatsHostController {
        ProfileStatsHostController(
            countriesVisited: countriesVisited,
            savedPlaces: savedPlaces,
            almatyPlaces: almatyPlaces
        )
    }

    func updateUIViewController(_ uiViewController: ProfileStatsHostController, context: Context) {
        uiViewController.update(
            countriesVisited: countriesVisited,
            savedPlaces: savedPlaces,
            almatyPlaces: almatyPlaces
        )
    }
}

final class ProfileStatsHostController: UIViewController {
    private var hosting: UIHostingController<ProfileStatsRow>?

    init(countriesVisited: Int, savedPlaces: Int, almatyPlaces: Int) {
        super.init(nibName: nil, bundle: nil)
        embed(countriesVisited: countriesVisited, savedPlaces: savedPlaces, almatyPlaces: almatyPlaces)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    func update(countriesVisited: Int, savedPlaces: Int, almatyPlaces: Int) {
        hosting?.rootView = ProfileStatsRow(
            countriesVisited: countriesVisited,
            savedPlaces: savedPlaces,
            almatyPlaces: almatyPlaces
        )
    }

    private func embed(countriesVisited: Int, savedPlaces: Int, almatyPlaces: Int) {
        let host = UIHostingController(
            rootView: ProfileStatsRow(
                countriesVisited: countriesVisited,
                savedPlaces: savedPlaces,
                almatyPlaces: almatyPlaces
            )
        )
        addChild(host)
        host.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(host.view)
        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            host.view.topAnchor.constraint(equalTo: view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        host.didMove(toParent: self)
        hosting = host
    }
}

private struct ProfileStatsRow: View {
    let countriesVisited: Int
    let savedPlaces: Int
    let almatyPlaces: Int

    var body: some View {
        HStack(spacing: 10) {
            stat(value: "\(countriesVisited)", title: AppLanguage.localized("profile.stat.countries"))
            stat(value: "\(savedPlaces)", title: AppLanguage.localized("profile.stat.saved"))
            stat(value: "\(almatyPlaces)", title: AppLanguage.localized("profile.stat.almaty"))
        }
    }

    private func stat(value: String, title: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.headline)
            Text(title).font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
    }
}
