//
//  HighScoreHeaderCell.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/10/23.
//

import UIKit

class HighScoreHeaderCell: UITableViewCell {

	@IBOutlet weak var playerNameLabel: PaddingLabel!
	@IBOutlet weak var gameTypeLabel: PaddingLabel!
	@IBOutlet weak var levelLabel: PaddingLabel!
	@IBOutlet weak var scoreLabel: PaddingLabel!
	@IBOutlet var allLabels: [PaddingLabel]!
	@IBOutlet weak var dividerBar: UIView!
	
	var gameType: GameType = .easyMode {
		didSet {
			switch gameType {
				case .easyMode, .hardMode, .timeAttack(_):
					levelLabel.text = "Level"
				case .limitBreaker(_):
					levelLabel.text = "Time"
			}
		}
	}
	
	override func awakeFromNib() {
        super.awakeFromNib()
		let fontSize: CGFloat = 30
		self.backgroundColor = .lightGray
		self.dividerBar?.backgroundColor = .systemOrange
		self.allLabels?.forEach({
			label in
			label.font = UIFont(descriptor: .init(name: "Marker Felt Wide", size: fontSize), size: fontSize)
			label.textColor = .white
		})
		self.layer.cornerRadius = 10
    }
}
