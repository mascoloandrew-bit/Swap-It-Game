//
//  GameDelegate.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/7/23.
//

import UIKit

protocol GameDelegate {
	func updateUI()
	func updateTimer()
	func updateTimeRemainingColor(_ color: UIColor)
	func updateScore()
	func reloadGrid()
}
