//
//  GameMode.swift
//  Project-04-03-26-1
//

import Foundation

enum GameMode: String, CaseIterable, Identifiable {
    case classic = "classic"
    case speed = "speed"
    case zen = "zen"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .classic: return "Classic"
        case .speed: return "Speed"
        case .zen: return "Zen"
        }
    }
    
    var description: String {
        switch self {
        case .classic: return "Standard mode"
        case .speed: return "Blocks move faster"
        case .zen: return "No overlap requirement"
        }
    }
    
    var icon: String {
        switch self {
        case .classic: return "square.stack.3d.up.fill"
        case .speed: return "bolt.fill"
        case .zen: return "leaf.fill"
        }
    }
}
