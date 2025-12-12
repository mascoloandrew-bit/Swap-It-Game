//
//  GetImages.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/26/23.
//

import UIKit

func getImages(_ kind: String) -> [UIImage] {
	let fileManager = FileManager.default
	guard let files = try? fileManager.contentsOfDirectory(at: Bundle.main.bundleURL,
														   includingPropertiesForKeys: [URLResourceKey.nameKey, URLResourceKey.isDirectoryKey],
														   options: .skipsHiddenFiles) else { return [] }
	guard let imageBundle = files.first(where: { $0.lastPathComponent.contains("bundle") }) else { return [] }
	let path = "\(imageBundle.path)/\(kind)/Icons/"
	guard let bundle = try? fileManager.contentsOfDirectory(atPath: path) else { return [] }
	return bundle.sorted(by: {$0 < $1}).compactMap { UIImage(contentsOfFile: path + $0) }
}

func getBackgrounds(_ kind: String) -> [UIImage] {
	let fileManager = FileManager.default
	guard let files = try? fileManager.contentsOfDirectory(at: Bundle.main.bundleURL,
														   includingPropertiesForKeys: [URLResourceKey.nameKey, URLResourceKey.isDirectoryKey],
														   options: .skipsHiddenFiles) else { return [] }
	guard let imageBundle = files.first(where: { $0.lastPathComponent.contains("bundle") }) else { return [] }
	let path = "\(imageBundle.path)/\(kind)/Background/"
	guard let bundle = try? fileManager.contentsOfDirectory(atPath: path) else { return [] }
	return bundle.sorted(by: {$0 < $1}).compactMap { UIImage(contentsOfFile: path + $0) }
}

func getAudioPaths(_ kind: String) -> [String] {
	let fileManager = FileManager.default
	guard let files = try? fileManager.contentsOfDirectory(at: Bundle.main.bundleURL,
														   includingPropertiesForKeys: [URLResourceKey.nameKey, URLResourceKey.isDirectoryKey],
														   options: .skipsHiddenFiles) else { return [] }
	guard let bundleFile = files.first(where: { $0.lastPathComponent.contains("bundle") }) else { return [] }
	let path = "\(bundleFile.path)/\(kind)/Audio/"
	guard let bundle = try? fileManager.contentsOfDirectory(atPath: path) else { return [] }
	return bundle.compactMap { path + $0 }
}


func availableImageBundles() -> (URL, [String])? {
	let fileManager = FileManager.default
	guard let files = try? fileManager.contentsOfDirectory(at: Bundle.main.bundleURL,
														   includingPropertiesForKeys: [URLResourceKey.nameKey, URLResourceKey.isDirectoryKey],
														   options: .skipsHiddenFiles) else { return nil }
	guard let imageBundleURL = files.first(where: { $0.lastPathComponent.contains("bundle") }) else { return nil }
	guard let bundles = try? fileManager.contentsOfDirectory(atPath: imageBundleURL.path) as [String] else { return nil }
	return (imageBundleURL, bundles)
}
