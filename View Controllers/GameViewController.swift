//
//  GameViewController.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/5/23.
//	Version: 1.3

import UIKit
import AVFoundation

class GameViewController: UIViewController {
	@IBOutlet weak var backgroundView: UIImageView!
	@IBOutlet weak var gridStack: UIStackView!
	@IBOutlet weak var playerGrid: UICollectionView!
	@IBOutlet weak var computerGrid: UICollectionView!
	@IBOutlet weak var levelLabel: PaddingLabel! {
		didSet {
			levelLabel?.addBorder()
		}
	}
	@IBOutlet weak var movesLabel: PaddingLabel! {
		didSet {
			movesLabel?.addBorder()
		}
	}
	@IBOutlet weak var timeRemainingLabel: PaddingLabel! {
		didSet {
			timeRemainingLabel?.addBorder()
		}
	}
	@IBOutlet weak var gameoverView: UIStackView!
	@IBOutlet weak var playerNameTF: UITextField!
	@IBOutlet weak var restartButton: UIButton!
	@IBOutlet weak var nopeButton: UIButton!
	@IBOutlet weak var scoreIncreaseLabel: UILabel! {
		didSet {
			scoreIncreaseLabel?.font = UIFont(descriptor: .init(name: "Marker Felt Wide", size: 12), size: 12)
		}
	}
	@IBOutlet weak var scoreLabel: PaddingLabel! {
		didSet {
			scoreLabel?.addBorder()
		}
	}
	@IBOutlet weak var finalScoreLabel: UILabel!
	@IBOutlet var allLabels: [UILabel]!
	@IBOutlet weak var versionButton: UIButton! {
		didSet {
			guard let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String else { return }
			versionButton.setTitle("Ver. \(version)", for: .normal)
			versionButton.setTitleColor(.lightGray, for: .normal)
			versionButton.titleLabel?.font = .systemFont(ofSize: 10)
		}
	}
	@IBOutlet weak var levelPopup: UILabel! {
		didSet {
			levelPopup.backgroundColor = UIColor(red: 31/255.0, green: 28/255.0, blue: 202/255.0, alpha: 1)
			levelPopup.textColor = .white
			levelPopup.layer.borderWidth = 3
			levelPopup.layer.borderColor = UIColor.white.cgColor
			levelPopup.layer.cornerRadius = 10
			levelPopup.clipsToBounds = true
			levelPopup.adjustsFontSizeToFitWidth = true
		}
	}
	
	@IBOutlet weak var gameOverViewYConstraint: NSLayoutConstraint!
	private var gameSettings: GameSettings!
	
	static func instance(gameSettings: GameSettings?) -> GameViewController {
		let storyboard = UIStoryboard(name: "Main", bundle: Bundle(for: GameViewController.self))
		let vc = storyboard.instantiateViewController(withIdentifier:"gameVC") as! GameViewController
		vc.gameSettings = gameSettings ?? GameSettings(startingLevel: 1, gameType: .easyMode)
		return vc
	}
	
