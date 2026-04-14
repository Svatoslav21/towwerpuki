//
//  CosmicBackground.swift
//  Project-04-03-26-1

import SwiftUI

struct CosmicBackground: View {
    var body: some View {
        ZStack {
            // Base fill
            AppTheme.Colors.backgroundDark
                .ignoresSafeArea()

            // Rich sky gradient: light azure → sky blue → deep ocean
            LinearGradient(
                stops: [
                    .init(color: Color(red: 0.52, green: 0.80, blue: 0.90), location: 0.0),
                    .init(color: AppTheme.Colors.backgroundDark,             location: 0.4),
                    .init(color: Color(red: 0.18, green: 0.46, blue: 0.62), location: 0.75),
                    .init(color: Color(red: 0.10, green: 0.30, blue: 0.50), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Warm ambient light — top-center sunlight glow
            RadialGradient(
                colors: [
                    Color.white.opacity(0.22),
                    Color.clear
                ],
                center: .init(x: 0.5, y: 0.0),
                startRadius: 0,
                endRadius: 380
            )
            .ignoresSafeArea()

            // Cool deep-blue pool — bottom
            RadialGradient(
                colors: [
                    Color(red: 0.06, green: 0.22, blue: 0.42).opacity(0.50),
                    Color.clear
                ],
                center: .init(x: 0.5, y: 1.1),
                startRadius: 0,
                endRadius: 360
            )
            .ignoresSafeArea()

            // Subtle directional sheen
            LinearGradient(
                colors: [
                    Color.white.opacity(0.07),
                    Color.clear,
                    Color(red: 0.04, green: 0.16, blue: 0.38).opacity(0.10)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
    }
}

#Preview {
    CosmicBackground()
}
