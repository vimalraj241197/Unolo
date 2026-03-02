//
//  BaseViewController.swift
//  unolo Assignment
//
//  Created by vimal raj on 28/02/26.
//

import Foundation
import UIKit

class BaseViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    func setBackNavigationButton() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "chevron.left"),
            style: .plain,
            target: self,
            action: #selector(backTapped)
        )
    }
    
    @objc func backTapped() {
    
    }
    
    func setupNavigationButton() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "arrow.clockwise"),
            style: .plain,
            target: self,
            action: #selector(refreshTapped)
        )
    }
    
    @objc func refreshTapped() {
        print("Base refresh tapped")
    }
    
    func showRefreshAlert(title: String, message: String, onRefresh: @escaping () -> Void) {
        let alert = UIAlertController(title: title, message: message,preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Refresh", style: .destructive) { _ in
            onRefresh()
        })
        
        present(alert, animated: true)
    }
    
    func showDeleteAlert(title: String, message: String, onConfirm: @escaping () -> Void) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(
            UIAlertAction(title: "Delete", style: .destructive) { _ in
                onConfirm()
            })
        present(alert, animated: true)
    }
    
    func showEditAlert(title: String, message: String? = nil, placeholder: String = "", onUpdate: @escaping (String) -> Void) {
        
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = placeholder
            textField.clearButtonMode = .whileEditing
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Update", style: .default) { _ in
            let text = alert.textFields?.first?.text ?? ""
            onUpdate(text)
        })
        
        present(alert, animated: true)
    }
}
