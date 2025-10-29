//
//  LoginViewController.swift
//  Tables and UI Test
//
//  Created by Jonathan Harris on 6/13/22.
//

import UIKit

class LoginViewController: UIViewController {
    @IBOutlet var loginButton : UIButton!
    @IBOutlet weak var UsernameTextfield: UITextField!
    @IBOutlet weak var PasswordTextfield: UITextField!
    override func viewDidLoad() {
        super.viewDidLoad()
        UsernameTextfield.attributedPlaceholder = NSAttributedString(string: "Username",
                                                                   attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray])
        PasswordTextfield.attributedPlaceholder = NSAttributedString(string: "Password",
                                                                   attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray])
    }
    
    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool {
        if UsernameTextfield.text == "" && PasswordTextfield.text == ""{
            return true
        }
        return false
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
