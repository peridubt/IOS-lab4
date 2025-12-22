//
//  Models.swift
//  ulyanov-lab4
//
//  Created by leonid on 21.12.2025.
//


import Foundation
import UIKit

struct Education: Codable {
    let university: String
    let department: String
    let group: String
}

struct Person: Codable, Identifiable {
    let id: String
    let name: String
    let lastName: String
    let dob: TimeInterval
    let score: Int
    let avatarURL: String?
    let education: Education
    let bio: String
}

struct LocalPersonInfo: Codable {
    var isFavorite: Bool
    var gauge: Double // [0,1]
    3) DataManager.swift — центральный источник
    данных и локальное хранение
    var notes: String?
}

enum SortMethod: Int, Codable {
    case nameAsc = 0
    case nameDesc
    case scoreDesc
    case ageAsc
}
