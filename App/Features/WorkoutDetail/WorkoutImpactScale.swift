//
// OutRun
// Copyright (C) 2026 Tim Fraedrich
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program. If not, see https://www.gnu.org/licenses/.
//

import JoesWorkoutAppCore
import SwiftUI

/// Shows the intensity of a workout on a scale from recovery to very hard.
struct WorkoutImpactScale: View {
    
    let intensity: WorkoutImpact.Intensity
    
    var body: some View {
        HStack(spacing: .extraSmall) {
            ForEach(WorkoutImpact.Intensity.allCases, id: \.self) { level in
                Capsule()
                    .fill(level <= intensity ? color(for: level) : Color.secondary.opacity(0.2))
                    .frame(height: 6)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(intensity.description))
    }
    
    private func color(for level: WorkoutImpact.Intensity) -> Color {
        switch level {
        case .recovery: .teal
        case .light: .green
        case .moderate: .yellow
        case .hard: .orange
        case .veryHard: .red
        }
    }
}

#Preview {
    VStack(spacing: .regular) {
        ForEach(WorkoutImpact.Intensity.allCases, id: \.self) { intensity in
            WorkoutImpactScale(intensity: intensity)
        }
    }
    .padding()
}
