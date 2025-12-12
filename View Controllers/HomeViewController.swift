//
//  HomeViewController.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/7/23.
//

import UIKit

class HomeViewController: UIViewController {
	@IBOutlet weak var themeButton: UIButton! {
		didSet {
			themeButton?.menu = UIMenu(children: AppDelegate.shared.imageManager.getMenuActions())
		}
	}
	@IBOutlet weak var themeLabel: UILabel!
	@IBOutlet weak var backgroundView: UIImageView!
	@IBOutlet weak var mainLabel: UILabel!
	
	@IBOutlet weak var newContinueButtonsView: UIStackView!
	@IBOutlet weak var newGameButton: UIButton!
	@IBOutlet weak var continueGameButton: UIButton!
	@IBOutlet weak var backButton: UIButton!
	
	@IBOutlet weak var startButton: UIButton!
	@IBOutlet weak var gameOptionsView: UIStackView!
	@IBOutlet weak var typeSegment: UISegmentedControl!
	@IBOutlet weak var tableView: UITableView!
	
	@IBOutlet weak var typeOptionsStack: UIStackView!
	@IBOutlet weak var typeOptionsHeightConstraint: NSLayoutConstraint!
	
	@IBOutlet weak var easyHardStack: UIView!
	@IBOutlet weak var easyHardPicker: UIPickerView! {
		didSet {
			easyHardPicker?.layer.borderWidth = 1
			easyHardPicker?.layer.borderColor = UIColor.white.cgColor
			easyHardPicker?.layer.cornerRadius = 5
			easyHardPicker?.delegate = self
			easyHardPicker?.dataSource = self
		}
	}
	
	@IBOutlet weak var timeAttackStack: UIView!
	@IBOutlet weak var timeAttackMinuteSegment: UISegmentedControl!
	
	@IBOutlet weak var limitBreakerStack: UIView!
	@IBOutlet weak var limitBreakerSegment: UISegmentedControl!
	
	private var customSettings: GameSettings = GameSettings(startingLevel: 1, gameType: .easyMode)
	
	private var comp1 = 0
	private var comp2 = 1
	
	override func viewDidLoad() {
		super.viewDidLoad()
		self.view.backgroundColor = .clear //AppDelegate.shared.backgroundImage
		backgroundView.image = #imageLiteral(resourceName: "b14")
		backgroundView.contentMode = .scaleToFill
		setup()
	}
	
	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
	