	// Add this to game file
	var gameType: GameType = .easyMode
	var level = 0 {
		didSet {
			switch gameType {
				case .limitBreaker(_):
					levelLabel?.text = "Level - \(level) of \(gameType.limitBreakerLevel)"
				default:
					levelLabel?.text = "Level - \(level)"
			}
			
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
	var isGameOver = true {
		didSet {
			gameoverView?.isHidden = !isGameOver
		}
	}
	var score = 0 {
		didSet {
			updateScoreLabel()
		}
	}
	var scoreMultiplier = 1 {
		didSet {
			updateScoreLabel()
		}
	}
	var fromIndex: IndexPath? {
		didSet {
			guard let fromIndex = fromIndex else { return }
			if let cell = playerGrid.cellForItem(at: fromIndex) {
				cell.contentView.layer.borderColor = UIColor.white.cgColor
				cell.contentView.layer.borderWidth = 3
			}
		}
		
		willSet {
			if newValue == nil && fromIndex != nil {
				if let cell = playerGrid.cellForItem(at: fromIndex!) {
					cell.contentView.layer.borderColor = UIColor.clear.cgColor
					cell.contentView.layer.borderWidth = 1
				}
			}
		}
		
	}
	var toIndex: IndexPath? {
		didSet {
			guard let toIndex = toIndex else { return }
			if let cell = playerGrid.cellForItem(at: toIndex) {
				cell.contentView.layer.borderColor = UIColor.white.cgColor
				cell.contentView.layer.borderWidth = 3
			}
		}
		
		willSet {
			if newValue == nil && toIndex != nil {
				if let cell = playerGrid.cellForItem(at: toIndex!) {
					cell.contentView.layer.borderColor = UIColor.clear.cgColor
					cell.contentView.layer.borderWidth = 1
				}
			}
		}
	}
	var moves = 0 {
		didSet {
			movesLabel?.text = "Moves: \(moves)"
		}
	}
	var timeIncrease = 10
	var defaultTimeRemaining = 59
	var timeRemaining: Int = 0 {
		didSet {
			switch gameType {
				case .easyMode, .hardMode:
					switch self.timeRemaining {
						case 30...59:
							self.timeRemainingLabel?.textColor = .green
							self.scoreMultiplier = 3
							
						case 10...30:
							self.timeRemainingLabel?.textColor = .orange
							self.scoreMultiplier = 2
							
						case 0...10:
							self.timeRemainingLabel?.textColor = .red
							self.scoreMultiplier = 1
							
						default: break
					}
					
				case .timeAttack:
					let timeDividend = timeRemaining / gameType.timeAttackMinuteLevel
					
					switch timeDividend {
						case 30...:
							self.timeRemainingLabel?.textColor = .green
							self.scoreMultiplier = 3
							
						case 10...30:
							self.timeRemainingLabel?.textColor = .orange
							self.scoreMultiplier = 2
							
						case 0...10:
							self.timeRemainingLabel?.textColor = .red
							self.scoreMultiplier = 1
							
						default: break
					}
					
				case .limitBreaker(_):
					self.timeRemainingLabel?.textColor = .green
					self.scoreMultiplier = 3
			}
			updateTimeRemainingLabel()
		}
	}
	var timer = Timer()
	var gameOverTimer = Timer()
	var scoreIncreasedBy = 0 {
		didSet {
			scoreIncreaseLabel.text = "+\(scoreIncreasedBy)"
			scoreIncreaseLabel.alpha = 1
			UIView.animate(withDuration: 2, animations: {
				[weak self] in
				guard let self = self else { return }
				self.scoreIncreaseLabel.alpha = 0
			})
		}
	}
	let soundManager = SoundManager.shared
	let gridBackgroundColor = UIColor(white: 0.55, alpha: 0.85)
	let gameSaveManager = GameSaveManager()
	var isPaused = false {
		didSet {
			playerGrid.isHidden = isPaused
			computerGrid.isHidden = isPaused
		}
	}
	
	override func viewDidLoad() {
		super.viewDidLoad()
		setup()
	}
	override func viewDidAppear(_ animated: Bool) {
		super.viewDidAppear(animated)
		changeOrientation()
		soundManager.startBackgroundSound()
	}
	override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
		super.viewWillTransition(to: size, with: coordinator)
		changeOrientation()
	}
	override func viewLayoutMarginsDidChange() {
		super.viewLayoutMarginsDidChange()
		changeOrientation()
		delay(0.1 ) {
			[weak self] in
			guard let self = self else { return }
			self.playerGrid.reloadData()
			self.playerGrid.setNeedsLayout()
			self.computerGrid.reloadData()
			self.computerGrid.setNeedsLayout()
		}
	}
	override func viewWillDisappear(_ animated: Bool) {
		super.viewWillDisappear(animated)
		soundManager.stopBackgroundSound()
	}
	
	// Basics
	func setup() {
		self.navigationItem.setHidesBackButton(true, animated: true)
		self.navigationItem.leftBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "xmark.app.fill")?.withTintColor(.white),
																style: .done,
																target: self,
																action: #selector(endGame))
		
		self.navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "speaker.wave.2.fill")?.withTintColor(.white),
																 style: .plain,
																 target: self,
																 action: #selector(audioControls(_:)))
		
		self.view.backgroundColor = .clear //AppDelegate.shared.backgroundImage
		backgroundView.image = AppDelegate.shared.imageManager.getAvailableBackgrounds()?.first ?? #imageLiteral(resourceName: "b14")
		backgroundView.contentMode = .scaleToFill
		restartButton.titleLabel?.font = UIFont(descriptor: .init(name: "Marker Felt Wide", size: 30), size: 30)
		restartButton.backgroundColor = UIColor.link
		restartButton.setTitleColor(.white, for: .normal)
		restartButton.layer.cornerRadius = 10
		
