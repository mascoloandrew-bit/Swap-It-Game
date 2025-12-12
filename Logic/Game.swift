//
// Game.swift
// Swap It
//
// Created by Andrew Mascolo on 5/6/23.
//

import UIKit

class Game {
	var gameType: GameType = .easyMode
	var level = 0 {
		didSet {
			//levelLabel?.text = "Level - \(level)"
			updateRowsAndColumns()
		}
	}
	var rows = 3 {
		didSet {
			gameOverRows = rows - 1
		}
	}
	var cols = 3 {
		didSet {
			gameOverCols = cols - 1
		}
	}
	var playerGridArray: [[Block]] = []
	var computerGridArray: [[Block]] = []
	var gameOverRows = 0
	var gameOverCols = 0
	var isGameOver = true
	var score = 0 {
		didSet {
			//scoreLabel?.text = "Score: \(String(format: "%07d",score))"
		}
	}
	var scoreMultiplier = 1
	var fromIndex: IndexPath? {
		didSet {
			//			guard let fromIndex = fromIndex else { return }
			//			if let cell = playerGrid.cellForItem(at: fromIndex) {
			//				cell.contentView.layer.borderColor = UIColor.black.cgColor
			//				cell.contentView.layer.borderWidth = 3
			//			}
		}
		
		willSet {
			//			if newValue == nil && fromIndex != nil {
			//				if let cell = playerGrid.cellForItem(at: fromIndex!) {
			//					cell.contentView.layer.borderColor = UIColor.white.cgColor
			//					cell.contentView.layer.borderWidth = 1
			//				}
			//			}
		}
		
	}
	var toIndex: IndexPath? {
		didSet {
			//			guard let toIndex = toIndex else { return }
			//			if let cell = playerGrid.cellForItem(at: toIndex) {
			//				cell.contentView.layer.borderColor = UIColor.black.cgColor
			//				cell.contentView.layer.borderWidth = 3
			//			}
		}
		
		willSet {
			//			if newValue == nil && toIndex != nil {
			//				if let cell = playerGrid.cellForItem(at: toIndex!) {
			//					cell.contentView.layer.borderColor = UIColor.white.cgColor
			//					cell.contentView.layer.borderWidth = 1
			//				}
			//			}
		}
	}
	var moves = 0 {
		didSet {
			//movesLabel?.text = "Moves: \(moves)"
		}
	}
	var timeRemaining: Int = 59 {
		didSet {
			//timeRemainingLabel?.text = "Time Remaining: \(timeRemaining)"
			
			switch self.timeRemaining {
				case 30...59:
					//self.timeRemainingLabel?.textColor = .green
					self.scoreMultiplier = 3
					
				case 10...29:
					//self.timeRemainingLabel?.textColor = .orange
					self.scoreMultiplier = 2
					
				case 0...9:
					//self.timeRemainingLabel?.textColor = .red
					self.scoreMultiplier = 1
					
				default: break
			}
		}
	}
	var timer = Timer()
	func updateRowsAndColumns() {
		switch gameType {
			case .easyMode:
				if level > 1 && (level % 5 == 0) {
					rows += 1
					cols += 1
				}
			case .hardMode:
				if level > 1 && (level % 4 == 0) {
					rows += 1
				}
				
				if level > 1 && (level % 7 == 0) {
					cols += 1
				}
				
			case .timeAttack: break
			case .limitBreaker: break
		}
		
	}
	
}
