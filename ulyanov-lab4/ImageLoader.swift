//
//  ImageLoader.swift
//  ulyanov-lab4
//
//  Created by leonid on 21.12.2025.
//

import UIKit

final class ImageLoader {
    static let shared = ImageLoader()
    private let cache = NSCache<NSString, UIImage>()
    
    func image(urlString: String?, completion: @escaping (UIImage?) -> Void)
    {
        guard let urlString = urlString, let url = URL(string: urlString)
        else {
            completion(nil)
            5) PersonCell.swift — UICollectionViewCell
            return
        }
        if let cached = cache.object(forKey: urlString as NSString) {
            completion(cached)
            return
        }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            var img: UIImage? = nil
            if let data = data { img = UIImage(data: data) }
            if let img = img {
                self.cache.setObject(img, forKey: urlString as NSString)
            }
            DispatchQueue.main.async {
                completion(img)
            }
        }.resume()
    }
}