		nopeButton.titleLabel?.font = UIFont(descriptor: .init(name: "Marker Felt Wide", size: 22), size: 22)
		nopeButton.backgroundColor = .red
		nopeButton.setTitleColor(.white, for: .normal)
		nopeButton.layer.cornerRadius = 10
		
		playerNameTF.attributedPlaceholder = NSMutableAttributedString(string: "Enter Your Name!", attributes: [
			NSAttributedString.Key.font: UIFont(descriptor: .init(name: "Marker Felt Wide", size: 22), size: 22),
			NSAttributedString.Key.foregroundColor: UIColor.lightGray
		])
		playerNameTF.delegate = self
		playerNameTF.backgroundColor = .clear
		playerNameTF.font = UIFont(descriptor: .init(name: "Marker Felt Wide", size: 22), size: 22)
		playerNameTF.layer.borderColor = UIColor.white.cgColor
		playerNameTF.layer.borderWidth = 1
		playerNameTF.layer.cornerRadius = 10
		playerNameTF.textColor = .white
		playerNameTF.returnKeyType = .done
		
		scoreLabel.textAlignment = .right
		
		finalScoreLabel.font = UIFont(descriptor: .init(name: "Marker Felt Wide", size: 24), size: 24)
		levelPopup.alpha = 0
		
		self.allLabels.forEach({
			label in
			label.alpha = 1
			label.textColor = .white
			label.font = UIFont(descriptor: .init(name: "Marker Felt Wide", size: 22), size: 22)
		})
		
