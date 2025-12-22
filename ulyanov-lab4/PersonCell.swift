//
//  PersonCell.swift
//  ulyanov-lab4
//
//  Created by leonid on 21.12.2025.
//

import UIKit

class PersonCell: UICollectionViewCell {
    static let reuseId = "PersonCell"
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var avatarImageView: UIImageView!
    @IBOutlet weak var placeholderLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var scoreLabel: UILabel!
    @IBOutlet weak var favButton: UIButton!
    @IBOutlet weak var educationLabel: UILabel!
    private var personId: String?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        containerView.layer.cornerRadius = 14
        avatarImageView.layer.cornerRadius = 30
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.borderWidth = 1
        placeholderLabel.textColor = .white
        placeholderLabel.textAlignment = .center
        placeholderLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
    }
    
    func configure(with person: Person) {
        personId = person.id
        nameLabel.text = "\(person.name)\n\(person.lastName)"
        nameLabel.numberOfLines = 2
        scoreLabel.text = "\(Int(DataManager.shared.info(for:
    person.id).gauge * 100))"
        educationLabel.text = "\(person.education.university) • \
        (person.education.group)"
        // placeholder letter
        placeholderLabel.text = String(person.name.prefix(1))
        placeholderLabel.isHidden = false
        avatarImageView.image = nil
        ImageLoader.shared.image(urlString: person.avatarURL) { [weak self]
            img in
            guard let self = self else { return }
            if let img = img {
                self.avatarImageView.image = img
                self.placeholderLabel.isHidden = true
            } else {
                self.avatarImageView.image = UIImage(systemName:
                                                        "person.circle.fill")
                self.placeholderLabel.isHidden = true
            }
        }
        let info = DataManager.shared.info(for: person.id)
        updateFavButton(isFav: info.isFavorite)
    }
    
    func updateFavButton(isFav: Bool) {
        let name = isFav ? "heart.fill" : "heart"
        favButton.setImage(UIImage(systemName: name), for: .normal)
    }
    
    @IBAction func favTapped(_ sender: UIButton) {
        guard let id = personId else { return }
        let current = DataManager.shared.info(for: id).isFavorite
        DataManager.shared.setFavorite(!current, for: id)
        updateFavButton(isFav: !current)
    }
}
