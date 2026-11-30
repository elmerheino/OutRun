//
//  MainTabView.swift
//
//  OutRun
//  Copyright (C) 2020 Tim Fraedrich <timfraedrich@icloud.com>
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

struct MainTabView: View {
    
    @State private var isShowingNewWorkout = false
    
    var body: some View {
        TabView {
            NavigationStack {
                WorkoutListView()
            }
            .overlay(alignment: .bottomTrailing) {
                newWorkoutButton
            }
            .tabItem {
                Label(LS["TabBar.Timeline"], systemImage: "list.bullet")
            }
            
            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label(LS["TabBar.Settings"], systemImage: "gearshape")
            }
        }
        .fullScreenCover(isPresented: $isShowingNewWorkout) {
            NewWorkoutView()
        }
    }
    
    /// A floating button to start recording a new workout, only shown on the timeline.
    private var newWorkoutButton: some View {
        Button {
            isShowingNewWorkout = true
        } label: {
            Image(systemName: "plus")
                .font(.title2.bold())
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(Color.accentColor)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.25), radius: 6, y: 3)
        }
        .accessibilityLabel(LS["Workout.NewWorkout"])
        .padding(Constants.UI.Padding.big)
    }
}
