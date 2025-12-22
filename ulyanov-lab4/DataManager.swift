//
//  DataManager.swift
//  ulyanov-lab4
//
//  Created by leonid on 21.12.2025.
//

import Foundation
import UIKit
final class DataManager {
    static let shared = DataManager()
    
    private init() {
        loadLocalState()
        loadSettings()
    }
    // Put your raw JSON URL from Git here:
    let remoteJSONURL = URL(string:
                                "https://raw.githubusercontent.com/your/repo/master/people.json")!
    private(set) var people: [Person] = []
    private var localInfo: [String: LocalPersonInfo] = [:] // keyed by
    person.id
    // Settings
    private(set) var sortMethod: SortMethod = .scoreDesc
    private(set) var groupFavorites: Bool = true
    // Notification names
    static let dataUpdatedNotification =
    Notification.Name("DataManagerDataUpdated")
    static let settingsChangedNotification =
    Notification.Name("DataManagerSettingsChanged")
    
    // MARK: - Load remote
    func fetchRemote(completion: ((_ success: Bool) -> Void)? = nil) {
        let task = URLSession.shared.dataTask(with: remoteJSONURL) { data,
            resp, err in
            guard err == nil, let data = data else {
                DispatchQueue.main.async { completion?(false) }
                return
            }
            do {
                let items = try JSONDecoder().decode([Person].self, from:
                                                        data)
                self.people = items
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name:
                                                        DataManager.dataUpdatedNotification, object: nil)
                    completion?(true)
                }
            } catch {
                print("JSON decode error:", error)
                DispatchQueue.main.async { completion?(false) }
            }
        }
        task.resume()
    }
    
    // MARK: - Local state persistence
    private let localInfoKey = "LocalPersonInfoKey_v1"
    private let settingsKey = "AppSettingsKey_v1"
    
    private func loadLocalState() {
        if let data = UserDefaults.standard.data(forKey: localInfoKey),
           let dict = try? JSONDecoder().decode([String:
                                                    LocalPersonInfo].self, from: data) {
            localInfo = dict
        }
    }
    
    private func saveLocalState() {
        if let data = try? JSONEncoder().encode(localInfo) {
            UserDefaults.standard.setValue(data, forKey: localInfoKey)
        }
    }
    
    private func loadSettings() {
        if let data = UserDefaults.standard.data(forKey: settingsKey),
           let dict = try? JSONDecoder().decode([String: Int].self, from:
                                                    data) {
            if let raw = dict["sortMethod"], let s = SortMethod(rawValue:
                                                                    raw) {
                sortMethod = s
            }
            groupFavorites = dict["groupFavorites"] == 1
        }
    }
    
    private func saveSettings() {
        let dict: [String: Int] = [
            "sortMethod": sortMethod.rawValue,
            "groupFavorites": groupFavorites ? 1 : 0
        ]
        if let data = try? JSONEncoder().encode(dict) {
            UserDefaults.standard.setValue(data, forKey: settingsKey)
        }
    }
    
    // MARK: - Local info API
    func info(for id: String) -> LocalPersonInfo {
        if let i = localInfo[id] { return i }
        let defaultInfo = LocalPersonInfo(isFavorite: false, gauge: 0.5,
                                          notes: nil)
        localInfo[id] = defaultInfo
        saveLocalState()
        return defaultInfo
    }
    
    func setFavorite(_ fav: Bool, for id: String) {
        var i = info(for: id)
        i.isFavorite = fav
        localInfo[id] = i
        saveLocalState()
        NotificationCenter.default.post(name:
                                            DataManager.dataUpdatedNotification, object: nil)
    }
    
    func setGauge(_ value: Double, for id: String) {
        var i = info(for: id)
        i.gauge = min(max(0.0, value), 1.0)
        localInfo[id] = i
        saveLocalState()
        NotificationCenter.default.post(name:
                                            DataManager.dataUpdatedNotification, object: nil)
    }
    
    func setNotes(_ notes: String?, for id: String) {
        var i = info(for: id)
        i.notes = notes
        localInfo[id] = i
        saveLocalState()
    }
    
    // Settings API
    func setSortMethod(_ method: SortMethod) {
        sortMethod = method
        saveSettings()
        NotificationCenter.default.post(name:
                                            DataManager.settingsChangedNotification, object: nil)
    }
    
    func setGroupFavorites(_ enabled: Bool) {
        groupFavorites = enabled
        saveSettings()
        NotificationCenter.default.post(name:
                                            DataManager.settingsChangedNotification, object: nil)
    }
    
    // Computed lists
    func sortedPeople() -> [Person] {
        let arr = people
        switch sortMethod {
        case .nameAsc:
            return arr.sorted { ($0.name + $0.lastName) < ($1.name +
                                                           $1.lastName) }
        case .nameDesc:
            return arr.sorted { ($0.name + $0.lastName) > ($1.name +
                                                           $1.lastName) }
        case .scoreDesc:
            return arr.sorted { $0.score > $1.score }
        case .ageAsc:
            return arr.sorted { $0.dob > $1.dob } // later dob => younger;
            ageAsc means younger first
        }
    }
    
    func favoritePeopleSorted() -> [Person] {
        sortedPeople().filter { info(for: $0.id).isFavorite }
    }
}