		setSegments()
		checkForContinueGame()
		tableView.reloadData()
	}
	
	func setup() {
		newGameButton.layer.cornerRadius = 10
		continueGameButton.layer.cornerRadius = 10
		backButton.layer.cornerRadius = 10
		
		AppDelegate.shared.imageManager.updateUI = {
			[weak self] in
			guard let self = self else { return }
			self.themeLabel.text = AppDelegate.shared.imageManager.selectedBundle
			self.backgroundView.image = AppDelegate.shared.imageManager.getAvailableBackgrounds()?.first ?? #imageLiteral(resourceName: "b14")
		}
		startButton?.titleLabel?.font = UIFont(descriptor: .init(name: "Marker Felt Wide", size: 43), size: 43)
		startButton?.layer.cornerRadius = 10
		
		setupSegmentTitles()
		typeSegment?.selectedSegmentIndex = 0
		
		switch UIDevice.current.userInterfaceIdiom {
			case .phone:
				typeSegment?.setFontSize(20, color: .white, boldColor: .white, font: UIFont(descriptor: .init(name: "Marker Felt Wide", size: 20), size: 20))
				timeAttackMinuteSegment?.setFontSize(17, color: .white, boldColor: .white, font: UIFont(descriptor: .init(name: "Marker Felt Wide", size: 17), size: 17))
				limitBreakerSegment?.setFontSize(17, color: .white, boldColor: .white, font: UIFont(descriptor: .init(name: "Marker Felt Wide", size: 17), size: 17))
			case .pad:
				typeSegment?.setFontSize(24, color: .white, boldColor: .white, font: UIFont(descriptor: .init(name: "Marker Felt Wide", size: 24), size: 24))
				timeAttackMinuteSegment?.setFontSize(20, color: .white, boldColor: .white, font: UIFont(descriptor: .init(name: "Marker Felt Wide", size: 20), size: 20))
				limitBreakerSegment?.setFontSize(20, color: .white, boldColor: .white, font: UIFont(descriptor: .init(name: "Marker Felt Wide", size: 20), size: 20))
				
			default: break
				// Uh, oh! What could it be?
		}
		
		tableView?.register(UINib(nibName: "HighScoreHeaderCell", bundle: nil), forCellReuseIdentifier: "hsHeaderCell")
		tableView?.register(UINib(nibName: "HighScoreCell", bundle: nil), forCellReuseIdentifier: "hsCell")
		tableView?.allowsSelection = false
		tableView?.sectionHeaderTopPadding = 0
		tableView?.bounces = false
		tableView?.tableFooterView = UIView(frame: .zero)
		
		comp1 = customSettings.startingLevel / 10
		comp2 = customSettings.startingLevel % 10
		if customSettings.startingLevel == 1 {
			comp2 = 0
			easyHardPicker.selectRow(comp2, inComponent: 1, animated: true)
		}
		easyHardPicker.selectRow(comp1, inComponent: 0, animated: true)
		easyHardPicker.selectRow(comp2, inComponent: 1, animated: true)
		
		typeSegment.selectedSegmentIndex = 0
	}
	
	func setSegments() {
		newGameButton.isHidden = false
		continueGameButton.isHidden = false
		backButton.isHidden = true
		
		startButton.isHidden = true
		easyHardStack.isHidden = false
		timeAttackStack.isHidden = true
		limitBreakerStack.isHidden = true
		typeOptionsHeightConstraint.constant = 100
	}
	
	func setupSegmentTitles() {
		typeSegment?.removeAllSegments()
		let types = [
			GameType.easyMode.name,
			GameType.hardMode.name,
			GameType.timeAttack(minutes: 0).name,
			GameType.limitBreaker(level: 0).name
		]
		
		for (i, type) in types.enumerated(){
			typeSegment?.insertSegment(withTitle: type, at: i, animated: false)
		}
		typeSegment?.apportionsSegmentWidthsByContent = true
	}
	
	func checkForContinueGame() {
		if GameSaveManager().hasSavedGame() {
			continueGameButton.isEnabled = true
			newContinueButtonsView.isHidden = false
			gameOptionsView.isHidden = true
		} else {
			newContinueButtonsView.isHidden = true
			continueGameButton.isEnabled = false
			gameOptionsView.isHidden = false
			startButton.isHidden = false
		}
	}
	
	@IBAction func buttonWasPressed(_ sender: UIButton) {
		let gsm = GameSaveManager()
		
		switch sender {
			case newGameButton:
				continueGameButton.isHidden = true
				backButton.isHidden = false
				gameOptionsView.isHidden = false
				startButton.isHidden = false
				easyHardPicker.isUserInteractionEnabled = true
				typeSegment.isEnabled = true
				
				//Add alert for this
				if gsm.hasSavedGame() {
					gsm.clearContinueGame()
				}
				
				customSettings.startingLevel = 1
				easyHardPicker.selectRow(0, inComponent: 0, animated: true)
				easyHardPicker.selectRow(0, inComponent: 1, animated: true)
				easyHardPicker.reloadAllComponents()
				customSettings.gameType = .easyMode
				
			case continueGameButton:
				newGameButton.isHidden = true
				backButton.isHidden = false
				gameOptionsView.isHidden = false
				startButton.isHidden = false
				
				if let savedData = gsm.checkForContinueGame() {
					let comp0Row = savedData.0 / 10
					var comp1Row = savedData.0 % 10
					
					easyHardPicker.selectRow(comp0Row, inComponent: 0, animated: true)
					easyHardPicker.selectRow(comp1Row - 1, inComponent: 1, animated: true)
					easyHardPicker.reloadAllComponents()
					easyHardPicker.isUserInteractionEnabled = false
					typeSegment.selectedSegmentIndex = savedData.1.name == GameType.easyMode.name ? 0 : 1
					typeSegment.isEnabled = false
					typeSegment.setNeedsDisplay()
					
					customSettings.startingLevel = savedData.0
					customSettings.gameType = savedData.1
					BundleManager.shared.selectedBundle = savedData.2
				}
				
			case backButton:
				newGameButton.isHidden = false
				continueGameButton.isHidden = false
				backButton.isHidden = true
				gameOptionsView.isHidden = true
				startButton.isHidden = true
				
			case startButton:
				let vc = GameViewController.instance(gameSettings: customSettings)
				self.navigationController?.pushViewController(vc, animated: true)
				
			default: break
		}
	}
	
	@IBAction func segmentDidChange(_ sender: UISegmentedControl) {
		switch sender {
			case typeSegment:
				easyHardStack.isHidden = true
				timeAttackStack.isHidden = true
				limitBreakerStack.isHidden = true
				typeOptionsHeightConstraint.constant = 44
				easyHardStack.setNeedsDisplay()
				
				switch sender.selectedSegmentIndex {
					case 0:
						customSettings.gameType = .easyMode
						easyHardStack.isHidden = false
						typeOptionsHeightConstraint.constant = 100
						easyHardStack.setNeedsDisplay()
						
					case 1:
						customSettings.gameType = .hardMode
						easyHardStack.isHidden = false
						typeOptionsHeightConstraint.constant = 100
						easyHardStack.setNeedsDisplay()
						
					case 2:
						customSettings.startingLevel = 1
						customSettings.gameType = .timeAttack(minutes: 3)
						timeAttackStack.isHidden = false
						
					case 3:
						customSettings.startingLevel = 1
						customSettings.gameType = .limitBreaker(level: 1)
						limitBreakerStack.isHidden = false
						
					default: customSettings.gameType = .easyMode
				}
				
				tableView.reloadData()
				
			case timeAttackMinuteSegment:
				switch sender.selectedSegmentIndex {
					case 0: customSettings.gameType = .timeAttack(minutes: 3)
					case 1: customSettings.gameType = .timeAttack(minutes: 5)
					case 2: customSettings.gameType = .timeAttack(minutes: 10)
					default: customSettings.gameType = .timeAttack(minutes: 3)
				}
				
			case limitBreakerSegment:
				let level = (sender.selectedSegmentIndex + 1) // cheat for now
				customSettings.gameType = .limitBreaker(level: level)
				
			default: break
		}
	}
	
	func getHighScores() -> [HighScoreObject] {
		let userDefaults = UserDefaults.standard
		let hsData: [Data] = userDefaults.value(forKey: "highScores") as? [Data] ?? []
		
		let highScores: [HighScoreObject] = hsData.compactMap { try? JSONDecoder().decode(HighScoreObject.self, from: $0) }
		
		switch typeSegment.selectedSegmentIndex {
			case 0:
				return highScores.filter({$0.type.name == GameType.easyMode.name}).sorted(by: {$0.score > $1.score})
				
			case 1:
				return highScores.filter({$0.type.name == GameType.hardMode.name}).sorted(by: {$0.score > $1.score})
				
			case 2:
				return highScores.filter({$0.type.name == GameType.timeAttack(minutes: 0).name}).sorted(by: {$0.score > $1.score})
				
			case 3:
				return highScores.filter({$0.type.name == GameType.limitBreaker(level: 0).name}).sorted(by: {$0.time > $1.time})
				
			default:
				return highScores.filter({ $0.type.name == GameType.easyMode.name }).sorted(by: {$0.score > $1.score})
		}
	}
	
}