		[playerGrid, computerGrid].forEach({
			grid in
			grid?.register(BlockCell.self, forCellWithReuseIdentifier: "cell")
			grid?.layer.borderColor = UIColor.white.cgColor
			grid?.layer.borderWidth = 3
			grid?.layer.cornerRadius = 10
			grid?.backgroundColor = gridBackgroundColor
		})
		gameOverCols = cols - 1
		gameOverRows = rows - 1
		startGame()
		updateTimeRemainingLabel()
	}
	func reloadGrid() {
		clearAll() {
			[weak self] in
			guard let self = self else { return }
			self.buildLevel() {
				[self.playerGrid, self.computerGrid].forEach({ $0?.reloadData() })
				
				UIView.animate(withDuration: 0.5, animations: {
					[weak self] in
					guard let self = self else { return }
					self.levelPopup.text = "Level - \(self.level)"
					self.levelPopup.alpha = 1
				}, completion: {
					[weak self] _ in
					guard let self = self else { return }
					
					UIView.animate(withDuration: 2, animations: {
						self.levelPopup.alpha = 0
					}, completion: {
						_ in
						
						self.resetTime()
						self.resetTimer()
					})
				})
				
			}
		}
	}
	func changeOrientation() {
		let isLandscape = self.view.window?.windowScene?.interfaceOrientation.isLandscape ?? false
		if isLandscape {
			gridStack.axis = .horizontal
			gridStack.semanticContentAttribute = .forceRightToLeft
			gridStack.insertArrangedSubview(gridStack.subviews[1], at: 0)
		} else {
			gridStack.axis = .vertical
			gridStack.insertArrangedSubview(gridStack.subviews[1], at: 0)
		}
	}
	
	// Game Setup
	func startGame() {
		finalScoreLabel.textColor = .white
		finalScoreLabel.alpha = 0
		finalScoreLabel.isHidden = true
		playerNameTF.alpha = 0
		playerNameTF.isHidden = true
		restartButton.alpha = 0
		restartButton.isHidden = true
		nopeButton.alpha = 0
		nopeButton.isHidden = true
		allLabels.forEach({ $0.alpha = 1 })
		gameType = gameSettings.gameType
		reset()
		
		//Check saved game
		if [GameType.easyMode.name, GameType.hardMode.name].contains(gameSettings.gameType.name),
		   let savedData = gameSaveManager.checkForContinueGame() {
			gameSettings.startingLevel = savedData.0
			gameSettings.gameType = savedData.1
			BundleManager.shared.selectedBundle = savedData.2
		}
		
		setRowsAndColumns()
		setTimer()
		setLevel()
		reloadGrid()
		soundManager.startBackgroundSound()
	}
	func newLevel() {
		level += 1
		checkInvalidateTimer()
		updateScore()
		reloadGrid()
		
		if [GameType.easyMode.name, GameType.hardMode.name].contains(gameSettings.gameType.name) {
			gameSaveManager.setContinueGame(level: level, gameType: gameSettings.gameType, selectedBundle: BundleManager.shared.selectedBundle ?? "None")
		}
	}
	func buildLevel(completion: (() -> Void)) {
		let blockColors = BlockColors()
		
		for _ in 0..<rows {
			var columns: [Block] = []
			if [GameType.hardMode.name, GameType.limitBreaker(level: 0).name ].contains(gameType.name) {
				for _ in 0..<cols {
					let col = Int(arc4random())
					let color = blockColors.getBlockColor(index: col % cols)
					let image = blockColors.getBlockImage(index: col % cols)
					columns.append(Block(color: color, image: image))
				}
			} else {
				for col in 0..<cols {
					let color = blockColors.getBlockColor(index: col % cols)
					let image = blockColors.getBlockImage(index: col % cols)
					columns.append(Block(color: color, image: image))
				}
			}
			computerGridArray.append(columns.shuffled())
		}
		
		// Shuffle the arrarys
		repeat {
			playerGridArray = computerGridArray.map({ $0.shuffled() }).shuffled()
		} while playerGridArray.difference(from: computerGridArray).count == 0
		
		completion()
	}
	func gameOver() {
		timer.invalidate()
		levelLabel.text = "Game Over"
		
		switch gameType {
			case .limitBreaker(_):
				if level > gameType.limitBreakerLevel {
					finalScoreLabel.text = String(format: "Congratulations!\nYou made it to level %d in %02d:%02d and your score was %07d!", level, timeRemaining / 60, timeRemaining % 60, score)
					soundManager.playSound(.gameWon)
				} else {
					finalScoreLabel.text = "Sorry, but you didn't reach the \(gameType.limitBreakerLevel)th target level"
					soundManager.playSound(.error)
				}
			default:
				finalScoreLabel.text = "You made it to level \(level) and your score was \(String(format: "%07d",score))"
				soundManager.playSound(.error)
		}
		soundManager.stopBackgroundSound()
		
		gameOverTimer = .scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(destroyBlocks), userInfo: nil, repeats: true)
	}
	func setTimer() {
		switch gameType {
			case .easyMode, .hardMode:
				defaultTimeRemaining = 59
				
			case .timeAttack:
				defaultTimeRemaining = gameType.timeAttackMinutes - 1 // 3, 5, 10 minutes
				
			case .limitBreaker:
				defaultTimeRemaining = 0
		}
	}
	func setLevel() {
		guard gameSettings.startingLevel > 1 else { return }
		self.level = 0
		self.timeIncrease = 0
		for _ in 0..<gameSettings.startingLevel {
			self.level += 1
		}
	}
	func setRowsAndColumns() {
		guard level == 1 else { return }
		switch gameType {
			case .easyMode, .timeAttack, .limitBreaker:
				rows = 3
				cols = 3
				
			case .hardMode:
				rows = 4
				cols = 5
		}
	}
	
	// Checks
	func checkInvalidateTimer() {
		switch gameType {
			case .easyMode, .hardMode:
				timer.invalidate()
			case .timeAttack(_), .limitBreaker(_):
				break
		}
		
	}
	func checkIndexes() {
		guard let from = fromIndex, let to = toIndex else { return }
		guard playerGridArray.isEmpty == false else { print("Player Grid is empty"); return }
		guard from != to else { return }
		
		if let fromCell = playerGrid.cellForItem(at: from) {
			fromCell.contentView.layer.borderColor = UIColor.clear.cgColor
			fromCell.contentView.layer.borderWidth = 1
		}
		
		if let toCell = playerGrid.cellForItem(at: to) {
			toCell.contentView.layer.borderColor = UIColor.clear.cgColor
			toCell.contentView.layer.borderWidth = 1
		}
		
		UIView.animate(withDuration: 0.2, animations: {
			[weak self] in
			guard let self = self else { return }
			
			guard
				let fromCell = self.playerGrid.cellForItem(at: from),
				let toCell = self.playerGrid.cellForItem(at: to)
			else { return }
			
			let temp = CGPoint(x: fromCell.center.x, y: fromCell.center.y)
			fromCell.center = CGPoint(x: toCell.center.x, y: toCell.center.y)
			toCell.center = temp
			
			let fCell = self.playerGridArray[from.section][from.row]
			let tCell = self.playerGridArray[to.section][to.row]
			self.playerGridArray[from.section][from.row] = tCell
			self.playerGridArray[to.section][to.row] = fCell
		}, completion: {
			[weak self] _ in
			guard let self = self else { return }
			
			//Reset animations before reloading
			if let fromCell = self.playerGrid.cellForItem(at: from),
			   let toCell = self.playerGrid.cellForItem(at: to) {
				let temp = CGPoint(x: fromCell.center.x, y: fromCell.center.y)
				fromCell.center = CGPoint(x: toCell.center.x, y: toCell.center.y)
				toCell.center = temp
			}
			
			self.soundManager.playSound(.swap)
			self.playerGrid.reloadData()
			self.fromIndex = nil
			self.toIndex = nil
			self.moves += 1
			self.checkForWin()
		})
		
	}
	func checkForWin() {
		guard playerGridArray.difference(from: computerGridArray).count == 0 else { return }
		
		self.checkInvalidateTimer()
		self.soundManager.soundDidFinish = {
			self.newLevel()
			self.soundManager.soundDidFinish = nil
			return
		}
		self.soundManager.playSound(.success)
	}
	
	// Game Reset
	func clearAll(completion: (() -> Void)) {
		fromIndex = nil
		toIndex = nil
		playerGridArray = []
		computerGridArray = []
		moves = 0
		completion()
	}
	func reset(completion: (() -> Void)? = nil) {
		setRowsAndColumns()
		score = 0
		isGameOver = false
		level = 1
		timer.invalidate()
		timeIncrease = 0
		scoreIncreaseLabel.alpha = 0
		navigationItem.leftBarButtonItem?.isHidden = false
		[playerGrid, computerGrid].forEach({
			grid in
			grid?.layer.borderColor = UIColor.white.cgColor
			grid?.backgroundColor = gridBackgroundColor
		})
		clearAll { completion?() }
	}
	func resetTime() {
		switch gameType {
			case .easyMode, .hardMode:
				self.timeRemaining = self.defaultTimeRemaining + self.timeIncrease
				
			case .timeAttack(_):
				guard level == 1 else { return }
				self.timeRemaining = self.defaultTimeRemaining + self.timeIncrease
				
			case .limitBreaker(_):
				break
		}
	}
	func resetTimer() {
		switch gameType {
			case .easyMode, .hardMode:
				if self.playerGridArray.count > 0 {
					self.timer = .scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.updateTime), userInfo: nil, repeats: true)
				} else {
					self.reloadGrid()
				}
				
			case .timeAttack(_), .limitBreaker(_):
				guard level == 1 else { return }
				self.timer = .scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.updateTime), userInfo: nil, repeats: true)
				break
		}
	}
	
	// Game Updates
	@objc func updateTime() {
		let factor = (isPaused ? 0 : 1)
		switch gameType {
			case .easyMode, .hardMode, .timeAttack: // Count Down
				timeRemaining -= factor
				
				if timeRemaining <= 0 {
					isGameOver = true
					gameOver()
				}
				
			case .limitBreaker: // Count up
				timeRemaining += factor
				
				if level > gameType.limitBreakerLevel {
					isGameOver = true
					gameOver()
				}
		}
		
	}
	func updateTimeRemainingLabel() {
		let isLimitBreakerMode = gameType.name == GameType.limitBreaker(level: 0).name
		let str = isLimitBreakerMode ? "Elapsed Time" : "Time Remaining"
		timeRemainingLabel?.text = String(format: "%@: %02d:%02d", str, timeRemaining / 60, timeRemaining % 60)
	}
	func updateScore() {
		scoreIncreasedBy = ((timeRemaining * 10) - (moves * 2) ) * scoreMultiplier
		score += scoreIncreasedBy
	}
	func updateScoreLabel() {
		scoreLabel?.text = "\(gameType.name) – (x\(scoreMultiplier))\nScore: \(String(format: "%07d",score))"
	}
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
				
			case .timeAttack:
				if level > 1 && (level % 5 == 0) {
					rows += 1
					cols += 1
				}
				
			case .limitBreaker:
				if level > 1 && (level % 3 == 0) {
					rows += 1
					cols += 1
				}
		}
		checkTimeIncrease()
	}
	
	func checkTimeIncrease() {
		guard (level / 10) >= 1 && (level % 10 == 0) else { return }
		timeIncrease += 10
	}
	func checkHighScores(gameType: GameType, score: Int) -> Bool {
		let userDefaults = UserDefaults.standard
		let hsData: [Data] = userDefaults.value(forKey: "highScores") as? [Data] ?? []
		let highScores: [HighScoreObject] = hsData.compactMap { try? JSONDecoder().decode(HighScoreObject.self, from: $0) }
		let highScoreType = highScores.filter({$0.type.name == gameType.name})
		guard score > 0 else { return false }
		if highScoreType.isEmpty { return true }
		return (highScoreType.compactMap({$0.score}).max() ?? 0) < score
	}
	
	func updateHighScores(with newHighScore: HighScoreObject) {
		let userDefaults = UserDefaults.standard
		let hsData: [Data] = userDefaults.value(forKey: "highScores") as? [Data] ?? []
		var highScores: [HighScoreObject] = hsData.compactMap { try? JSONDecoder().decode(HighScoreObject.self, from: $0) }
		highScores.append(newHighScore)
		userDefaults.set(highScores.compactMap({ $0.toData }), forKey: "highScores")
		userDefaults.synchronize()
	}
	
	// UI
	@objc func destroyBlocks() {
		self.fromIndex = nil
		self.toIndex = nil
		guard self.gameOverRows < self.playerGridArray.count else { return }
		guard self.gameOverCols < self.playerGridArray[self.gameOverRows].count else { return }
		
		self.playerGridArray[self.gameOverRows][self.gameOverCols].clear()
		self.computerGridArray[self.gameOverRows][self.gameOverCols].clear()
		
		let indexPath = IndexPath(row: self.gameOverCols, section: self.gameOverRows)
		self.playerGrid.reloadItems(at: [indexPath])
		self.computerGrid.reloadItems(at: [indexPath])
		self.gameOverCols -= 1
		
		if self.gameOverCols < 0 {
			self.gameOverCols = self.cols - 1
			self.gameOverRows -= 1
		}
		
		if self.gameOverRows < 0 {
			self.gameOverTimer.invalidate()
			self.gameOverRows = self.rows - 1
			self.gameOverCols = self.cols - 1
			switch gameType {
				case .limitBreaker(_):
					if level < gameType.limitBreakerLevel {
						self.playerNameTF.isHidden = true
					} else {
						fallthrough
					}
				default:
					self.playerNameTF.isHidden = !checkHighScores(gameType: gameType, score: score)
			}
			
			UIView.animate(withDuration: 2, animations: {
				[weak self] in
				guard let self = self else { return }
				self.navigationItem.leftBarButtonItem?.isHidden = true
				self.finalScoreLabel.isHidden = false
				self.finalScoreLabel.alpha = 1
				self.playerNameTF.alpha = 1
				self.restartButton.isHidden = false
				self.restartButton.alpha = 1
				self.nopeButton.isHidden = false
				self.nopeButton.alpha = 1
				self.playerGrid?.backgroundColor = UIColor.clear
				self.playerGrid?.layer.borderColor = UIColor.clear.cgColor
				
				self.computerGrid?.backgroundColor = UIColor.clear
				self.computerGrid?.layer.borderColor = UIColor.clear.cgColor
				self.allLabels.forEach({ $0.alpha = 0 })
			})
		}
	}
	@objc func endGame() {
		isGameOver = true
		gameOver()
	}
	@objc func audioControls(_ sender: UIBarButtonItem) {
		let audioController = AudioController.instance(currentSong: soundManager.currentSongTitle)
		audioController.delegate = self
		audioController.modalPresentationStyle = .overFullScreen
		audioController.sfxVolume = Int(soundManager.soundEffectsVolume * 10.0)
		audioController.musicVolume = Int(soundManager.backgroundSoundVolume * 10.0)
		audioController.onDismiss = {
			[weak self] in
			self?.isPaused = false
		}
		self.present(audioController, animated: true)
		isPaused = true
	}
	
	@IBAction func restartWasPressed(_ sender: Any) {
		playerNameTF.endEditing(true)
		startGame()
	}
	@IBAction func nopeWasPressed(_ sender: UIButton) {
		playerNameTF.endEditing(true)
		reset() {
			[weak self] in
			self?.navigationController?.popViewController(animated: true)
		}
	}
	@IBAction func versionWasPressed(_ sender: UIButton) {
		let storyboard = UIStoryboard(name: "Main", bundle: Bundle(for: VersionViewController.self))
		let vc = storyboard.instantiateViewController(withIdentifier:"versionVC") as! VersionViewController
		vc.modalPresentationStyle = .formSheet
		vc.preferredContentSize = .init(width: 600, height: 500)
		self.present(vc, animated: true)
	}
}

