//
//  NotificationViewController.swift
//  iPAR IOS
//
//  Created by Jonathan Harris on 7/26/22.
//

import UIKit

class NotificationViewController: UIViewController {
    
    @IBOutlet var machineLabel : UITextView?
    let def = UserDefaults.standard//access to the local saved data
    var machines = [MachineData]()
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.leftBarButtonItem = nil
        self.navigationItem.hidesBackButton = true
        requestMachineData()
                             
    } 
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        entry_point = "app"
        def.set("login", forKey: "open_type")
    }
    //requests data from the server about the machines and then adjusts the notification window
    func requestMachineData(){
        machines = [MachineData]()
        let url = get_url
        URLSession.shared.dataTask(with: URL(string: url)!, completionHandler: { [self]data, response, error in
            //validation
            guard let data = data, error == nil else {
                print("something went wrong")
                return
            }
            //convert data to object
            let json : [MachineData] = try! JSONDecoder().decode([MachineData].self, from: data)
            self.machines.append(contentsOf: json)
            
            let machine_with_prob = push_not_des.split(separator: " ")
            let machine_index = machines.firstIndex(where: {$0.machineSer ==  machine_with_prob[0]})
            let mac = machines[machine_index ?? 0]
            let timeSince = time_since_update(inp: mac.up_time)
            DispatchQueue.main.async { [self] in
                machineLabel?.text = """
                                     Last updated: \(timeSince[0]) hr, \(timeSince[1]) min, \(timeSince[2])  sec
                                     Code \(mac.code): \(mac.description)
                                     Machine Name: \(mac.machineNum)
                                     Area: \(mac.machineArea)
                                     Model: \(mac.model)
                                     Lathe Class: \(mac.latheClass)
                                     """
            }
            
        }).resume()
    }

}
