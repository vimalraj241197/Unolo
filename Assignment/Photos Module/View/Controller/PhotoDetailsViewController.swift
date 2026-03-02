//
//  PhotoDetailsViewController.swift
//  Assignment
//
//  Created by vimal raj on 01/03/26.
//

import UIKit
import SDWebImage

protocol PhotoDetailsDelegate {
    func detailsDeleted(id: Int)
    func updateDetail(id: Int)
}

class PhotoDetailsViewController: BaseViewController {
    
    @IBOutlet weak var photoImgView: UIImageView!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var editBtn: UIButton!
    @IBOutlet weak var deleteBtn: UIButton!
    
    var photoDetail: PhotosList?
    var delegate: PhotoDetailsDelegate?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        navigationItem.title = "Details"
        setBackNavigationButton()
        setData()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        photoImgView.layer.cornerRadius = 10
        editBtn.layer.cornerRadius = editBtn.layer.frame.height / 2
        deleteBtn.layer.cornerRadius = deleteBtn.layer.frame.height / 2
    }
    
    // To configure data
    func setData() {
        if let data = photoDetail {
            titleLbl.text = data.title
            photoImgView.sd_imageTransition = .fade(duration: 0.3)
            photoImgView.sd_setImage(
                with: URL(string: data.thumbnailUrl ?? ""),
                placeholderImage: UIImage(named: "placeholder")
            )
        }
    }
    
    override func backTapped() {
        guard let id = photoDetail?.id else { return }
        self.delegate?.updateDetail(id: id)
        self.navigationController?.popViewController(animated: true)
    }
    
    func fetchWithId(id: Int) {
        Database.fetchDetailWithID(byId: id) { result in
            switch result {
            case.success(let photo):
                self.photoDetail = photo
                self.setData()
            case.failure:
                Toast.show(message: "Failed to fetch details at the moment. Please try again later.", in: self.view)
            }
        }
    }
    
    // Action for button
    @IBAction func actionOnEdit(sender: UIButton) {
        if let data = self.photoDetail, let title = data.title, let id = data.id {
            self.showEditAlert(title: "Edit", message: title, placeholder: "Enter title") { newTitle in
                if !newTitle.isEmpty {
                    Database.updateTitle(title: newTitle, id: id) { result in
                        switch result {
                        case.success:
                            self.fetchWithId(id: id)
                        case.failure:
                            Toast.show(message: "Failed to update the title at the moment. Please try again later.", in: self.view)
                        }
                    }
                }
            }
        }
    }
    
    @IBAction func actionOnDelete(sender: UIButton) {
        if let data = self.photoDetail, let id = data.id {
            self.showDeleteAlert(title: "Delete Photo", message: "Are you sure want to delete?") {
                Database.deletePhoto(id: id) { result in
                    switch result {
                    case .success:
                        self.delegate?.detailsDeleted(id: id)
                        self.navigationController?.popViewController(animated: true)
                        break
                    case .failure:
                        Toast.show(message: "Failed to delete. Please try again later...", in: self.view)
                    }
                }
            }
        }
    }
}
