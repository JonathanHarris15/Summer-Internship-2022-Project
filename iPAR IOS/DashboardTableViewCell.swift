//
//  DashboardTableViewCell.swift
//  iParr Status Viewer
//
//  Created by Jonathan Harris on 6/28/22.
//

import UIKit

class DashboardTableViewCell: UITableViewCell {

    @IBOutlet weak var statusImage: UIImageView!
    @IBOutlet weak var statusDescription: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
