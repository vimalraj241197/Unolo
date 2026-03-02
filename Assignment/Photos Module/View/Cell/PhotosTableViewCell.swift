//
//  PhotosTableViewCell.swift
//  Assignment
//
//  Created by vimal raj on 01/03/26.
//

import UIKit
import SDWebImage

class PhotosTableViewCell: UITableViewCell {
    
    @IBOutlet weak var photoImgView: UIImageView!
    @IBOutlet weak var nameLbl: UILabel!
    @IBOutlet weak var containerView: UIView!

    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        containerView.layer.cornerRadius = 12
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.08
        containerView.layer.shadowOffset = CGSize(width: 0, height: 3)
        containerView.layer.shadowRadius = 6
        containerView.layer.masksToBounds = false
        
        containerView.layer.shadowPath = UIBezierPath(
            roundedRect: containerView.bounds,
            cornerRadius: 12
        ).cgPath
        
        photoImgView.layer.cornerRadius = 10
    }
    
    func setData(photo: PhotosList) {
      nameLbl.text = photo.title
        photoImgView.sd_imageTransition = .fade(duration: 0.3)
        photoImgView.sd_setImage(
            with: URL(string: photo.thumbnailUrl ?? ""),
            placeholderImage: UIImage(named: "placeholder")
        )
    }
}
