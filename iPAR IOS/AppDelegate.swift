//
//  AppDelegate.swift
//  Tables and UI Test
//
//  Created by Jonathan Harris on 6/13/22.
//

import UIKit
import UserNotifications


@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    let def = UserDefaults.standard//access to the local saved data
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        return true
    }

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        def.set("terminated", forKey: "open_type")
    }
    
    func application( _ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data){
        let tokenParts = deviceToken.map { data in String(format: "%02.2hhx", data)}
        let token = tokenParts.joined()
        let url = URL(string: "http://10.10.60.241:3333/user/reg_token");
        guard let requestURL = url else {print("something went wrong"); return;}//just dont touch the dang URL and this line will never happen
        
        var request = URLRequest(url: requestURL)
        request.httpMethod = "POST"
        var enc_token = ""
        
        if let data = (token).data(using: String.Encoding.utf8){
            let base64 = data.base64EncodedString(options: Data.Base64EncodingOptions(rawValue: 0))
            enc_token = base64
        }
        
        let sending : String = cred + "," + enc_token//formats the data we want to send
        let final_send = sending.data(using: String.Encoding.utf8)
        //print("sending" + sending)
        request.httpBody = final_send
        
        let task = URLSession.shared.dataTask(with: request) { (data, response, error) in
            if let error = error{
                print("Error has occured! \(error)");
                return
            }
            if let data = data, let dataString = String(data: data, encoding:. utf8) {
                print("Response Data: \n \(dataString)");
            }
            
        }
        task.resume()
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Failed to register: \(error)")
    }
    func applicationWillEnterForeground(_ application: UIApplication) {
        //entry_point = "app"
    }
    
    
}

func register_for_push_notifications(){
    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]){ granted, _ in
        print("Permission Granted: \(granted)")
        guard granted else {return}
        get_notification_settings()
    }
}

func get_notification_settings() {
    UNUserNotificationCenter.current().getNotificationSettings { settings in
        guard settings.authorizationStatus == .authorized else {return}
        DispatchQueue.main.async {//if the following is not run in the main thread then it will return an error
            UIApplication.shared.registerForRemoteNotifications()
        }
    }
}
