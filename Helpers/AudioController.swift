//
//  AudioController.swift
//  Swap It
//
//  Created by Andrew Mascolo on 8/22/23.
//

import UIKit

@objc protocol AudioControllerDelegate: AnyObject {
	@objc optional func nextSongPressed(_ sender: AudioController)
	@objc optional func prevSongPressed(_ sender: AudioController)
	@objc optional func shuffleWasChanged(_ sender: AudioController, isOn: Bool)
	func volumnChanged(_ sender: AudioController, sfxVolume: Int, musicVolume: Int)
	func getCurrentSongTitle(_ sender: AudioController) -> String
}

class AudioController: UIViewController {
	weak var delegate: AudioControllerDelegate?
	
	var sfxSlider: IncrementBarWithControls?
	var musicSlider: IncrementBarWithControls?
	
	let currentSongLabel = ScrollingLabel()
	var sfxVolume: Int = 5
	var musicVolume: Int = 5
	var currentSongTitle: String = "" {
		didSet {
			currentSongLabel.text = currentSongTitle
		}
	}
	
	var onDismiss:(() -> Void)?
	
	lazy var closeButton: UIButton = {
		let button = UIButton(frame: .zero, primaryAction: UIAction(image: UIImage(systemName: "xmark.circle"), handler: {
			[weak self] _ in
			self?.dismiss(animated: true)
		}))
		button.isUserInteractionEnabled = true
		button.tintColor = .red
		return button
	}()
	
	lazy var mainStack: UIStackView = {
		let stack = UIStackView()
		stack.axis = .vertical
		stack.spacing = 12
		stack.distribution = .fill
		return stack
	}()
	
	lazy var nextSongButton: UIButton = {
		let button = UIButton(frame: .zero, primaryAction: UIAction(image: UIImage(systemName: "forward.fill"), handler: {
			[weak self] _ in
			guard let self = self else { return }
			self.delegate?.nextSongPressed?(self)
			self.currentSongTitle = delegate?.getCurrentSongTitle(self) ?? "<No Song Title>"
		}))
		button.translatesAutoresizingMaskIntoConstraints = false
		button.tintColor = UIColor(red: 0, green: 0, blue: 0.5, alpha: 1)
		return button
	}()
	
	lazy var prevSongButton: UIButton = {
		let button = UIButton(frame: .zero, primaryAction: UIAction(image: UIImage(systemName: "backward.fill"), handler: {
			[weak self] _ in
			guard let self = self else { return }
			self.delegate?.prevSongPressed?(self)
			self.currentSongTitle = delegate?.getCurrentSongTitle(self) ?? "<No Song Title>"
		}))
		button.translatesAutoresizingMaskIntoConstraints = false
		button.tintColor = UIColor(red: 0, green: 0, blue: 0.5, alpha: 1)
		return button
	}()
	
	lazy var shuffleLabel: UILabel = {
		let label = UILabel()
		label.text = "Shuffle?"
		label.textColor = .black
		return label
	}()
	
	lazy var shuffleSwitch: UISwitch = {
		let shuffSwitch = UISwitch()
		shuffSwitch.addTarget(self, action: #selector(shuffleSwitchChanged), for: [.valueChanged, .editingChanged])
		shuffSwitch.isOn = SoundManager.shared.shuffleSongs
		return shuffSwitch
	}()
	
	static func instance(currentSong: String) -> AudioController {
		let vc = AudioController()
		vc.currentSongTitle = currentSong
		vc.currentSongLabel.text = currentSong
		return vc
	}
	
	override func viewDidLoad() {
		super.viewDidLoad()
		setup()
	}
	
	override func viewDidLayoutSubviews() {
		super.viewDidLayoutSubviews()
		currentSongLabel.setNeedsDisplay()
	}
	
	override func viewWillDisappear(_ animated: Bool) {
		super.viewWillDisappear(animated)
		onDismiss?()
	}
	
	func setup() {
		self.view.backgroundColor = UIColor(white: 0.1, alpha: 0.1)
		self.view.layer.borderWidth = 1
		self.view.layer.cornerRadius = 10
		self.view.clipsToBounds = true
		
		let backView = UIView()
		backView.backgroundColor = .lightGray
		backView.layer.borderWidth = 1
		backView.layer.cornerRadius = 10
		
		view.addSubview(backView)
		backView.anchor(centerXAnchor: view.centerXAnchor, centerYAnchor: view.centerYAnchor, sizeConstants: CGSize(width: self.view.frame.width * 0.75, height: 280))
		
		sfxSlider = IncrementBarWithControls(title: "SFX")
		sfxSlider?.delegate = self
		
		musicSlider = IncrementBarWithControls(title: "Music")
		musicSlider?.delegate = self
		
		let subStack = UIStackView(arrangedSubviews: [prevSongButton, currentSongLabel, nextSongButton])
		subStack.axis = .horizontal
		subStack.spacing = 4
		
		let shuffleStack = UIStackView(arrangedSubviews: [shuffleLabel, shuffleSwitch])
		shuffleStack.axis = .horizontal
		shuffleStack.spacing = 4
		
		backView.addSubview(closeButton)
		backView.addSubview(mainStack)
		
		closeButton.anchor(topAnchor: backView.topAnchor, rightAnchor: nil, bottomAnchor: nil, leftAnchor: backView.leftAnchor, sizeConstants: .init(width: 30, height: 30))
		
		mainStack.addArrangedSubviews([sfxSlider!, musicSlider!, subStack, shuffleStack, UIView()])
		mainStack.anchor(topAnchor: closeButton.bottomAnchor, rightAnchor: backView.rightAnchor, bottomAnchor: backView.bottomAnchor, leftAnchor: backView.leftAnchor, anchorConstants: .init(top: 8, left: 8, bottom: 8, right: 8))
		
		nextSongButton.widthAnchor.constraint(equalToConstant: 30).isActive = true
		prevSongButton.widthAnchor.constraint(equalToConstant: 30).isActive = true
	}
	
	@objc func shuffleSwitchChanged(_ sender: UISwitch) {
		delegate?.shuffleWasChanged?(self, isOn: sender.isOn)
		currentSongTitle = delegate?.getCurrentSongTitle(self) ?? "<No Song Title>"
	}
}
 
extension AudioController: IncrementBarWithControlsDelegate {
	
	func setCurrentSegment(_ sender: IncrementBarWithControls) -> Int {
		switch sender {
			case sfxSlider:
				return sfxVolume
				
			case musicSlider:
				return musicVolume
				
			default: return 5
		}
	}
	
	func getMaxSegments(_ sender: IncrementBarWithControls, maxSegments: Int) {
		
	}
	
	func getCurrentSegment(_ sender: IncrementBarWithControls, currentSegment: Int) {
		switch sender {
			case sfxSlider:
				sfxVolume = currentSegment
				
			case musicSlider:
				musicVolume = currentSegment
				
			default: break
		}
		
		delegate?.volumnChanged(self, sfxVolume: sfxVolume, musicVolume: musicVolume)
	}
}
