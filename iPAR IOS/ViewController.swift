//
//  ViewController.swift
//  Tables and UI Test
//
//  Created by Jonathan Harris on 6/13/22.
//

import UIKit

class ViewController: UIViewController, UITextFieldDelegate, UITableViewDataSource, UITableViewDelegate {
    
    @IBOutlet var tableView: UITableView!
    @IBOutlet var searchBar: UITextField!
    @IBOutlet var nullMessage : UITextView!
    
    var machines = [MachineData]()//this should be called all_machines but I am lazy
    var machines_shown = [MachineData]()
    var selectedFilterRows = [[Int] : String]()//all of the filters that factor into what machines are shown in machines_shown
    
    //used for the selection and collapsing of views
    var selectedIndex = -1
    var isCollapsed = false
    //for saving watchlisted data
    let def = UserDefaults.standard
    var previousIndex : IndexPath?
    
    //is the watchlist or all machines being shown?
    var what_is_shown : String = "all"
    
    var starting_watchlist = [String]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        starting_watchlist = def.array(forKey: "MachineWatchlist") as? [String] ?? [String]()
        self.searchBar.delegate = self
        requestMachineData()
        searchBar.attributedPlaceholder = NSAttributedString(string: "Search by name or ID#",
                                                                   attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray])//this line just overrides that dark/light mode effects that affect the search bar
        //housekeeping commands for the detail view
        tableView.estimatedRowHeight = 150//DO NOT FREAKING TOUCH THIS UNLESS YOU KNOW WHAT YOU ARE DOING
        tableView.rowHeight = UITableView.automaticDimension
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.view.endEditing(true)
        return false
    }
    
    //handles the collapsing and expanding of the machine views
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if self.selectedIndex == indexPath.row && isCollapsed == true{
            return 200
        }else{
            return 70
        }
    }
    
    //handles the selection of machine cells
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if selectedIndex == indexPath.row{
            if self.isCollapsed == false{
                self.isCollapsed = true
            }else{
                self.isCollapsed = false
            }
        }else{
            self.isCollapsed = true
        }
        self.selectedIndex = indexPath.row
        
        if previousIndex != nil {
            tableView.reloadRows(at: [previousIndex!], with: .automatic)
        }
        tableView.reloadRows(at: [indexPath], with: .automatic)
        previousIndex = indexPath
    }
    
    //how many tables to display
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return machines_shown.count
    }
    
    //sets the cells to information from the machine data request
    //This is the main puppy you will have to change a lot
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let mac = machines_shown[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "MachineTableViewCell") as! MachineTableViewCell
        cell.pairedMachine = mac
        cell.update_icon(mac: mac)
        
        let nicknames = def.array(forKey: "MachineNames") as? [[String]] ?? [[String]]()

        var this_machines_nickname : String?
        for name in nicknames{
            if name.contains(mac.machineSer){
                this_machines_nickname = name[1]
            }
        }
        
        cell.machLabel.text! = this_machines_nickname ?? "Machine #\(machines_shown[indexPath.row].machineSer)" //if it has a nickname sets it to that, otherwise just go with the default
       
        cell.machStatusImage.contentMode = .scaleAspectFit
        
        if mac.running_var {
            cell.machStatusImage.image = UIImage(named: "E20")
        }else{
            cell.machStatusImage.image = UIImage(named: "E\(machines_shown[indexPath.row].code)")
        }
        
        
        if self.selectedIndex == indexPath.row && isCollapsed == true{
            cell.edit.isHidden = false
        }else{
            cell.edit.isHidden = true
        }
        
        cell.machStatus.isEditable = false //paragraph like text feilds are by default editable so we have to make them edit only
        
        let timeSince = time_since_update(inp: mac.up_time)

        cell.machStatus.text! = """
                        Last updated: \(timeSince[0]) hr, \(timeSince[1]) min, \(timeSince[2])  sec
                        Code \(mac.code): \(mac.description)
                        Machine Name: \(mac.machineNum)
                        Area: \(mac.machineArea)
                        Model: \(mac.model)
                        Lathe Class: \(mac.latheClass)
                        """
        return cell
    }
    
    
    //requests data from the server about the machines
    func requestMachineData(){
        machines = [MachineData]()
        machines_shown = [MachineData]()
        let url = get_url
        print(get_url)
        URLSession.shared.dataTask(with: URL(string: url)!, completionHandler: {data, response, error in
            //validation
            guard let data = data, error == nil else {
                print("something went wrong")
                DispatchQueue.main.async {
                    self.nullMessage.text? = """
                                        There are no machines connected to the app at the moment.
                                        This could be due to a loss of connection to the machine server
                                        
                                        try reloading the page
                                        contact the dev team if the issue persists
                                        """
                }
                
                return
            }

            //convert data to object
            let json : [MachineData] = try! JSONDecoder().decode([MachineData].self, from: data)

            self.machines.append(contentsOf: json)
            self.machines_shown.append(contentsOf: json)
    
            
            DispatchQueue.main.async { [self] in
                reload_the_data()
                tableView.reloadData()
            }
            
        }).resume()
        
    }
     
    ///this function is paired to the search bar and makes sure that the search feild reloads the table view to show acurate listings
    ///This function pretty much will not work unless the textFieldShouldReturn function is used as well
    @IBAction func feildHasChanged(_ sender: Any) {
        reload_the_data()
        tableView.reloadData()

    }
    
    ///This function is called as soon as a button is clicked to go to a new page
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        print("setting data!")
        //if the destination is the filter tab, we send over all of the machines data that was pulled from the request
        if segue.destination is AMFilterViewController{
            let vc = segue.destination as? AMFilterViewController
            vc?.machData = machines
            vc?.selectedRows = selectedFilterRows
            vc?.parentView = self
        }
    }
    
    func receiveData(data: [[Int] : String]){
        selectedFilterRows = data
        reload_the_data()
        tableView.reloadData()
    }


    func reload_the_data(){
        let watchlist = self.def.array(forKey: "MachineWatchlist") as? [String] ?? [String]()
        let nicknames = def.array(forKey: "MachineNames") as? [[String]] ?? [[String]]()//yes, this 100% should just be a dictionary and not an array but storing arrays in UserDefaults was a minor enough pain that I did this instead
        machines_shown = [MachineData]()
        
        if searchBar.text! == "" && selectedFilterRows.count == 0{
            if what_is_shown == "all"{
                machines_shown = machines
            }else{
                for mac in machines{
                    if watchlist.contains(mac.machineSer){
                        machines_shown.append(mac)
                    }
                }
            }
        }else{
            for mac in machines{
                var cont = false
                for i in nicknames{
                    if i[1].contains(searchBar.text!) && i[0].contains(mac.machineSer){
                        cont = true
                    }
                }
                if selectedFilterRows.count == 0 || selectedFilterRows.values.contains(mac.machineArea) || selectedFilterRows.values.contains(mac.latheClass) || selectedFilterRows.values.contains(mac.manufacturer) || selectedFilterRows.values.contains(mac.model){
                    if searchBar.text == "" {
                        if(what_is_shown == "watch"){
                            if watchlist.contains(mac.machineSer){
                                machines_shown.append(mac)
                            }
                        }else{
                            machines_shown.append(mac)
                        }
                        
                    }else if mac.machineSer.contains(searchBar.text!) || cont == true{
                        if(what_is_shown == "watch"){
                            if watchlist.contains(mac.machineSer){
                                machines_shown.append(mac)
                            }
                        }else{
                            machines_shown.append(mac)
                        }
                    
                    }

                }
            }
        }
        if machines_shown.count == 0 {
            if searchBar.text! != "" {
                nullMessage.text? = "There are no machines matching this search"
            }else{
                if what_is_shown == "watch" {
                    nullMessage.text? = """
                                        There are no machines in the watchlist
                                        go to the all machines tab and add machines by tapping
                                        the plus symbol to see them show up here
                                        """
                }else{
                    nullMessage.text? = """
                                        There are no machines connected to the app at the moment.
                                        This could be due to a loss of connection to the machine server
                                        
                                        try reloading the page
                                        contact the dev team if the issue persists
                                        """
                }
            }
            
        }
    }
    @IBAction func reloadButton(_ sender: UIButton) {
        requestMachineData()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        //if changes were made, push to the server
        if starting_watchlist != def.array(forKey: "MachineWatchlist") as? [String] ?? [String]() {
            print("all changes were sent to the server")
            push_to_server()
        }
    }
    
}
///This struct is what the request machine data function conforms the data to
///each of these variables is the exact name of an entry in the json file that the fetch request receives and the variable type is the same as well
///this is what allows the JSONDecoder to push the data into this nice struct
///If new entries are needed to be added for either the filter page or displaying on the expanded view if must be added to here in the same format
///The struct will still work if the JSON has more entries than the struct, the JSON decoder will just ignore them
struct MachineData : Decodable {
    let machineSer : String
    let machineNum : Int
    let manufacturer : String
    let model : String
    let latheClass : String
    let machineArea : String
    let running_var : Bool
    let code : Int
    let description : String
    let up_time : String
}


func time_since_update(inp : String) -> [Int] {

    let noDec = String(inp.prefix(19))

    let pd = noDec + " -0000"
    var pastDate : Date?
    
    //pretty much just sets the date formatter up to properly
    let dateFormatter = DateFormatter()
    //dateFormatter.locale = Locale(identifier: "en_US_POSIX")
    dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss ZZZZZ"
    dateFormatter.timeZone = TimeZone(secondsFromGMT: -18000)
    
    if let date: Date = dateFormatter.date(from: pd) {

        pastDate = date
        let today = Date()
        let cal = Calendar.current
        let components = cal.dateComponents([.hour,.minute,.second], from: pastDate!, to: today)
        let diff = components
        return [diff.hour!,diff.minute!,diff.second!]
    }else{
        print("there was an error formatting the timestamp of the machine")
        return [-1,-1,-1]
    }
    
}
