//
//  BlockCell.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/10/23.
//

import UIKit
import SpriteKit

class BlockCell: UICollectionViewCell {
	var block: Block! {
		didSet {
			color = block.color
			image = block.image
		}
	}
	var color: UIColor!
	var image: UIImage?
	
	override func draw(_ rect: CGRect) {
		guard let image = image else {
			let width = rect.width
			let height = rect.height
			
			var points: [CGPoint] = [
				CGPoint(x: width * 0.15, y: height * 0.05),
				CGPoint(x: width - (width * 0.15), y: height * 0.05),
				CGPoint(x: width - (width * 0.05), y: height * 0.15),
				CGPoint(x: width - (width * 0.05), y: height - (height * 0.15)),
				CGPoint(x: width - (width * 0.15), y: height - (height * 0.05)),
				CGPoint(x: width * 0.15, y: height - (height * 0.05)),
				CGPoint(x: width * 0.05, y: height - (height * 0.15)),
				CGPoint(x: width * 0.05, y: height * 0.15),
				CGPoint(x: width * 0.15, y: height * 0.05)
			]
			
			let node = SKShapeNode(points: &points, count: points.count)
			color.setStroke()
			color.setFill()
			
			let path = UIBezierPath(cgPath: node.path!)
			path.stroke()
			path.fill()
			return 
		}
		let w10 = rect.width * 0.1
		let h10 = rect.height * 0.1
		image.draw(in: rect.insetBy(dx: w10, dy: h10))
	}
	
	func createLine(from: CGPoint, to: CGPoint) -> UIBezierPath {
		let line = UIBezierPath()
		line.move(to: from)
		line.addLine(to: to)
		return line
	}
}
