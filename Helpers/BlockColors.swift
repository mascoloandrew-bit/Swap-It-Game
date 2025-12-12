//
//  BlockColors.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/6/23.
//

import Foundation
import UIKit

class BlockColors {
	let defaultColors: [UIColor] = [.systemRed, .systemBlue, .systemGreen, .systemYellow, .systemPurple, .systemMint, .systemCyan, .systemPink, .systemBrown, .systemOrange]
	let imageManager = BundleManager.shared
	
	func getBlockColor(index: Int) -> UIColor {
		guard index < defaultColors.count else {
			let fIndex = CGFloat(index)
			let r = CGFloat(index % 3) / fIndex
			let g = CGFloat(index % 5) / fIndex
			let b = CGFloat(index % 7) / fIndex
			return UIColor(red: r, green: g, blue: b, alpha: 1)
		}
		return defaultColors[index]
	}
	
	func getBlockImage(index: Int) -> UIImage? {
		guard let images = imageManager.getAvailableImages() else { return nil }
		return images[index % images.count]
	}
	
}
