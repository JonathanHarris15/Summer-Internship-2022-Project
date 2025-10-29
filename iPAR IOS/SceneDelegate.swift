//
//  SceneDelegate.swift
//  Tables and UI Test
//
//  Created by Jonathan Harris on 6/13/22.
//

import UIKit

var push_not_des : String = ""

class SceneDelegate: UIResponder, UIWindowSceneDelegate, UNUserNotificationCenterDelegate{

    var window: UIWindow?
    let def = UserDefaults.standard//access to the local saved data
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        print("app opening after termination")
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        UIApplication.shared.applicationIconBadgeNumber = 0
        //push_not_des = response.notification.request.content.body
    }
    
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: () -> Void) {
        print(response.notification.request.content.userInfo)
        push_not_des = response.notification.request.content.body
        entry_point = "notif"
        let start_state = def.string(forKey: "open_type") ?? "nada"
        if start_state == "login"{
            let rootViewController = self.window!.rootViewController as! UINavigationController
            let mainStoryboard = UIStoryboard(name: "Main", bundle: nil)
            let destination = mainStoryboard.instantiateViewController(withIdentifier: "notif_screen") as! NotificationViewController
            rootViewController.pushViewController(destination, animated: true)
       }
        
    }
    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
        
    }
    func sceneDidBecomeActive(_ scene: UIScene) {
        /*
        push_not_des = entry_point
        let start_state = def.string(forKey: "open_type") ?? "nada"
        print(start_state)
        //if entry_point == "notif" && start_state != "terminated"{
            let rootViewController = self.window!.rootViewController as! UINavigationController
            let mainStoryboard = UIStoryboard(name: "Main", bundle: nil)
            let destination = mainStoryboard.instantiateViewController(withIdentifier: "notif_screen") as! NotificationViewController
            rootViewController.pushViewController(destination, animated: true)
       //}
         */
    }
    
    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }
}


