//
//  ViewModel.swift
//  MovieBrowser
//
//  Created by Peng Wu on 2025-10-06.
//

import Foundation
import CoreData
import SwiftUI

class ViewModel: NSObject, ObservableObject {
    
    // Could apply a mock url protocol for unit tests
    let session: URLSession
    
    let urlList = "https://raw.githubusercontent.com/TradeRev/tr-ios-challenge/master/list.json"
    let urlDetail = "https://raw.githubusercontent.com/TradeRev/tr-ios-challenge/master/details/%d.json"
    let urlRecommedations = "https://raw.githubusercontent.com/TradeRev/tr-ios-challenge/master/details/recommended/%d.json"
    
    
    // For pop up alerts/errors
    var error: Error? = nil {
        didSet {
            shouldShowAlert = error != nil
        }
    }
    @Published var shouldShowAlert: Bool = false
    
    // Movie list
    @Published var list: [Movie] = []
    
    // Movie details
    var detailsList: [String: MovieDetails] = [:]
    @Published var presentDetails: MovieDetails?
    
    // Movie recommendations
    @Published var recommends: [Movie] = []
    var recommendationList: [String: [Movie]] = [:]
    @Published var recommendDetails: MovieDetails?
    
    // Core data
    fileprivate var managedObjectContext: NSManagedObjectContext
    
    init(session: URLSession = URLSession.shared, persistentController: PersistenceController = PersistenceController.shared) {
        self.session = session
        
        self.managedObjectContext = persistentController.container.viewContext
        
        super.init()
    }
    
    @MainActor
    func getMovieList() {
        // delete all saved core data and re-fetch
        Task {
            do {
                try deleteAllMovieObjects()
                try deleteAllMovieDetailsObjects()
                await refreshData()
            } catch {
                self.error = error
                debugPrint("Failed to deletion data: \(error.localizedDescription)")
            }
        }
    }
    
    @MainActor
    func resetData() {
        // delete all including in memory data and re-fetch
        list = []
        detailsList = [:]
        recommends = []
        recommendationList = [:]
        getMovieList()
    }
    
    @MainActor
    func refreshData() async {
        // return saved data if possible
        do {
            // preparing for core data fetching
            let fetchRequest: NSFetchRequest<MovieObject> = MovieObject.fetchRequest()
            fetchRequest.sortDescriptors = [NSSortDescriptor(key: "id", ascending: true)]
            let dataManager = NSFetchedResultsController(fetchRequest: fetchRequest,
                                                         managedObjectContext: managedObjectContext,
                                                         sectionNameKeyPath: nil,
                                                         cacheName: nil)
            try dataManager.performFetch()
            
            if let results = dataManager.fetchedObjects {
                list = results.compactMap{
                    Movie(id: Int($0.id), name: $0.name ?? "", thumbnail: $0.thumbnail ?? "", year: Int($0.year), likes: $0.likes)
                }
                return
            }
        } catch {
            self.error = error
            debugPrint("error in fetching saved data")
        }
        
        // fetch from API
        guard let url = URL(string: urlList) else {
            debugPrint("url error movie list")
            self.error = ModelError.invalidUrlList
            return
        }
        let request = URLRequest(url: url)
        
        do {
            let (data, _) = try await session.data(for: request)
            let movieList = try JSONDecoder().decode(Movies.self, from: data)
            
            _ = try movieList.movies.compactMap{[weak self] movie in
                // save to core data
                try self?.addOrUpdateMovieObject(movie)
            }
            self.list = movieList.movies
            
        } catch(let error) {
            debugPrint("Error fetching data list \(error.localizedDescription)")
            self.error = error
        }
    }
    
    @MainActor
    func fetchMoviewDetails(by id: Int, isRecommended: Bool = false) async throws {
        // Get movie details from API
        let urlDetail = String(format: self.urlDetail, id)
        guard let url = URL(string: urlDetail) else {
            debugPrint("url error movie detail with id: \(id)")
            self.error = ModelError.invalidUrlDetail
            return
        }
        let request = URLRequest(url: url)
        let key = String(id)
        let (data, _) = try await session.data(for: request)
        let details = try JSONDecoder().decode(MovieDetails.self, from: data)
        // May save into core data as well if necessary
        self.detailsList[key] = details
        if isRecommended {
            // get details info for recommended movies
            self.recommendDetails = details
        } else {
            // details for those in movie list
            self.presentDetails = details
        }
    }
    