extension HomeViewController: UITableViewDelegate, UITableViewDataSource {
	func numberOfSections(in tableView: UITableView) -> Int {
		return 1
	}
	
	func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		return 5
	}
	
	func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		let cell = tableView.dequeueReusableCell(withIdentifier: "hsCell", for: indexPath) as! HighScoreCell
		let scores = getHighScores()
		
		guard indexPath.row < scores.count else {
			cell.emptyAll()
			return cell
		}
		
		cell.update(obj: scores[indexPath.row])
		return cell
	}
	
	func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
		let view = tableView.dequeueReusableCell(withIdentifier: "hsHeaderCell") as! HighScoreHeaderCell
		view.gameType = customSettings.gameType
		return view
	}
	
	func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
		return 44
	}
	
	func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
		return 44
	}
}

extension HomeViewController: UIPickerViewDelegate, UIPickerViewDataSource {
	func getComponentStartingValue(component: Int) -> [Int] {
		let _0_6 = stride(from: 0, to: 6, by: 1).map({$0})
		let _0_10 = stride(from: 0, to: 10, by: 1).map({$0})
		let _1_10 = stride(from: 1, to: 10, by: 1).map({$0})
		
		switch component {
			case 0: return _0_6
			case 1:
				if comp1 == 0 {
					return _1_10
				} else {
					return _0_10
				}
			default: return _0_10
		}
	}
	
	func numberOfComponents(in pickerView: UIPickerView) -> Int {
		return 2
	}
	
	func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
		return getComponentStartingValue(component: component).count
	}
	
	func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
		let label = UILabel()
		guard row < getComponentStartingValue(component: component).count else { return label }
		label.text = (getComponentStartingValue(component: component)[row]).description
		label.backgroundColor = .gray
		label.textAlignment = .center
		label.textColor = .white
		label.layer.borderWidth = 1
		label.layer.borderColor = UIColor.white.cgColor
		label.layer.cornerRadius = 5
		label.clipsToBounds = true
		label.font = UIFont(descriptor: .init(name: "Marker Felt Wide", size: 17), size: 17)
		return label
	}
	
	func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
		guard row < getComponentStartingValue(component: component).count else { return }
		let value = getComponentStartingValue(component: component)[row]
		switch component {
			case 0:
				comp1 = value
			case 1:
				comp2 = value
				if comp1 == 0 {
					pickerView.reloadComponent(1)
				}
			default: break
		}
		
		var startingLevel = (comp1 * 10) + comp2
		if startingLevel > 50 { startingLevel = 50 }
		customSettings.startingLevel = startingLevel
		
		pickerView.reloadComponent(1)
	}
}
