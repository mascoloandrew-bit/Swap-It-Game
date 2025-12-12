//
//  GameType.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/6/23.
//

import Foundation

enum GameType: Codable {
	case easyMode
	case hardMode
	case timeAttack(minutes: Int)
	case limitBreaker(level: Int)
	
	var name: String {
		switch self {
			case .easyMode: return "Easy"
			case .hardMode: return "Hard"
			case .timeAttack(_): return "Time Attack!"
			case .limitBreaker(_): return "Limit Breaker"
		}
	}
	
	var timeAttackMinutes: Int {
		switch self {
			case .timeAttack(let minuteLevel): return minuteLevel * 60
			default: return 60
		}
	}
	
	var timeAttackMinuteLevel: Int {
		switch self {
			case .timeAttack(let minuteLevel): return minuteLevel
			default: return 1
		}
	}
	
	var limitBreakerLevel: Int {
		switch self {
			case .limitBreaker(let level): return level * 10
			default: return 10
		}
	}
}
