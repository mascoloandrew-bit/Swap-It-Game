//
//  GameSettings.swift
//  Swap It
//
//  Created by Andrew Mascolo on 8/17/23.
//

import Foundation

class GameSettings: Codable {
	var startingLevel: Int = 1
	var gameType: GameType = .easyMode
	var selectedBundle: String = "None"
	
	enum CodingKeys: CodingKey {
		case startingLevel
		case gameType
		case selectedBundle
	}
	
	init(startingLevel: Int, gameType: GameType, selectedBundle: String = "None") {
		self.startingLevel = startingLevel
		self.gameType = gameType
		self.selectedBundle = selectedBundle
	}
	
	required init(from decoder: Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.startingLevel = try container.decode(Int.self, forKey: .startingLevel)
		self.gameType = try container.decode(GameType.self, forKey: .gameType)
		self.selectedBundle = try container.decode(String.self, forKey: .selectedBundle)
	}
	
	func encode(to encoder: Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(self.startingLevel, forKey: .startingLevel)
		try container.encode(self.gameType, forKey: .gameType)
		try container.encode(self.selectedBundle, forKey: .selectedBundle)
	}
	
	func toData() -> Data? {
		return try? JSONEncoder().encode(self)
	}
}
