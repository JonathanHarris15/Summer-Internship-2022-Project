//
//  UserViewController.swift
//  iParr Status Viewer
//
//  Created by Jonathan Harris on 6/28/22.
//

import UIKit

class UserViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet weak var usernameLabel: UILabel!
    @IBOutlet weak var notificationTypeSwitch: UISegmentedControl!
    @IBOutlet var errorFilterTable : UITableView!
    var machines = [MachineData]()
    var selectedRows = [Int]()
    let def = UserDefaults.standard
    override func viewDidLoad() {
        super.viewDidLoad()
        errorFilterTable.dataSource = self
        errorFilterTable.delegate = self
        let initial = def.string(forKey: "notPref") ?? "all"
        if initial == "watch" {
            notificationTypeSwitch.selectedSegmentIndex = 1
        }else{
            notificationTypeSwitch.selectedSegmentIndex = 0
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return errors.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "errorFilter", for: indexPath)
        if selectedRows.contains(indexPath.row) {
            cell.imageView!.image = UIImage.init(systemName: "circle.inset.filled")
        }else{
            cell.imageView!.image = UIImage.init(systemName: "circle")
        }
        cell.textLabel?.text = errors[indexPath.row]
        return  cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath,animated: true)
        if selectedRows.contains(indexPath.row) {
            selectedRows.removeAll(where: {$0 == indexPath.row})
        }else{
            selectedRows.append(indexPath.row)
        }
        def.set(selectedRows, forKey: "notifyingErrors")
        errorFilterTable.reloadRows(at: [indexPath], with: .automatic)
    }
    @IBAction func switchWasUsed(_ sender: UISegmentedControl) {
        if notificationTypeSwitch.selectedSegmentIndex == 0{
            def.set("all", forKey: "notPref")
        }else{
            def.set("watch", forKey: "notPref")
        }
    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}


let errors = [
    "Check Probe",
    "Probe Collision",
    "Part Not Found",
    "iPAR Failure",
    "Max X Runout",
    "Max Z Runout",
    "Mandatory Part Inspection",
    "Part out of Tolerance",
    "Recalibrate Probe",
    "Add Coolant",
    "X Wear Offset Limit",
    "Z Wear Offset Limit",
    "Password Failed",
    "Check Raw Material",
    "Check Insert",
    "Operator Requires Assistance",
    "All Systems Go",
    "Auto Door Failure",
    "Robot Not Ready",
    "Check Part",
    "Install Probe Cover",
    "Part Counter was Altered",
    "Request Coolant (From Maintenance)"
]
