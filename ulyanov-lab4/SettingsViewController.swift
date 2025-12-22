//
//  SettingsViewController.swift
//  ulyanov-lab4
//
//  Created by leonid on 22.12.2025.
//

import UIKit
class SettingsViewController: UIViewController {
    @IBOutlet weak var groupFavoritesSwitch: UISwitch!
    @IBOutlet weak var tableView: UITableView!
    
    private let sortOptions: [(SortMethod, String)] = [
        (.nameAsc, "Имя ↑"),
        (.nameDesc, "Имя ↓"),
        (.scoreDesc, "Оценка ↓"),
        (.ageAsc, "Возраст ↑")
    ]
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Настройки"
        tableView.dataSource = self
        tableView.delegate = self
        groupFavoritesSwitch.isOn = DataManager.shared.groupFavorites
        groupFavoritesSwitch.addTarget(self, action:
                                        #selector(groupSwitchChanged(_:)), for: .valueChanged)
    }
    @objc private func groupSwitchChanged(_ sender: UISwitch) {
        DataManager.shared.setGroupFavorites(sender.isOn)
    }
}
extension SettingsViewController: UITableViewDataSource, UITableViewDelegate
{
    func numberOfSections(in tableView: UITableView) -> Int { 1 }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section:
                   Int) -> Int {
        sortOptions.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath:
                   IndexPath) -> UITableViewCell {
        let opt = sortOptions[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "SortCell")
        ?? UITableViewCell(style: .default, reuseIdentifier: "SortCell")
        cell.textLabel?.text = opt.1
        cell.accessoryType = (DataManager.shared.sortMethod == opt.0) ?
            .checkmark : .none
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath:
                   IndexPath) {
        let opt = sortOptions[indexPath.row]
        DataManager.shared.setSortMethod(opt.0)
        tableView.reloadData()
    }
}
