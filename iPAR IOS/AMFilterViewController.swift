//
//  AMFilterViewController.swift
//  iParr Status Viewer
//
//  Created by Jonathan Harris on 6/14/22.
//

import UIKit

class AMFilterViewController: UIViewController, UITableViewDelegate, UITableViewDataSource{

   
    @IBOutlet weak var filterTable: UITableView!
    var machData = [MachineData]()
    var unsortedFilterTypes = [String : [String]]()
    var selectedRows = [[Int] : String]()//this helps us find the location of the selected row and the name of it for sorting through later in the machines tab
    var parentView : ViewController?
    var sortedFilterTypes : [Dictionary<String, [String]>.Element] = []
    override func viewDidLoad() {
        super.viewDidLoad()
        filterTable.dataSource = self
        filterTable.delegate = self
        populateFilterTypes()
    }
    
    
    @IBAction func clrFilter(_ sender: UIButton) {
        selectedRows = [[Int] : String]()
        parentView?.receiveData(data: selectedRows)
        filterTable.reloadData()
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return sortedFilterTypes.count
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return sortedFilterTypes[section].value.count
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if selectedRows.keys.contains([indexPath.section, indexPath.row]) {
            selectedRows.removeValue(forKey: [indexPath.section, indexPath.row])
        }else{
            selectedRows[[indexPath.section, indexPath.row]] = sortedFilterTypes[indexPath.section].value[indexPath.row]
        }
        parentView?.receiveData(data: selectedRows)
        tableView.reloadRows(at: [indexPath], with: .automatic)
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text = sortedFilterTypes[indexPath.section].value[indexPath.row]
        if selectedRows.keys.contains([indexPath.section, indexPath.row]) {
            cell.imageView!.image = UIImage.init(systemName: "circle.inset.filled")
        }else{
            cell.imageView!.image = UIImage.init(systemName: "circle")
        }
        return cell
    }
    
    
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return sortedFilterTypes[section].key
    }
    func populateFilterTypes(){
        ///bassically this is just pulling the first machine in machData to look at all of the elements and add them to the Dictionary with the values of the machine
        ///I am doing this because I dont want to assign keys with no data because swift is annoying and it is much easier to deal with containers that are already popluated
        let sectionSetMach = machData[0]
        unsortedFilterTypes["Manufacturer"] = [sectionSetMach.manufacturer]//This is an array so its easy to append data when we start looping through all the machines
        unsortedFilterTypes["Model"] = [sectionSetMach.model]
        unsortedFilterTypes["Lathe Class"] = [sectionSetMach.latheClass]
        unsortedFilterTypes["Machine Area"] = [sectionSetMach.machineArea]//should be pretty self explanatory to add a new filter type section
        ///Now that this is populated with all the keys and at least one value each we can itterate through all the machines and populate the keys
        ///yet again this is pretty self explanatory to add new filter sections
        for mach in machData {
            if unsortedFilterTypes["Manufacturer"]!.contains(mach.manufacturer) == false {
                if let x = unsortedFilterTypes["Manufacturer"] {
                    let y = x + [mach.manufacturer]
                    unsortedFilterTypes["Manufacturer"] = y
                }
            }
            if unsortedFilterTypes["Model"]!.contains(mach.model) == false {
                if let x = unsortedFilterTypes["Model"] {
                    let y = x + [mach.model]
                    unsortedFilterTypes["Model"] = y
                }
            }
            if unsortedFilterTypes["Lathe Class"]!.contains(mach.latheClass) == false {
                if let x = unsortedFilterTypes["Lathe Class"] {
                    let y = x + [mach.latheClass]
                    unsortedFilterTypes["Lathe Class"] = y
                }
            }
            if unsortedFilterTypes["Machine Area"]!.contains(mach.machineArea) == false {
                if let x = unsortedFilterTypes["Machine Area"] {
                    let y = x + [mach.machineArea]
                    unsortedFilterTypes["Machine Area"] = y
                }
            }
        }
        sortedFilterTypes = unsortedFilterTypes.sorted(by: {$0.0 < $1.0})
        print(sortedFilterTypes)
    }
    
}
