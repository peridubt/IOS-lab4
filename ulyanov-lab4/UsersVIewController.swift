//
//  UsersVIewController.swift
//  ulyanov-lab4
//
//  Created by leonid on 21.12.2025.
//

import UIKit
class UsersViewController: UIViewController {
    @IBOutlet weak var collectionView: UICollectionView!
    private var people: [Person] = []
    private var dataSource: UICollectionViewDiffableDataSource<Int, String>!
    enum SectionType: Int {
        case favorites = 0
        case all = 1
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Главная"
        configureCollectionView()
        configureDataSource()
        NotificationCenter.default.addObserver(self, selector:
                                                #selector(dataUpdated), name: DataManager.dataUpdatedNotification, object:
                                                nil)
        NotificationCenter.default.addObserver(self, selector:
                                                #selector(settingsChanged), name: DataManager.settingsChangedNotification,
                                               object: nil)
        DataManager.shared.fetchRemote { _ in
            DispatchQueue.main.async { self.reloadData() }
        }
    }
    
    private func configureCollectionView() {
        collectionView.register(UINib(nibName: "PersonCell", bundle: nil),
                                forCellWithReuseIdentifier: PersonCell.reuseId)
        // Layout: simple grid (two columns on wider screens). We'll use
        standard compositional layout:
        collectionView.collectionViewLayout = makeLayout()
        collectionView.delegate = self
    }
    
    private func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(widthDimension:
                .fractionalWidth(1.0),
                                              heightDimension:
                .absolute(110))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        item.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 8,
                                                     bottom: 8, trailing: 8)
        let groupSize = NSCollectionLayoutSize(widthDimension:
                .fractionalWidth(0.5),
                                               heightDimension:
                .absolute(110))
        let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize,
                                                     subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.contentInsets = NSDirectionalEdgeInsets(top: 16, leading:
                                                            16, bottom: 16, trailing: 16)
        // If grouping is enabled we will create two sections in snapshot
        return UICollectionViewCompositionalLayout(section: section)
    }
    
    private func configureDataSource() {
        dataSource = UICollectionViewDiffableDataSource<Int, String>
        (collectionView: collectionView) { collectionView, indexPath, personId in
            guard let cell =
                    collectionView.dequeueReusableCell(withReuseIdentifier: PersonCell.reuseId,
                                                       for: indexPath) as? PersonCell,
                  let person = self.personById(personId) else {
                return UICollectionViewCell()
            }
            cell.configure(with: person)
            return cell
        }
    }
    
    private func personById(_ id: String) -> Person? {
        return DataManager.shared.people.first { $0.id == id }
    }
    
    @objc private func dataUpdated() {
        reloadData()
    }
    
    @objc private func settingsChanged() {
        reloadData()
    }
    
    private func reloadData() {
        let manager = DataManager.shared
        let allSorted = manager.sortedPeople()
        if manager.groupFavorites {
            let favs = allSorted.filter { manager.info(for:
                                                        IB:
                                                        7) UserDetailViewController.swift — экран карточки
                пользователя
                Я беру ваш исходный ViewController и расширяю его: добавляю CircularSlider ,
                favorite toggle, notes поле, сохранение локального состояния через DataManager .
                $0.id).isFavorite }
            let others = allSorted.filter { !manager.info(for:
                                                            $0.id).isFavorite }
            var snapshot = NSDiffableDataSourceSnapshot<Int, String>()
            snapshot.appendSections([SectionType.favorites.rawValue,
                                     SectionType.all.rawValue])
            snapshot.appendItems(favs.map { $0.id }, toSection:
                                    SectionType.favorites.rawValue)
            snapshot.appendItems(others.map { $0.id }, toSection:
                                    SectionType.all.rawValue)
            dataSource.apply(snapshot, animatingDifferences: true)
        } else {
            var snapshot = NSDiffableDataSourceSnapshot<Int, String>()
            snapshot.appendSections([0])
            snapshot.appendItems(allSorted.map { $0.id }, toSection: 0)
            dataSource.apply(snapshot, animatingDifferences: true)
        }
    }
}

extension UsersViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt
                        indexPath: IndexPath) {
        guard let personId = dataSource.itemIdentifier(for: indexPath),
              let person = personById(personId) else { return }
        // Push detail
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyboard.instantiateViewController(identifier:
                                                                "UserDetailViewController") as? UserDetailViewController else { return }
        vc.person = person
        navigationController?.pushViewController(vc, animated: true)
    }
}
