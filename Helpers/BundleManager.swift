//
//  ImageManager.swift
//  Swap It
//
//  Created by Andrew Mascolo on 6/15/23.
//

import UIKit

class BundleManager {
	
	static var _tempShared: BundleManager?
	static var shared: BundleManager {
		guard let ts = _tempShared else {
			_tempShared = BundleManager()
			return _tempShared!
		}
		return ts
	}
	var availableImages: [UIImage] = []
	var availableBackgrounds: [UIImage] = []
	var availableAudio: [String] = []
	var updateUI: (() -> Void)?
	
	func getMenuActions() -> [UIAction] {
		var actions: [UIAction] = []
		for bundle in listAvailableBundles() {
			guard let image = getImages(bundle).first else { continue }
			let newAction = UIAction(title: bundle, image: image) { [weak self] _ in
				self?.selectedBundle = bundle
				self?.reloadBundleData()
			}
			actions.append(newAction)
		}
		actions = actions.sorted(by: {$0.title < $1.title})
		let noneAction = UIAction(title: "None", image: nil) { [weak self] _ in
			self?.selectedBundle = nil
			self?.reloadBundleData()
		}
		
		actions.append(noneAction)
		
		return actions
	}
	
	var selectedBundle: String? = nil {
		didSet {
			if selectedBundle == nil { availableImages = [] }
			reloadBundleData()
			updateUI?()
		}
	}
	
	func reloadBundleData() {
		guard let selectedBundle = selectedBundle else { return }
		availableImages = getImages(selectedBundle).shuffled()
		availableBackgrounds = getBackgrounds(selectedBundle).shuffled()
		availableAudio = getAudioPaths(selectedBundle)
	}
	
	func listAvailableBundles() -> [String] {
		guard let (_, bundles) = availableImageBundles() else { return [] }
		return bundles
	}
	
	func getAvailableImages() -> [UIImage]? {
		guard !availableImages.isEmpty else { return nil }
		return availableImages
	}
	
	func getAvailableBackgrounds() -> [UIImage]? {
		guard !availableBackgrounds.isEmpty else { return nil }
		return availableBackgrounds
	}
	
	func getAvailableAudio() -> [String]? {
		guard !availableAudio.isEmpty else { return nil }
		return availableAudio
	}
}