extension GameViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
	func numberOfSections(in collectionView: UICollectionView) -> Int {
		return rows
	}
	
	func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
		return cols
	}
	
	func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
		let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath) as! BlockCell
		let section = indexPath.section
		let item = indexPath.item
		guard playerGridArray.count > 0 && computerGridArray.count > 0 else { return cell }
		cell.backgroundColor = .clear
		
		switch collectionView {
			case playerGrid:
				cell.block = playerGridArray[section][item]
				
			case computerGrid:
				cell.block = computerGridArray[section][item]
				
			default: return cell
		}
		cell.setNeedsDisplay()
		
		if cell.contentView.backgroundColor == .clear {
			cell.contentView.layer.borderColor = UIColor.clear.cgColor
		}
		
		return cell
	}
	
	func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
		let cSize = collectionView.frame.size
		let width = (cSize.width / CGFloat(cols)) - 1
		let height = (cSize.height / CGFloat(rows)) - 1
		return CGSize(width: width, height: height)
	}
	
	func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
		guard isGameOver == false else { return }
		
		guard playerGrid == collectionView else { return }
		defer { checkIndexes(); checkForWin() }
		
		if fromIndex == nil {
			fromIndex = indexPath
			soundManager.playSound(.selected)
			return
		}
		
		if fromIndex == indexPath {
			fromIndex = nil
			toIndex = nil
			soundManager.playSound(.deselected)
			return
		}
		
		if toIndex == nil {
			toIndex = indexPath
			soundManager.playSound(.selected)
			return
		}
		
	}
}

