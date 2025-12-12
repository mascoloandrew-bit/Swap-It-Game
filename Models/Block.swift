//
//  Block.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/6/23.
//

import Foundation
import UIKit

class Block: Equatable {
	var color: UIColor = .clear
	var image: UIImage?
	
	init(color: UIColor, image: UIImage?) {
		self.color = color
		self.image = image
	}
	
	static func ==(lhs: Block, rhs: Block) -> Bool {
		if lhs.image != nil && rhs.image != nil {
			return lhs.image == rhs.image
		}
		return lhs.color == rhs.color
	}
	
	static func !=(lhs: Block, rhs: Block) -> Bool {
		if lhs.image != nil && rhs.image != nil {
			return lhs.image != rhs.image
		}
		return lhs.color != rhs.color
	}
	
	func clear() {
		self.color = .clear
		self.image = nil
	}
}
