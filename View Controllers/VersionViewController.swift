//
//  VersionViewController.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/6/23.
//

import UIKit

class VersionViewController: UIViewController {
	
	@IBOutlet weak var tableView: UITableView!
	let versionNotesArray = versionNotes
	
    override func viewDidLoad() {
        super.viewDidLoad()
		self.view.backgroundColor = AppDelegate.shared.backgroundImage
		tableView.backgroundColor = .clear
		tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
		tableView.allowsSelection = false
    }
	
	func getNotesForVersions(for section: Int) -> [String] {
		guard section < versionNotesArray.count else { return [] }
		return versionNotesArray[section].notes.components(separatedBy: "\n")
	}
}

extension VersionViewController: UITableViewDelegate, UITableViewDataSource {
	func numberOfSections(in tableView: UITableView) -> Int {
		return versionNotesArray.count
	}

	func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		return getNotesForVersions(for: section).count
	}

	func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		let section = indexPath.section
		let row = indexPath.row
		
		let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
		let notes = getNotesForVersions(for: section)
		
		guard row < notes.count else { return cell }
		
		cell.textLabel?.text = "• \(notes[row])"
		cell.textLabel?.numberOfLines = 0
		cell.textLabel?.textColor = .white
		cell.backgroundColor = .clear
		
		return cell
	}
	
	func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
		let label = UILabel(frame: .zero)
		label.backgroundColor = AppDelegate.shared.backgroundImage
		label.text = "Ver. \(versionNotesArray[section].ver)"
		label.textColor = .white
		label.font = .boldSystemFont(ofSize: 22)
		return label
	}
	
}
