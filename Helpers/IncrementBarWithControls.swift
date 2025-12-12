//
//  IncrementBarWithControls.swift
//  Swap It
//
//  Created by Andrew Mascolo on 8/22/23.
//

import UIKit

protocol IncrementBarWithControlsDelegate: AnyObject {
	func setCurrentSegment(_ sender: IncrementBarWithControls) -> Int
	func getCurrentSegment(_ sender: IncrementBarWithControls, currentSegment: Int)
	func getMaxSegments(_ sender: IncrementBarWithControls, maxSegments: Int)
}

class IncrementBarWithControls: UIView {
	weak var delegate: IncrementBarWithControlsDelegate? {
		didSet {
			slider.currentSegments = delegate?.setCurrentSegment(self) ?? 5
		}
	}
	
	private lazy var label: UILabel = {
		let sLabel = UILabel()
		sLabel.textColor = .black
		return sLabel
	}()
	
	private lazy var incrementButton: UIButton = {
		let button = UIButton(primaryAction: UIAction(image: UIImage(systemName: "plus.square.fill"), handler: {
			[weak self] action in
			self?.slider.increment()
		}))
		button.translatesAutoresizingMaskIntoConstraints = false
		return button
	}()
	
	private lazy var decrementButton: UIButton = {
		let button = UIButton(primaryAction: UIAction(image: UIImage(systemName: "minus.square.fill"), handler: {
			[weak self] action in
			self?.slider.decrement()
		}))
		button.translatesAutoresizingMaskIntoConstraints = false
		return button
	}()
	
	private lazy var slider: IncrementBar = {
		let slider = IncrementBar()
		slider.backgroundColor = .clear
		slider.maxSegments = 10
		slider.currentSegments = 5
		slider.delegate = self
		return slider
	}()
	
	private lazy var mainStack: UIStackView = {
		let stack = UIStackView()
		stack.axis = .vertical
		stack.spacing = 4
		stack.distribution = .fillEqually
		return stack
	}()
	
	private var title: String = ""
	var maxSegments: Int = 10 {
		didSet {
			slider.maxSegments = maxSegments
		}
	}
	var currentSegment: Int = 5 {
		didSet {
			slider.currentSegments = currentSegment
		}
	}
	
	convenience init(title: String, maxSegments: Int = 10, currentSegment: Int = 5) {
		self.init(frame: .zero)
		self.title = title
		self.maxSegments = maxSegments
		self.currentSegment = currentSegment
		self.setup()
	}
	
	func setup() {
		label.text = title
		slider.maxSegments = maxSegments
		slider.currentSegments = currentSegment
		
		let views = [decrementButton, slider, incrementButton]
		
		views.forEach({
			$0.tintColor = UIColor(red: 0, green: 0, blue: 0.5, alpha: 1)
		})
		
		let subStack = UIStackView(arrangedSubviews: views)
		subStack.axis = .horizontal
		subStack.spacing = 4
		subStack.distribution = .fill
		
		mainStack.addArrangedSubviews([label, subStack])
		
		addSubview(mainStack)
		
		mainStack.anchor(toSuper: self.safeAreaLayoutGuide)
		incrementButton.widthAnchor.constraint(equalToConstant: 24).isActive = true
		decrementButton.widthAnchor.constraint(equalToConstant: 24).isActive = true
	}
}

extension IncrementBarWithControls: IncrementBarDelegate {
	func setCurrentSegment(_ sender: IncrementBar) -> Int? {
		return currentSegment
	}
	
	func getCurrentSegment(_ sender: IncrementBar, currentSegment: Int) {
		delegate?.getCurrentSegment(self, currentSegment:  currentSegment)
		delegate?.getMaxSegments(self, maxSegments: maxSegments)
	}
}
