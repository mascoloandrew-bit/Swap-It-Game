//
//  HighScoreCell.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/10/23.
//

import UIKit

class HighScoreCell: UITableViewCell {

	@IBOutlet weak var playerNameLabel: PaddingLabel!
	@IBOutlet weak var levelLabel: PaddingLabel!
	@IBOutlet weak var scoreLabel: PaddingLabel!
	@IBOutlet var allLabels: [PaddingLabel]!
	@IBOutlet weak var dividerBar: UIView!
	
	override func awakeFromNib() {
        super.awakeFromNib()
		let fontSize: CGFloat = 22
		self.backgroundColor = UIColor.gray.withAlphaComponent(0.4)
		self.dividerBar?.backgroundColor = .lightGray.withAlphaComponent(0.5)
		self.allLabels?.forEach({
			label in
			label.font = UIFont(descriptor: .init(name: "Marker Felt Wide", size: fontSize), size: fontSize)
			label.textColor = .white
		})
		self.layer.cornerRadius = 10
    }

	func update(obj: HighScoreObject) {
		self.playerNameLabel.text = obj.name
		
		switch obj.type {
			case .easyMode, .hardMode, .timeAttack(_):
				levelLabel.text = obj.level.description
				
			case .limitBreaker(_):
				levelLabel.text = String(format: "%02d:%02d", obj.time / 60, obj.time % 60)
		}
		
		self.scoreLabel.text = obj.getScore()
	}
	
	func emptyAll() {
		self.playerNameLabel.text = ""
		self.levelLabel.text = ""
		self.scoreLabel.text = ""
	}
}
