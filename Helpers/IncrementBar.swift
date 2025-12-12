//
//  IncrementBar.swift
//  ElioPrime
//
//  Created by Andrew Mascolo on 4/16/23.
//

import Foundation
import UIKit

protocol IncrementBarDelegate: AnyObject {
	func setCurrentSegment(_ sender: IncrementBar) -> Int?
	func getCurrentSegment(_ sender: IncrementBar, currentSegment: Int)
}

class IncrementBar: UIControl {
	weak var delegate: IncrementBarDelegate? {
		didSet {
			currentSegments = delegate?.setCurrentSegment(self) ?? 0
		}
	}
	var maxSegments: Int = 0 {
		didSet {
			setNeedsDisplay()
		}
	}
	var currentSegments: Int = 0 {
		didSet {
			setNeedsDisplay()
		}
	}
	var segmentFillColor: UIColor = UIColor(red: 0, green: 0.5, blue: 0, alpha: 1)
	var segmentUnfilledColor: UIColor = .gray
	
	override func draw(_ rect: CGRect) {
		super.draw(rect)
		let segmentWidth = rect.width / CGFloat(maxSegments)
		
		for segmentIndex in 0..<maxSegments {
			let path = UIBezierPath(roundedRect:
										CGRect(origin: CGPoint(x: segmentWidth * CGFloat(segmentIndex) + 1, y: 1),
											   size: CGSize(width: segmentWidth * 0.90, height: rect.height - 2)),
									cornerRadius: 3)
			
			UIColor.clear.setFill()
			segmentUnfilledColor.setStroke()
			path.lineWidth = 1
			
			if segmentIndex < currentSegments {
				segmentFillColor.setFill()
				UIColor.white.setStroke()
			}
			
			path.fill()
			path.stroke()
		}
	}
	
	func increment() {
		guard currentSegments < maxSegments else { return }
		currentSegments += 1
		delegate?.getCurrentSegment(self, currentSegment: currentSegments)
		self.setNeedsDisplay()
	}
	
	func decrement() {
		guard currentSegments > 0 else { return }
		currentSegments -= 1
		delegate?.getCurrentSegment(self, currentSegment: currentSegments)
		self.setNeedsDisplay()
	}
}
