//
//  ShopItem.swift
//  Project-04-03-26-1
//

import Foundation

struct ShopItem: Identifiable {
    let id: String
    let name: String
    let description: String
    let icon: String
    let price: Int
    let type: ShopItemType
}

enum ShopItemType {
    case booster
    case cosmetic
    case currency
}
