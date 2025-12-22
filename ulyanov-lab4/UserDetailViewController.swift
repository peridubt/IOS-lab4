//
//  UserDetailViewController.swift
//  ulyanov-lab4
//
//  Created by leonid on 22.12.2025.
//

import UIKit
class UserDetailViewController: UIViewController {
    // Outlets from your original file
    @IBOutlet weak var contentView: UIView!
    @IBOutlet weak var avatarImageView: UIImageView!
    @IBOutlet weak var placeholderLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var dobLabel: UILabel!
    @IBOutlet weak var ageLabel: UILabel!
    @IBOutlet weak var educationLabel: UILabel!
    @IBOutlet weak var bioHeaderView: UIView!
    @IBOutlet weak var bioTitleLabel: UILabel!
    @IBOutlet weak var expandButton: UIButton!
    @IBOutlet weak var bioLabel: UILabel!
    // New IBOutlets
    @IBOutlet weak var circularSlider: CircularSlider!
    @IBOutlet weak var favoriteButton: UIButton!
    @IBOutlet weak var notesTextView: UITextView!
    @IBOutlet weak var gaugeValueLabel: UILabel!
    private var isBioExpanded = false
    var person: Person!
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        forceLayoutUpdate()
    }
    private func forceLayoutUpdate() {
        view.setNeedsLayout()
        view.layoutIfNeeded()
        print("Layout обновлен")
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Profile"
        bioHeaderView.layer.cornerRadius = 8
        bioHeaderView.layer.borderWidth = 1
        bioHeaderView.layer.borderColor = UIColor.systemGray4.cgColor
        contentView.layer.cornerRadius = 24
        avatarImageView.layer.borderWidth = 1
        expandButton.setImage(UIImage(systemName: "chevron.down"), for:
                .normal)
        setupBioSection()
        // circular slider initial settings if needed
        circularSlider.startAngle = -.pi * 3/4
        circularSlider.endAngle = .pi * 3/4
        circularSlider.lineWidth = 18
        loadPersonData()
    }
    private func setupBioSection() {
        let tapGesture = UITapGestureRecognizer(target: self, action:
                                                    #selector(toggleBio))
        bioHeaderView.addGestureRecognizer(tapGesture)
        bioHeaderView.isUserInteractionEnabled = true
    }
    private func loadPersonData() {
        guard person != nil else { return }
        print("Данные созданы: \(person.name) \(person.lastName)")
        updateUI(with: person)
        simulateImageLoading(with: person)
    }private func updateUI(with person: Person) {
        print("=== ОБНОВЛЕНИЕ ИНТЕРФЕЙСА ===")
        nameLabel.text = "\(person.name) \(person.lastName)"
        placeholderLabel.text = String(person.name.first ?? "I")
        let date = Date(timeIntervalSince1970: TimeInterval(person.dob))
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .long
        let dobText = dateFormatter.string(from: date)
        dobLabel.text = dobText
        let age = calculateAge(from: date)
        ageLabel.text = "\(age)"
        ageLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        let educationText = "\(person.education.university) \
        (person.education.department) \(person.education.group)"
        educationLabel.text = educationText
        bioLabel.text = person.bio
        // Local info
        let info = DataManager.shared.info(for: person.id)
        updateFavoriteUI(isFav: info.isFavorite)
        circularSlider.value = CGFloat(info.gauge)
        gaugeValueLabel.text = "\(Int(info.gauge * 100))"
        notesTextView.text = info.notes
        circularSlider.addTarget(self, action: #selector(sliderChanged(_:)),
                                 for: .valueChanged)
    }
    private func calculateAge(from date: Date) -> Int {
        let calendar = Calendar.current
        let now = Date()
        let ageComponents = calendar.dateComponents([.year], from: date, to:
                                                        now)
        return ageComponents.year ?? 0
    }
    private func simulateImageLoading(with person: Person) {
        placeholderLabel.isHidden = false
        avatarImageView.image = nil
        ImageLoader.shared.image(urlString: person.avatarURL) { [weak self]
            img in
            guard let self = self else { return }
            if let image = img {
                self.avatarImageView.image = image
                self.placeholderLabel.isHidden = true
            } else {
                self.avatarImageView.image = UIImage(systemName:
                                                        "person.circle.fill")
                self.avatarImageView.tintColor = .systemGray
                self.placeholderLabel.isHidden = true
            }
        }
    }
    @IBAction func expandButtonTapped(_ sender: UIButton) {
        toggleBio()
    }
    @objc private func toggleBio() {
        isBioExpanded.toggle()
        UIView.animate(withDuration: 0.3) {
            if self.isBioExpanded {
                self.bioLabel.numberOfLines = 0
                self.expandButton.setImage(UIImage(systemName:
                                                    "chevron.up"), for: .normal)
            } else {
                self.bioLabel.numberOfLines = 1
                self.expandButton.setImage(UIImage(systemName:
                                                    "chevron.down"), for: .normal)
            }
            self.view.layoutIfNeeded()
        }
    }
    // Favorite toggle on detail screen
    @IBAction func favoriteTapped(_ sender: UIButton) {
        guard let id = person?.id else { return }
        let current = DataManager.shared.info(for: id).isFavorite
        DataManager.shared.setFavorite(!current, for: id)
        updateFavoriteUI(isFav: !current)
    }
    private func updateFavoriteUI(isFav: Bool) {
        let name = isFav ? "heart.fill" : "heart"
        favoriteButton.setImage(UIImage(systemName: name), for: .normal)
    }
    @objc private func sliderChanged(_ control: CircularSlider) {
        guard let id = person?.id else { return }
        DataManager.shared.setGauge(Double(control.value), for: id)
        gaugeValueLabel.text = "\(Int(control.value * 100))"
    }
    
    @IBAction func saveNotesTapped(_ sender: Any) {
        guard let id = person?.id else { return }
        DataManager.shared.setNotes(notesTextView.text, for: id)
        // Possibly show confirmation
        
        let alert = UIAlertController(title: "Сохранено", message: "Заметки
                                      сохранены локально", preferredStyle: .alert)
                                      alert.addAction(UIAlertAction(title: "OK", style: .default))
                                      present(alert, animated: true)
                                      
    }
}
