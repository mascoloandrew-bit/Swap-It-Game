//
//  HighScoreObject.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/10/23.
//

import Foundation

struct HighScoreObject: Codable {
	let name: String
	let type: GameType
	let level: Int
	let score: Int
	let time: Int
	
	func getScore() -> String {
		return String(format: "%07d", score)
	}
	
	enum CodingKeys: CodingKey {
		case name
		case type
		case level
		case score
		case time
	}
	
	init(name: String, type: GameType, level: Int, score: Int, time: Int) {
		self.name = name
		self.type = type
		self.level = level
		self.score = score
		self.time = time
	}
	
	init(from decoder: Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.name = try container.decode(String.self, forKey: .name)
		self.type = try container.decode(GameType.self, forKey: .type)
		self.level = try container.decode(Int.self, forKey: .level)
		self.score = try container.decode(Int.self, forKey: .score)
		self.time = try container.decode(Int.self, forKey: .time)
	}
	
	func encode(to encoder: Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(self.name, forKey: .name)
		try container.encode(self.type, forKey: .type)
		try container.encode(self.level, forKey: .level)
		try container.encode(self.score, forKey: .score)
		try container.encode(self.time, forKey: .time)
	}
	
	var toData: Data? {
		return try? JSONEncoder().encode(self)
	}
}
