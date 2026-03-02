//
//  PhotosViewModel.swift
//  unolo Assignment
//
//  Created by vimal raj on 28/02/26.
//

import Foundation
import RxSwift
import RxCocoa
import SwiftyJSON
import ObjectMapper

class PhotosViewModel {
    
    public let get_photos = PublishSubject<[PhotosList]>()
    public let loading = BehaviorSubject<Bool>(value: false)
    public let error : PublishSubject<APIError> = PublishSubject()
    
    private let disposable = DisposeBag()
    
    public func getPhotos() {
        
        self.loading.onNext(true)
        APIManager.requestData(url: "/photos", method: .get, data: nil, completion: { (result) in
            switch result {
            case .success(let returnJson) :
                if let jsonString = returnJson.rawString() {
                    let photos = Mapper<PhotosList>().mapArray(JSONString: jsonString)
                    
                    //Insert Data into Local BD
                    Database.insertPhotos(photosList: photos ?? []) { result in
                        switch result {
                        case .success:
                            //Fetch Data into Local BD
                            self.fetchData()
                            
                            break
                        case .failure:
                            self.error.onNext(.serverMessage("Insertion Failed. Please try again later."))
                        }
                    }
                } else {
                    self.error.onNext(.serverMessage("Invalid response"))
                }
            case .failure(let failure) :
                switch failure {
                case .connectionError:
                    self.error.onNext(.internetError("Check your Internet connection."))
                case .authorizationError(let errorJson):
                    self.error.onNext(.unauthorizedError(errorJson["message"].stringValue))
                default:
                    self.error.onNext(.serverMessage("Something went wrong, please try again"))
                }
            }
        })
    }
    
    func fetchData() {
        Database.fetchPhotosPage(page: 1) { result in
            switch result {
            case .success(let photos):
                self.get_photos.onNext(photos)
                self.loading.onNext(false)
                
                break
            case .failure:
                self.error.onNext(.serverMessage("Fetching Failed. Please try again later."))
            }
        }   
    }
}

