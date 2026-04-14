//
//  BlockView.swift
//  Project-04-03-26-1

import SwiftUI

struct BlockView: View {
    let block: TowerBlock
    var useGoldenStyle: Bool = false

    private var baseColor: Color {
        useGoldenStyle ? Color(red: 0.96, green: 0.80, blue: 0.28) : block.color.swiftUIColor
    }

    var body: some View {
        ZStack {
            // Main block body
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: baseColor.opacity(useGoldenStyle ? 1.0 : 0.92), location: 0.0),
                            .init(color: baseColor,                                       location: 0.35),
                            .init(color: baseColor.opacity(0.78),                         location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            // Top-surface highlight (3-D top edge)
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.40), Color.clear],
                        startPoint: .top,
                        endPoint: .init(x: 0.5, y: 0.38)
                    )
                )

            // Bevel border
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .stroke(
                    LinearGradient(
                        stops: [
                            .init(color: Color.white.opacity(0.62), location: 0.0),
                            .init(color: Color.white.opacity(0.20), location: 0.5),
                            .init(color: Color.black.opacity(0.22), location: 1.0)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        }
        .frame(width: block.width, height: 32)
        .shadow(color: baseColor.opacity(0.35), radius: 4, x: 0, y: 2)
        .shadow(color: .black.opacity(0.30),    radius: 3, x: 0, y: 2)
    }
}

#Preview {
    ZStack {
        CosmicBackground()
        VStack(spacing: 2) {
            BlockView(block: TowerBlock(width: 130, color: .wood))
            BlockView(block: TowerBlock(width: 110, color: .blue))
            BlockView(block: TowerBlock(width: 90,  color: .red))
        }
    }
}
