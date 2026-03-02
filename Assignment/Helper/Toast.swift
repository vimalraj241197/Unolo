//
//  Toast.swift
//  Assignment
//
//  Created by vimal raj on 02/03/26.
//

import UIKit

class Toast {
    
    static func show(message: String, in view: UIView, duration: Double = 2.0) {
        let toastLabel = UILabel()
        toastLabel.text = message
        toastLabel.textColor = .white
        toastLabel.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        toastLabel.textAlignment = .center
        toastLabel.font = .systemFont(ofSize: 14)
        toastLabel.numberOfLines = 0
        toastLabel.alpha = 0
        toastLabel.layer.cornerRadius = 10
        toastLabel.clipsToBounds = true
        
        let maxWidth = view.frame.width - 40
        let size = toastLabel.sizeThatFits(
            CGSize(width: maxWidth, height: CGFloat.greatestFiniteMagnitude)
        )
        
        toastLabel.frame = CGRect(
            x: (view.frame.width - size.width - 20) / 2,
            y: view.frame.height - 120,
            width: size.width + 20,
            height: size.height + 12
        )
        
        view.addSubview(toastLabel)
        
        UIView.animate(withDuration: 0.3) {
            toastLabel.alpha = 1
        }
        
        UIView.animate(
            withDuration: 0.3,
            delay: duration,
            options: .curveEaseOut
        ) {
            toastLabel.alpha = 0
        } completion: { _ in
            toastLabel.removeFromSuperview()
        }
    }
}
