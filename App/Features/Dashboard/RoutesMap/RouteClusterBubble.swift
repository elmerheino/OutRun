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


import SwiftUI

/// A bubble with the number of workouts in a place, shown on the routes map when their routes are too small to see.
struct RouteClusterBubble: View {

    let count: Int
    let color: Color

    var body: some View {
        Text(count, format: .number)
            .font(.footnote.weight(.bold))
            .monospacedDigit()
            .foregroundStyle(.white)
            .lineLimit(1)
            .padding(.horizontal, 8)
            .frame(minWidth: 32, minHeight: 32)
            .background(color.gradient, in: Capsule())
            .overlay(Capsule().strokeBorder(.white, lineWidth: 2))
            .shadow(color: .black.opacity(0.25), radius: 3, y: 1)
            .contentShape(Capsule())
    }
}

#Preview {
    HStack {
        RouteClusterBubble(count: 1, color: .orange)
        RouteClusterBubble(count: 24, color: .blue)
        RouteClusterBubble(count: 1_284, color: .green)
    }
    .padding()
}
