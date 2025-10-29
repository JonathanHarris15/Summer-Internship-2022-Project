//
//  MachineTableViewCell.swift
//  Tables and UI Test
//
//  Created by Jonathan Harris on 6/13/22.
//

import UIKit

class MachineTableViewCell: UITableViewCell, UITextFieldDelegate {

    
    @IBOutlet weak var machLabel: UILabel!
    @IBOutlet weak var machStatus: UITextView!
    @IBOutlet weak var machStatusImage: UIImageView!
    @IBOutlet weak var addToListButton: UIButton!
    @IBOutlet weak var edit: UIButton!
    @IBOutlet weak var nameChangeFeild: UITextField!
    var pairedMachine: MachineData? //this is set in the view controller
    let def = UserDefaults.standard
    var ParentViewController : ViewController?
    
    
    override func awakeFromNib() {
        nameChangeFeild.attributedPlaceholder = NSAttributedString(string: "New Name",
                                                                   attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray])
        super.awakeFromNib()
        nameChangeFeild.delegate = self
        machLabel.isHidden = false
        nameChangeFeild.isHidden = true
    }
    
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        nameChangeFeild.endEditing(true)
        return false
    }
    
    //This is what happens when the user hits enter
    @IBAction func feildHasChanged(_ sender: Any) {
        let oldList = def.array(forKey: "MachineNames") as? [[String]] ?? [[String]]()
        if nameChangeFeild.text! != "" {
            let tempList : [[String]] = oldList.filter { $0.contains(pairedMachine!.machineSer) == false}
            machLabel.text! = nameChangeFeild.text!;
            nameChangeFeild.text! = machLabel.text!
            machLabel.isHidden = !machLabel.isHidden
            nameChangeFeild.isHidden = !nameChangeFeild.isHidden
            let newList = tempList + [[pairedMachine?.machineSer, machLabel.text!]]
            def.set(newList, forKey: "MachineNames")
            print(def.array(forKey: "MachineNames") as? [[String]] ?? [[String]]())
            
        }else{
            let newList : [[String]] = oldList.filter { $0.contains(pairedMachine!.machineSer) == false}
            def.set(newList, forKey: "MachineNames")
            print(def.array(forKey: "MachineNames") as? [[String]] ?? [[String]]())
            machLabel.text! = "Machine #\(pairedMachine?.machineSer ?? "???")"
            machLabel.isHidden = !machLabel.isHidden
            nameChangeFeild.isHidden = !nameChangeFeild.isHidden
        }

    }
    
    func update_icon (mac: MachineData){
        let check = def.array(forKey: "MachineWatchlist") as? [String] ?? [String]()
        if check.contains(mac.machineSer){
            addToListButton.setTitle("-", for: .normal)
        }else{
            addToListButton.setTitle("+", for: .normal)
        }
    }
    
    @IBAction func editButton(_ sender: UIButton) {
        nameChangeFeild.text! = ""
        machLabel.isHidden = !machLabel.isHidden
        nameChangeFeild.isHidden = !nameChangeFeild.isHidden
    }
    
    @IBAction func WatchlistButton(_ sender: UIButton) {
        
        let oldList = def.array(forKey: "MachineWatchlist") as? [String] ?? [String]()
        if oldList.contains(pairedMachine!.machineSer) {
            let newList : [String] = oldList.filter { $0 != pairedMachine?.machineSer}
            def.set(newList, forKey: "MachineWatchlist")
            print(pairedMachine!.machineSer + " has been removed from the watchlist")
            addToListButton.setTitle("+", for: .normal)
        }else{
            let newList : [String] = oldList + [pairedMachine!.machineSer]
            def.set(newList, forKey: "MachineWatchlist")
            print(pairedMachine!.machineSer + " has been added to the watchlist")
            addToListButton.setTitle("-", for: .normal)
        }
        ParentViewController?.reload_the_data()
        ParentViewController?.tableView.reloadData()
        
    }

}
