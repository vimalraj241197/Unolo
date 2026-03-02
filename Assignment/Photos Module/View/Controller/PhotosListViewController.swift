//
//  PhotosListViewController.swift
//  unolo Assignment
//
//  Created by vimal raj on 28/02/26.
//

import UIKit
import RxSwift
import RxCocoa
import Reachability

class PhotosListViewController: BaseViewController {
    
    @IBOutlet var imagesTableView: UITableView!
    @IBOutlet weak var noDataView: UIView!
    
    private var photosViewModel = PhotosViewModel()
    private let disposeBag = DisposeBag()
    private var reachability: Reachability?
    private let bag = DisposeBag()
    
    var photosList: [PhotosList] = []
    
    var currentPage = 1
    let limit = 20
    var isLoadingPage = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        initNetworkObserver()
        navigationItem.title = "Photos"
        
        setupBindings()
        imagesTableView.register(UINib(nibName: "PhotosTableViewCell",bundle: nil), forCellReuseIdentifier: "PhotosTableViewCell")
        setupNavigationButton()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        do {
            try reachability?.startNotifier()
        } catch {
            print("Reachability failed to start")
        }
        reachability?.stopNotifier()
    }
    
    private func setupBindings() {
        photosViewModel
            .error
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { (error) in
                switch error {
                case .unauthorizedError(let message):
                    Toast.show(message: message, in: self.view)
                    break
                case .internetError(let message):
                    Toast.show(message: message, in: self.view)
                    break
                case .serverMessage(let message):
                    Toast.show(message: message, in: self.view)
                    break
                }
            })
            .disposed(by: disposeBag)
        
        photosViewModel
            .loading
            .distinctUntilChanged()
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { (isLoading) in
                isLoading ? CustomLoader.shared.show(on: self.view)
                : CustomLoader.shared.hide()
                
            })
            .disposed(by: disposeBag)
        
        photosViewModel
            .get_photos
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { (data) in
                self.photosList = data
                self.noDataView.isHidden = !self.photosList.isEmpty
                self.imagesTableView.reloadData()
            })
            .disposed(by: disposeBag)
        
        self.loadPage(page: self.currentPage)
    }
    
    private func initNetworkObserver(){
        reachability = try? Reachability()
        
        reachability?.whenUnreachable = { _ in
            DispatchQueue.main.async {
                Toast.show(message: "No internet connection. Make sure Wi-Fi or mobile data is turned on", in: self.view)
            }
        }
        
        reachability?.whenReachable = { _ in
            DispatchQueue.main.async {
                Toast.show(message: "Back Online", in: self.view)
            }
        }
    }
    
    func loadPage(page: Int) {
        Database.fetchPhotosPage(page: page) { result in
            switch result {
            case.success(let photos):
                if !photos.isEmpty {
                    DispatchQueue.main.async {
                        if page == 1 {
                            self.photosList = photos
                            self.imagesTableView.reloadData()
                        } else {
                            let startIndex = self.photosList.count
                            self.photosList.append(contentsOf: photos)
                            
                            let indexPaths = (startIndex..<self.photosList.count).map {
                                IndexPath(row: $0, section: 0)
                            }
                            
                            self.imagesTableView.insertRows(at: indexPaths, with: .fade)
                        }
                        self.noDataView.isHidden = !self.photosList.isEmpty
                    }
                } else {
                    self.photosViewModel.getPhotos()
                }
                
            case.failure:
                Toast.show(message: "Failed to fetch data from local database", in: self.view)
            }
        }
    }
    
    func loadNextPage() {
        isLoadingPage = true
        currentPage += 1
        
        self.loadPage(page: self.currentPage)
        
        isLoadingPage = false
    }
    
    func fetchFromDB() {
        Database.fetchPhotosPage(page: self.currentPage) { result in
            switch result {
            case.success(let photos):
                self.photosList = photos
                self.imagesTableView.reloadData()
            case.failure:
                Toast.show(message: "Failed to fetch data from local database", in: self.view)
            }
        }
    }
    
    override func refreshTapped() {
        self.showRefreshAlert(title: "Refresh Data", message: "This will delete all locally saved data and reload from server. Do you want to continue?") {
            self.noDataView.isHidden = false
            Database.deleteAllPhotos() { result in
                switch result {
                case.success():
                    self.photosList.removeAll()
                    self.imagesTableView.reloadData()
                    self.photosViewModel.getPhotos()
                case.failure:
                    Toast.show(message: "Failed to delete Local database. Try again after sometime.", in: self.view)
                }
            }
        }
    }
}

extension PhotosListViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return photosList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhotosTableViewCell", for: indexPath) as! PhotosTableViewCell
        cell.setData(photo: photosList[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "PhotoDetailsViewController") as! PhotoDetailsViewController
        vc.photoDetail = photosList[indexPath.row]
        vc.delegate = self
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        
        guard !isLoadingPage else { return }
        if indexPath.row == photosList.count - 5 {
            loadNextPage()
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        
        let data = photosList[indexPath.row]
        // DELETE
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") {_,_,_ in
            if let id = data.id {
                self.showDeleteAlert(title: "Delete Photo", message: "Are you sure want to delete?") {
                    Database.deletePhoto(id: id) { result in
                        switch result {
                        case .success():
                            self.removeDeletedItem(id: id)
                            break
                        case .failure:
                            Toast.show(message: "Failed to delete. Please try again later...", in: self.view)
                        }
                    }
                }
            }
        }
        deleteAction.image = UIImage(systemName: "trash")
        // EDIT
        let editAction = UIContextualAction(style: .normal,title: "Edit") { _,_,_ in
            if let title = data.title, let id = data.id {
                self.showEditAlert(title: "Edit", message: title, placeholder: "Enter title") { newTitle in
                    if !newTitle.isEmpty {
                        Database.updateTitle(title: newTitle, id: id) { result in
                            switch result {
                            case.success:
                                self.refreshEditedItem(id: id)
                                break
                            case.failure:
                                Toast.show(message: "Failed to update the title at the moment. Please try again later.", in: self.view)
                            }
                        }
                    } else {
                        Toast.show(message: "Please Enter a title...", in: self.view)
                    }
                }
            }
        }
        editAction.backgroundColor = .systemBlue
        editAction.image = UIImage(systemName: "pencil")
        
        let config = UISwipeActionsConfiguration(actions: [deleteAction, editAction])
        config.performsFirstActionWithFullSwipe = false
        
        return config
    }
}


extension PhotosListViewController: PhotoDetailsDelegate {
    func detailsDeleted(id: Int) {
        self.removeDeletedItem(id: id)
    }
    
    func updateDetail(id: Int) {
        self.refreshEditedItem(id: id)
    }
    
    func refreshEditedItem(id: Int) {
        Database.fetchDetailWithID(byId: id) { result in
            switch result {
                
            case .success(let updatedPhoto):
                guard let updatedPhoto else { return }
                
                if let index = self.photosList.firstIndex(where: { $0.id == id }) {
                    
                    self.photosList[index] = updatedPhoto
                    
                    let indexPath = IndexPath(row: index, section: 0)
                    self.imagesTableView.reloadRows(at: [indexPath],with: .automatic)
                }
                
            case .failure(let error):
                Toast.show(message: error.localizedDescription, in: self.view)
            }
        }
    }
    
    func removeDeletedItem(id: Int) {
        
        guard let index = photosList.firstIndex(where: { $0.id == id }) else { return }
        photosList.remove(at: index)
        
        let indexPath = IndexPath(row: index, section: 0)
        imagesTableView.deleteRows(at: [indexPath], with: .automatic)
    }
}
