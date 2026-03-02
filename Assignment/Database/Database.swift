//
//  Database.swift
//  Assignment
//
//  Created by vimal raj on 01/03/26.
//

import Foundation
import UIKit
import CoreData
import ObjectMapper

class Database {
        
    static func insertPhotos(photosList: [PhotosList], completion: @escaping (Result<Void, Error>) -> Void) {
        
        let context = CoreDataManager.shared.newBackgroundContext()
        
        context.perform {
            for photo in photosList {
                let entity = PhotoEntity(context: context)
                entity.id = Int64(photo.id ?? 0)
                entity.albumId = Int64(photo.albumId ?? 0)
                entity.title = photo.title
                entity.url = photo.url
                entity.thumbnailUrl = photo.thumbnailUrl
            }
            
            do {
                try context.save()
                DispatchQueue.main.async {
                    completion(.success(()))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
        
    static func fetchPhotosPage(page: Int, limit: Int = 20, completion: @escaping (Result<[PhotosList], Error>) -> Void) {
        
        let context = CoreDataManager.shared.viewContext
        
        context.perform {
            let request: NSFetchRequest<PhotoEntity> = PhotoEntity.fetchRequest()
            request.fetchLimit = limit
            request.fetchOffset = (page - 1) * limit
            request.sortDescriptors = [
                NSSortDescriptor(key: "id", ascending: true)
            ]
            
            do {
                let results = try context.fetch(request)
                
                let photos = results.map {
                    PhotosList(
                        albumId: Int($0.albumId),
                        id: Int($0.id),
                        title: $0.title ?? "",
                        url: $0.url ?? "",
                        thumbnailUrl: $0.thumbnailUrl ?? ""
                    )
                }
                
                DispatchQueue.main.async {
                    completion(.success(photos))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    static func fetchDetailWithID(byId id: Int, completion: @escaping (Result<PhotosList?, Error>) -> Void) {
        
        let context = CoreDataManager.shared.viewContext
        
        context.perform {
            let request: NSFetchRequest<PhotoEntity> = PhotoEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %d", id)
            request.fetchLimit = 1
            
            do {
                if let entity = try context.fetch(request).first {
                    
                    let model = PhotosList(
                        albumId: Int(entity.albumId),
                        id: Int(entity.id),
                        title: entity.title ?? "",
                        url: entity.url ?? "",
                        thumbnailUrl: entity.thumbnailUrl ?? ""
                    )
                    
                    DispatchQueue.main.async {
                        completion(.success(model))
                    }
                    
                } else {
                    DispatchQueue.main.async {
                        completion(.success(nil))
                    }
                }
                
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    static func updateTitle(title: String, id: Int, completion: @escaping (Result<Void, Error>) -> Void) {
        
        let context = CoreDataManager.shared.newBackgroundContext()
        context.perform {
            
            let request: NSFetchRequest<PhotoEntity> = PhotoEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %d", id)
            request.fetchLimit = 1
            
            do {
                if let entity = try context.fetch(request).first {
                    entity.title = title
                    try context.save()
                }
                
                DispatchQueue.main.async {
                    completion(.success(()))
                }
                
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    static func deletePhoto(id: Int, completion: @escaping (Result<Void, Error>) -> Void) {
        
        let bgContext = CoreDataManager.shared.newBackgroundContext()
        
        bgContext.perform {
            
            let request: NSFetchRequest<PhotoEntity> = PhotoEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %d", id)
            request.fetchLimit = 1
            
            do {
            
                if let entity = try bgContext.fetch(request).first {
                    bgContext.delete(entity)
                    try bgContext.save()
                }
                
                DispatchQueue.main.async {
                    completion(.success(()))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    static func deleteAllPhotos(completion: @escaping (Result<Void, Error>) -> Void) {
        
        let container = CoreDataManager.shared.persistentContainer
        let bgContext = container.newBackgroundContext()
        
        bgContext.perform {
            let fetchRequest: NSFetchRequest<NSFetchRequestResult> =
            PhotoEntity.fetchRequest()
            
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            deleteRequest.resultType = .resultTypeObjectIDs
            
            do {
                let result = try bgContext.execute(deleteRequest) as? NSBatchDeleteResult
                
                if let objectIDs = result?.result as? [NSManagedObjectID] {
                    
                    let changes: [AnyHashable: Any] = [
                        NSDeletedObjectsKey: objectIDs
                    ]
                    
                    NSManagedObjectContext.mergeChanges(
                        fromRemoteContextSave: changes,
                        into: [CoreDataManager.shared.viewContext]
                    )
                }
                CoreDataManager.shared.viewContext.reset()
                bgContext.reset()
                
                DispatchQueue.main.async {
                    completion(.success(()))
                }
                
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
}
