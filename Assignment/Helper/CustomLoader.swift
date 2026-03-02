//
//  CustomLoader.swift
//  Assignment
//
//  Created by vimal raj on 02/03/26.
//

import UIKit

class CustomLoader {
    
    static let shared = CustomLoader()
    
    private var imageView: UIImageView?
    
    func show(on view: UIView) {
        guard imageView == nil else { return }
        
        let imgView = UIImageView(image: UIImage(named: "loader"))
        imgView.translatesAutoresizingMaskIntoConstraints = false
        imgView.contentMode = .scaleAspectFit
        
        view.addSubview(imgView)
        
        NSLayoutConstraint.activate([
            imgView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            imgView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: 200),
            imgView.widthAnchor.constraint(equalToConstant: 60),
            imgView.heightAnchor.constraint(equalToConstant: 60)
        ])
        
        let rotation = CABasicAnimation(keyPath: "transform.rotation")
        rotation.toValue = CGFloat.pi * 2
        rotation.duration = 1
        rotation.repeatCount = .infinity
        rotation.isRemovedOnCompletion = false
        
        imgView.layer.add(rotation, forKey: "rotate")
        
        imageView = imgView
    }
    
    func hide() {
        imageView?.layer.removeAllAnimations()
        imageView?.removeFromSuperview()
        imageView = nil
    }
}