extension GameViewController: UITextFieldDelegate {
	func textFieldShouldReturn(_ textField: UITextField) -> Bool {
		textField.endEditing(true)
		return true
	}
	
	func textFieldDidBeginEditing(_ textField: UITextField) {
		gameOverViewYConstraint.constant = -40
	}
	
	func textFieldDidEndEditing(_ textField: UITextField, reason: UITextField.DidEndEditingReason) {
		switch gameType {
			case .easyMode, .hardMode, .timeAttack(_):
				updateHighScores(with: HighScoreObject(name: textField.text ?? "John Doe", type: gameType, level: level, score: score, time: timeRemaining))
				
			case .limitBreaker(_):
				if level > gameType.limitBreakerLevel {
					updateHighScores(with: HighScoreObject(name: textField.text ?? "John Doe", type: gameType, level: level, score: score, time: timeRemaining))
				}
		}
		
		gameOverViewYConstraint.constant = 0
	}
}

extension GameViewController: AudioControllerDelegate {
	func nextSongPressed(_ sender: AudioController) {
		soundManager.playNextSong()
	}
	
	func prevSongPressed(_ sender: AudioController) {
		soundManager.playPreviousSong()
	}
	
	func volumnChanged(_ sender: AudioController, sfxVolume: Int, musicVolume: Int) {
		print(sfxVolume, musicVolume)
		soundManager.soundEffectsVolume = Float(Double(sfxVolume) / 10.0)
		soundManager.backgroundSoundVolume = Float(Double(musicVolume) / 10.0)
	}
	
	func shuffleWasChanged(_ sender: AudioController, isOn: Bool) {
		soundManager.shuffleSongs = isOn
	}
	
	func getCurrentSongTitle(_ sender: AudioController) -> String {
		return soundManager.currentSongTitle
	}
}
