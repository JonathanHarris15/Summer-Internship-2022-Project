//
//  InterfaceController.swift
//  iPAR Watch WatchKit Extension
//
//  Created by Jonathan Harris on 8/8/22.
//

import WatchKit
import Foundation


class InterfaceController: WKInterfaceController {
    var machines = [MachineData]()
    @IBOutlet weak var table: WKInterfaceTable!
    let def = UserDefaults.standard//access to the local saved data
    @IBOutlet weak var label: WKInterfaceLabel!
    override func awake(withContext context: Any?) {
        // Configure interface objects here.
    }
    
    override func willActivate() {
        requestMachineData()
        //label.setText(get_url)
    }
    func requestMachineData(){
        machines = [MachineData]()
        let url = get_url
        print(get_url)
        URLSession.shared.dataTask(with: URL(string: url)!, completionHandler: {data, response, error in
            //validation
            guard let data = data, error == nil else {
                print("something went wrong")
                return
            }

            //convert data to object
            let json : [MachineData] = try! JSONDecoder().decode([MachineData].self, from: data)

            self.machines.append(contentsOf: json)
            
            DispatchQueue.main.async { [self] in
                table.setNumberOfRows(machines.count, withRowType: "RowController")
                for i  in 0...machines.count-1 {
                    let row = table.rowController(at: i) as! RowController
                    row.label.setText(machines[i].machineSer)
                    row.image.setImage(UIImage(named: "E0"))
                    if machines[i].running_var {
                        row.image.setImage(UIImage(named: "E20"))
                    }else{
                        row.image.setImage(UIImage(named: "E\(machines[i].code)"))
                    }

                }
            }
            
        }).resume()
        
    }
    override func didDeactivate() {
        // This method is called when watch view controller is no longer visible
    }

}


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
