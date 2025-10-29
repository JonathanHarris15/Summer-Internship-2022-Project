//
//  DashboardViewController.swift
//  Tables and UI Test
//
//  Created by Jonathan Harris on 6/13/22.
//

import UIKit

class DashboardViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    
    

    @IBOutlet weak var allButton: UIButton!
    @IBOutlet weak var watchButton: UIButton!
    @IBOutlet weak var notificationTable: UITableView!
    var machines = [MachineData]()
    var machines_shown = [MachineData]()
    let def = UserDefaults.standard
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.leftBarButtonItem = nil
        self.navigationItem.hidesBackButton = true
        notificationTable.dataSource = self
        notificationTable.delegate = self
        // Do any additional setup after loading the view.
    }
    
    override func viewDidAppear(_ animated: Bool) {
        requestMachineData()
    }
    
    func requestMachineData(){
        machines = [MachineData]()
        machines_shown = [MachineData]()
        let url = "http://10.10.60.241:3333/machines/lookup_alldata"
        URLSession.shared.dataTask(with: URL(string: url)!, completionHandler: {data, response, error in
            //validation
            guard let data = data, error == nil else {
                print("something went wrong")
                return
            }

            //convert data to object
            let json : [MachineData] = try! JSONDecoder().decode([MachineData].self, from: data)

            self.machines.append(contentsOf: json)
            
            DispatchQueue.main.async {
                self.whatToShow()
                self.notificationTable.reloadData()
            }
            
        }).resume()
    }
    
    func whatToShow(){
        let watchlist = def.array(forKey: "MachineWatchlist") as? [String] ?? [String]()
        let notiErrors = def.array(forKey: "notifyingErrors") as? [Int] ?? [Int]()
        if def.string(forKey: "notPref") == "all"{
            for mac in machines{
                if mac.code != 17 && notiErrors.contains(mac.code - 1){
                    machines_shown.append(mac)
                }
            }
        }else{
            for mac in machines{
                if mac.code != 17 && watchlist.contains(mac.machineSer) && notiErrors.contains(mac.code - 1){
                    machines_shown.append(mac)
                }
            }
        }
        if machines_shown.isEmpty{
            notificationTable.isHidden = true
        }else{
            notificationTable.isHidden = false
            notificationTable.reloadData()
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return machines_shown.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DashboardTableViewCell") as! DashboardTableViewCell
        let mac = machines_shown[indexPath.row]
        cell.statusImage.image = UIImage(named: "E\(mac.code)")
        
        let nicknames = def.array(forKey: "MachineNames") as? [[String]] ?? [[String]]()

        var this_machines_nickname : String?
        for name in nicknames{
            if name.contains(mac.machineSer){
                this_machines_nickname = name[1]
            }
        }
        
        if this_machines_nickname != nil{
            cell.statusDescription.text = "\(this_machines_nickname!): \(mac.description)"
        }else{
            cell.statusDescription.text = "Machine \(mac.machineSer): \(mac.description)"
        }
    
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        let mac = machines_shown[indexPath.row]
        let timeSince = time_since_update(inp: mac.updated_time)
        let alertController = UIAlertController(title: "Machine \(mac.machineSer)", message: """
                        Status Last updated: \(timeSince[0]) hr, \(timeSince[1]) min, \(timeSince[2])  sec
                        Code \(mac.code): \(mac.description)
                        Machine Number: \(mac.machineNum)
                        Area: \(mac.machineArea)
                        Model: \(mac.model)
                        Lathe Class: \(mac.latheClass)
                        """, preferredStyle: .alert)
        let OKAction = UIAlertAction(title: "OK", style: .default) {
            (action: UIAlertAction!) in
            // Code in this block will trigger when OK button tapped.
        }
        alertController.addAction(OKAction)
        self.present(alertController, animated: true, completion: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.destination is ViewController{
            let vc = segue.destination as? ViewController
            let b : UIButton = sender as! UIButton
            
            if(b === allButton){
                vc?.what_is_shown = "all"
            }else{
                vc?.what_is_shown = "watch"
            }
            
        }
    }
}
