//
//  RootCoordinatorView.swift
//
//  OutRun
//  Copyright (C) 2022 Tim Fraedrich <timfraedrich@icloud.com>
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <http://www.gnu.org/licenses/>.
//

import SwiftUI

struct RootCoordinatorView: View {
    
    @EnvironmentObject var appDelegate: AppDelegate
    @ObservedObject var viewModel: RootCoordinatorViewModel
    
    var body: some View {
        switch appDelegate.appLaunchState {
        case .loading:
            LaunchStatusView(title: LS["Loading"]) {
                ProgressView()
            }
        case .migration:
            LaunchStatusView(title: LS["Loading-DoNotClose"]) {
                ProgressView(value: appDelegate.migrationProgress)
                    .frame(maxWidth: 240)
            }
        case .failed:
            LaunchStatusView(title: LS["Error"]) {
                Text(LS["Launch.DatabaseError"])
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
            }
        case .done:
            switch viewModel.rootState {
            case .setup:
                SetupCoordinatorView(viewModel: viewModel.setupCoordinatorViewModel)
            case .main:
                MainTabView()
            }
        }
    }
}

/// A simple centered view informing about the launch status of the app.
private struct LaunchStatusView<Content: View>: View {
    
    let title: String
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        VStack(spacing: Constants.UI.Padding.normal) {
            Image(systemName: "figure.run")
                .font(.system(size: 56))
                .foregroundColor(.accentColor)
            Text(title)
                .font(.headline)
            content()
        }
        .padding(Constants.UI.Padding.big)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.background.ignoresSafeArea())
    }
}
