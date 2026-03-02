//
//  BookListViewModel.swift
//  JamesBuckleyCTM
//
//  Created by James Buckley on 01/03/2026.
//

import Foundation
import Combine
import Network

enum BookListViewState {
    case empty
    case loading
    case loaded
    case refreshing
    case error
}

final class BookListViewModel: ObservableObject {
    
    @Published var state: BookListViewState = .empty
    @Published var books: [Book] = []
    @Published var errorMessage: String?
    @Published var alertMessage: String?
    
    private let networkService: NetworkServiceProtocol
    private let cacheService: CacheServiceProtocol
    private let networkMonitor = NWPathMonitor()
    private var isConnected: Bool = false
    
    init(
        networkService: NetworkServiceProtocol = NetworkService(),
        cacheService: CacheServiceProtocol = CacheService()
    ) {
        self.networkService = networkService
        self.cacheService = cacheService
        
        startNetworkMonitoring()
    }
    
    private func startNetworkMonitoring() {
        networkMonitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                guard let self else { return }
                
                let wasConnected = self.isConnected
                self.isConnected = (path.status == .satisfied) ? true : false
                
                if !wasConnected && self.isConnected {
                    switch self.state {
                    case .error, .empty:
                        await self.fetchBooks()
                    default:
                        break
                    }
                }
            }
        }
        networkMonitor.start(queue: DispatchQueue(label: "NetworkMonitor"))
    }
    
    func fetchBooks() async {
        switch state {
        case .loaded, .loading, .refreshing:
            return
        case .empty, .error:
            break
        }
        
        if isConnected {
            await fetchFromNetwork()
        } else {
            loadFromCache()
        }
    }
    
    private func fetchFromNetwork() async {
        state = .loading
        
        do {
            let response: SubjectResponse = try await networkService.fetch(
                from: "/subjects/science_fiction.json",
                queryItems: [URLQueryItem(name: "limit", value: "20")]
            )
            
            let fetchedBooks = await downloadCoverImages(for: response.works)
            
            do {
                try cacheService.save(fetchedBooks, forKey: "sci_fi_books")
            } catch {
                alertMessage = "Books loaded but couldn't be saved for offline use."
            }
            
            books = fetchedBooks
            state = .loaded
            
        } catch {
            alertMessage = "Failed to fetch books: \(error.localizedDescription)"
            loadFromCache()
        }
    }
    
    private func loadFromCache() {
        do {
            let savedBooks: [Book] = try cacheService.load(forKey: "sci_fi_books")
            books = savedBooks
            state = .loaded
        } catch is CacheService.Error {
            errorMessage = "No internet connection. Please connect and try again."
            state = .error
        } catch {
            errorMessage = "Failed to load saved books: \(error.localizedDescription)"
            state = .error
        }
    }
    
    private func downloadCoverImages(for books: [Book]) async -> [Book] {
        var result = books
        
        await withTaskGroup(of: (Int, Data?).self) { group in
            for (index, book) in books.enumerated() {
                let url = book.coverURL
                group.addTask {
                    guard let url else { return (index, nil) }
                    let data = try? await URLSession.shared.data(from: url).0
                    return (index, data)
                }
            }
            for await (index, data) in group {
                result[index].coverImageData = data
            }
        }
        
        return result
    }
    
    func reload() async {
        if !isConnected {
            alertMessage = "No internet connection. Please try again when online."
            return
        }
        books = []
        state = .empty
        await fetchBooks()
    }
    
    func deleteAll() {
        do {
            try cacheService.remove(forKey: "sci_fi_books")
        } catch {
            alertMessage = "Failed to clear cache: \(error.localizedDescription)"
        }
        books = []
        state = .empty
    }
    
    #if DEBUG
    func setConnected(_ connected: Bool) {
        isConnected = connected
    }
    #endif
}
