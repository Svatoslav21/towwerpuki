//
//  TowerBlock.swift
//  Project-04-03-26-1
//
//  Tower Rush - tower block model
//

import SwiftUI

struct TowerBlock: Identifiable, Equatable {
    let id: UUID
    let width: CGFloat
    let color: BlockColor
    let offset: CGFloat
    
    init(id: UUID = UUID(), width: CGFloat, color: BlockColor, offset: CGFloat = 0) {
        self.id = id
        self.width = width
        self.color = color
        self.offset = offset
    }
}

enum BlockColor: String, CaseIterable, Identifiable {
    case wood = "wood"
    case red = "red"
    case blue = "blue"
    case green = "green"
    case purple = "purple"
    case brown = "brown"
    case yellow = "yellow"
    
    var id: String { rawValue }
    
    var swiftUIColor: Color {
        switch self {
        case .wood: return Color(red: 0.72, green: 0.53, blue: 0.33)
        case .red: return Color(red: 0.9, green: 0.25, blue: 0.25)
        case .blue: return Color(red: 0.25, green: 0.47, blue: 0.85)
        case .green: return Color(red: 0.3, green: 0.69, blue: 0.31)
        case .purple: return Color(red: 0.61, green: 0.35, blue: 0.71)
        case .brown: return Color(red: 0.55, green: 0.35, blue: 0.2)
        case .yellow: return Color(red: 0.95, green: 0.77, blue: 0.06)
        }
    }
}
