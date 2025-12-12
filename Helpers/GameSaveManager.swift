//
//  GameSaveManager.swift
//  Swap It
//
//  Created by Andrew Mascolo on 8/18/23.
//

import Foundation

class GameSaveManager {
	func setContinueGame(level: Int, gameType: GameType, selectedBundle: String) {
		let userDefaults = UserDefaults.standard
		let customSettingsData = GameSettings(startingLevel: level, gameType: gameType, selectedBundle: selectedBundle).toData()
		userDefaults.set(customSettingsData, forKey: "continueGameData")
		userDefaults.synchronize()
	}
	
	func checkForContinueGame() -> (Int, GameType, String)? {
		let userDefaults = UserDefaults.standard
		guard let continueGameData = userDefaults.value(forKey: "continueGameData") as? Data else { return nil }
		
		do {
			let gameSettings = try JSONDecoder().decode(GameSettings.self, from: continueGameData)
			return (gameSettings.startingLevel, gameSettings.gameType, gameSettings.selectedBundle)
		} catch {
			print(error)
		}
		
		return nil
	}
	
	func hasSavedGame() -> Bool {
		let userDefaults = UserDefaults.standard
		return userDefaults.value(forKey: "continueGameData") != nil
	}
	
	func clearContinueGame() {
		let userDefaults = UserDefaults.standard
		userDefaults.removeObject(forKey: "continueGameData")
		userDefaults.synchronize()
	}
}
