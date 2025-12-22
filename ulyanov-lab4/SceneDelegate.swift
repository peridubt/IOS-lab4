//
//  SceneDelegate.swift
//  ulyanov-lab4
//
//  Created by leonid on 21.12.2025.
//

import UIKit
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let wc = (scene as? UIWindowScene) else { return }
        window = UIWindow(windowScene: wc)
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        // Root: UITabBarController with two tabs: NavigationController(UsersVC) and NavigationController(SettingsVC)
        let tabBarController = UITabBarController()
        let usersNav = UINavigationController(rootViewController:
                                                storyboard.instantiateViewController(identifier: "UsersViewController") as! UsersViewController)
        usersNav.tabBarItem = UITabBarItem(title: "Главная", image:
                                            UIImage(systemName: "list.bullet"), tag: 0)
        let settingsNav = UINavigationController(rootViewController:
                                                    storyboard.instantiateViewController(identifier: "SettingsViewController")
                                                 as! SettingsViewController)
        settingsNav.tabBarItem = UITabBarItem(title: "Настройки", image:
                                                UIImage(systemName: "gear"), tag: 1)
        tabBarController.viewControllers = [usersNav, settingsNav]
        window?.rootViewController = tabBarController
        window?.makeKeyAndVisible()
    }
}
