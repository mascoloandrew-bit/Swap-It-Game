//
//  ScrollingLabel.swift
//  Swap It
//
//  Created by Andrew Mascolo on 8/22/23.
//

import UIKit

class ScrollingLabel: UIView {
	var labels: [UILabel] = []
	var text: String = "" {
		didSet {
			setup()
			startScrolling()
		}
	}
	
	enum ScrollDirection {
		case left
		case right
	}
	
	var scrollDirection: ScrollDirection = .left
	var scrollSpeed: TimeInterval = 0.05
	var pauseDuration: TimeInterval = 3
	
	var timer: Timer?
	
	lazy var scrollview: UIScrollView = {
		let scrollView = UIScrollView()
		return scrollView
	}()
	
	override func setNeedsDisplay() {
		super.setNeedsDisplay()
		guard frame.width > 0 else { return }
		setup()
		startScrolling()
	}
	
	convenience init(text: String, scrollDirection: ScrollDirection = .left, scrollSpeed: CGFloat = 0.5, pauseDuration: CGFloat = 3) {
		self.init(frame: .zero)
		self.text = text
		self.scrollDirection = scrollDirection
		self.scrollSpeed = scrollSpeed
		self.pauseDuration = pauseDuration
	}
	
	func setup() {
		guard frame.width > 0 else { return }
		guard text.isEmpty == false else { return }
		self.addSubview(scrollview)
		scrollview.anchor(toSuper: self)
		
		let textWidth = text.widthOfString(usingFont: labels.first?.font ?? .systemFont(ofSize: 17))
		scrollview.subviews.forEach({$0.removeFromSuperview()})
		labels.removeAll()
		
		addNewLabel() // Initial label
		
		if self.frame.size.width > 0 && textWidth > self.frame.size.width {
			addNewLabel() // add another label if text exceeds the width of the view
		}
		
	}
	
	func startScrolling() {
		guard labels.count > 1 else { return }
		if timer != nil { timer?.invalidate(); timer = nil }
		addOffsets()
		timer = Timer.scheduledTimer(timeInterval: scrollSpeed, target: self, selector: #selector(moveLabels), userInfo: nil, repeats: true)
	}
	
	@objc func moveLabels() {
		// Should not need this, but at somepoint the origin of the second label is getting reset to zero
		if labels.count > 1 {
			if labels[1].frame.origin.x == 0 {
				labels[1].frame.origin.x = labels[1].frame.size.width
			}
		}
		
		for i in 0..<labels.count {
			labels[i].frame.size.height = self.frame.size.height
			labels[i].frame.origin.x -= 2
			
			if labels[i].frame.origin.x < -labels[i].frame.size.width {
				labels[i].frame.origin.x += (labels[i].frame.size.width * 2)
			}
		}
	}
	
	func addOffsets() {
		let textWidth = text.widthOfString(usingFont: labels.first?.font ?? .systemFont(ofSize: 17)) + 20
		for i in 0..<labels.count {
			labels[i].frame.size.height = self.frame.size.height
			labels[i].frame.size.width = textWidth
			labels[i].frame.origin.x = CGFloat(i) * textWidth
		}
	}
	
	@discardableResult func addNewLabel() -> UILabel {
		let label = UILabel(frame: CGRect(origin: .zero, size: self.frame.size))
		label.text = text
		label.textColor = .black
		labels.append(label)
		scrollview.addSubview(label)
		return label
	}
}