    @MainActor
    func getDetail(by id: Int, isRecommended: Bool = false) {
        // try to get movie details from in-memory saved data first
        let key = String(id)
        if let details = detailsList[key] {
            if isRecommended {
                self.recommendDetails = details
            } else {
                self.presentDetails = details
            }
            return
        }
        
        Task {
            do {
                try await fetchMoviewDetails(by: id, isRecommended: isRecommended)
            } catch(let error) {
                debugPrint("Error fetching data details \(error.localizedDescription)")
                self.error = error
            }
        }
    }
    
    @MainActor
    func getRecommadations(by id: Int) {
        // check in memory saving first
        let key = String(id)
        if let recommends = recommendationList[key] {
            self.recommends = recommends
            return
        }
        // fetch from API
        let urlRecommend = String(format: self.urlRecommedations, id)
        guard let url = URL(string: urlRecommend) else {
            debugPrint("url error movie recommendation with id \(id)")
            self.error = ModelError.invalidUrlRecommends
            return
        }
        let request = URLRequest(url: url)
        
        Task {
            do {
                let (data, _) = try await session.data(for: request)
                let recommendations = try JSONDecoder().decode(Movies.self, from: data)
                // May apply core data here as well
                self.recommendationList[key] = recommendations.movies
                self.recommends = recommendations.movies
            } catch(let error) {
                debugPrint("Error fetching data details \(error.localizedDescription)")
                self.error = error
            }
        }
    }
}


extension ViewModel {
    func saveData() throws {
        if managedObjectContext.hasChanges {
            try managedObjectContext.save()
        }
    }

    func addOrUpdateMovieObject(_ movie: Movie) throws {
        let fetchRequest: NSFetchRequest<MovieObject> = MovieObject.fetchRequest()
        fetchRequest.returnsObjectsAsFaults = false
        fetchRequest.predicate = NSPredicate(format: "id == %d", Int64(movie.id))
        let result = try managedObjectContext.fetch(fetchRequest)
        var item: MovieObject
        if result.count == 1 {
            item = result[0]
        } else if result.isEmpty {
            item = MovieObject(context: managedObjectContext)
        } else {
            try deleteMovieObject(with: movie.id)
            try addOrUpdateMovieObject(movie)
            return
        }
        
        item.id = Int64(movie.id)
        item.name = movie.name
        item.thumbnail = movie.thumbnail
        item.year = Int64(movie.year)
        try saveData()
    }
    
    func deleteMovieObject(with id: Int) throws {
        let coordinator = managedObjectContext.persistentStoreCoordinator
        let fetchRequest: NSFetchRequest<MovieObject> = MovieObject.fetchRequest()
        guard let request = fetchRequest as? NSFetchRequest<NSFetchRequestResult> else {
            throw ModelError.invalidRequest
        }
        fetchRequest.predicate = NSPredicate(format: "id == %d", Int64(id))
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        try coordinator?.execute(deleteRequest, with: managedObjectContext)
    }
    
    func deleteAllMovieObjects() throws {
        let fetchRequest: NSFetchRequest<MovieObject> = MovieObject.fetchRequest()
        guard let request = fetchRequest as? NSFetchRequest<NSFetchRequestResult> else {
            throw ModelError.invalidRequest
        }
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        try managedObjectContext.execute(deleteRequest)
    }
    
    func deleteMovieDetailsObject(with id: Int) throws {
        let coordinator = managedObjectContext.persistentStoreCoordinator
        let fetchRequest: NSFetchRequest<MovieDetailsObject> = MovieDetailsObject.fetchRequest()
        guard let request = fetchRequest as? NSFetchRequest<NSFetchRequestResult> else {
            throw ModelError.invalidRequest
        }
        fetchRequest.predicate = NSPredicate(format: "id == %d", Int64(id))
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        try coordinator?.execute(deleteRequest, with: managedObjectContext)
    }
    
    func deleteAllMovieDetailsObjects() throws {
        let fetchRequest: NSFetchRequest<MovieDetailsObject> = MovieDetailsObject.fetchRequest()
        guard let request = fetchRequest as? NSFetchRequest<NSFetchRequestResult> else {
            throw ModelError.invalidRequest
        }
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        try managedObjectContext.execute(deleteRequest)
    }
    
    func updateLikes(_ details: MovieDetails) {
        self.detailsList[String(details.id)] = details
        if let index = self.list.firstIndex(where: {$0.id == details.id}) {
            list[index].likes = details.likes
        }
    }
    
}
