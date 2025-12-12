//
//  Extensions.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/7/23.
//

import UIKit

extension UISegmentedControl {
	
	func setFontSize(_ fontSize: CGFloat, color: UIColor? = nil, boldColor: UIColor? = nil, font:UIFont? = nil) {
		let normalTextAttributes: [NSAttributedString.Key : Any] = [
			NSAttributedString.Key.foregroundColor: color ?? self.tintColor ?? UIColor.blue,
			NSAttributedString.Key.font: font ?? UIFont.systemFont(ofSize: fontSize, weight: UIFont.Weight.regular)
		]
		
		let boldTextAttributes: [NSAttributedString.Key : Any] = [
			NSAttributedString.Key.foregroundColor : boldColor ?? self.backgroundColor ?? UIColor.white,
			NSAttributedString.Key.font : font ?? UIFont.systemFont(ofSize: fontSize, weight: UIFont.Weight.medium)
		]
		
		self.setTitleTextAttributes(normalTextAttributes, for: .normal)
		self.setTitleTextAttributes(normalTextAttributes, for: .highlighted)
		self.setTitleTextAttributes(boldTextAttributes, for: .selected)
	}
}

func delay(_ delay:Double, closure:@escaping ()->()) {
	DispatchQueue.main.asyncAfter(
		deadline: DispatchTime.now() + Double(Int64(delay * Double(NSEC_PER_SEC))) / Double(NSEC_PER_SEC),
		execute: closure)
}

extension UILabel {
	func addBorder() {
		self.layer.cornerRadius = 5
		self.layer.borderWidth = 1
		self.layer.borderColor = UIColor.white.cgColor
		self.backgroundColor = UIColor(white: 0.55, alpha: 0.85)
		self.clipsToBounds = true
	}
}

extension UIView {
	func addSubviews(_ views: [UIView]) {
		views.forEach({ addSubview($0) })
	}
}

extension UIStackView {
	func addArrangedSubviews(_ views: [UIView]) {
		views.forEach({ addArrangedSubview($0) })
	}
}

extension String {

	func widthOfString(usingFont font: UIFont) -> CGFloat {
		let fontAttributes = [NSAttributedString.Key.font: font]
		let size = self.size(withAttributes: fontAttributes)
		return size.width
	}

	func heightOfString(usingFont font: UIFont) -> CGFloat {
		let fontAttributes = [NSAttributedString.Key.font: font]
		let size = self.size(withAttributes: fontAttributes)
		return size.height
	}

	func sizeOfString(usingFont font: UIFont) -> CGSize {
		let fontAttributes = [NSAttributedString.Key.font: font]
		return self.size(withAttributes: fontAttributes)
	}
}
