//
//  CoinView.swift
//  Project-04-03-26-1
//

import SwiftUI

struct CoinView: View {
    let size: CGFloat
    
    init(size: CGFloat = 24) {
        self.size = size
    }
    
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 1, green: 0.92, blue: 0.35),
                            Color(red: 0.95, green: 0.78, blue: 0.2),
                            Color(red: 0.82, green: 0.62, blue: 0.08),
                            Color(red: 0.65, green: 0.45, blue: 0.02)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: size / 2
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color(red: 1, green: 0.9, blue: 0.5),
                                    Color(red: 0.75, green: 0.55, blue: 0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                )
                .shadow(color: Color.orange.opacity(0.4), radius: 3)
                .shadow(color: Color.black.opacity(0.3), radius: 2, y: 1)

            Image(systemName: "star.fill")
                .font(.system(size: size * 0.42, weight: .black))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(red: 0.55, green: 0.38, blue: 0.02),
                            Color(red: 0.38, green: 0.25, blue: 0.01)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
    }
}

#Preview {
    CoinView()
        .padding()
}
