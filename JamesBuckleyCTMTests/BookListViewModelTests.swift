//
//  BookListViewModelTests.swift
//  JamesBuckleyCTMTests
//
//  Created by James Buckley on 01/03/2026.
//

import XCTest
@testable import JamesBuckleyCTM

@MainActor
final class BookListViewModelTests: XCTestCase {
    
    private var mockNetwork: MockNetworkService!
    private var mockCache: MockCacheService!
    
    override func setUp() {
        super.setUp()
        mockNetwork = MockNetworkService()
        mockCache = MockCacheService()
    }
    
    private func makeViewModel(isConnected: Bool = true) -> BookListViewModel {
        let vm = BookListViewModel(
            networkService: mockNetwork,
            cacheService: mockCache
        )
        vm.setConnected(isConnected)
        return vm
    }
    
    private func makeMockBooks() -> [Book] {
        [
            Book(
                title: "Dune",
                authors: [Author(name: "Frank Herbert")],
                coverID: 123,
                coverImageData: nil
            ),
            Book(
                title: "Neuromancer",
                authors: [Author(name: "William Gibson")],
                coverID: 456,
                coverImageData: nil
            )
        ]
    }
    
    // MARK: - Initial State
    
    func testInitialStateIsEmpty() {
        let vm = makeViewModel()
        XCTAssertEqual(vm.state, .empty)
        XCTAssertTrue(vm.books.isEmpty)
    }
    
    // MARK: - Network Success
    
    func testFetchBooksFromNetworkLoadsBooks() async {
        let response = SubjectResponse(works: makeMockBooks())
        mockNetwork.result = .success(response)
        
        let vm = makeViewModel(isConnected: true)
        await vm.fetchBooks()
        
        XCTAssertEqual(vm.state, .loaded)
        XCTAssertEqual(vm.books.count, 2)
        XCTAssertEqual(vm.books[0].title, "Dune")
        XCTAssertEqual(vm.books[1].title, "Neuromancer")
    }
    
    func testFetchBooksCachesAfterNetworkSuccess() async {
        let response = SubjectResponse(works: makeMockBooks())
        mockNetwork.result = .success(response)
        
        let vm = makeViewModel(isConnected: true)
        await vm.fetchBooks()
        
        XCTAssertNotNil(mockCache.storage["sci_fi_books"])
    }
    
    // MARK: - Network Failure with Cache
    
    func testFetchBooksFallsBackToCacheOnNetworkFailure() async {
        try? mockCache.save(makeMockBooks(), forKey: "sci_fi_books")
        mockNetwork.result = .failure(NetworkService.Error.unknown(NSError(domain: "", code: -1)))
        
        let vm = makeViewModel(isConnected: true)
        await vm.fetchBooks()
        
        XCTAssertEqual(vm.state, .loaded)
        XCTAssertEqual(vm.books.count, 2)
        XCTAssertEqual(vm.books[0].title, "Dune")
    }
    
    // MARK: - Both Fail
    
    func testFetchBooksShowsErrorWhenBothNetworkAndCacheFail() async {
        mockNetwork.result = .failure(NetworkService.Error.unknown(NSError(domain: "", code: -1)))
        mockCache.shouldFailOnLoad = true
        
        let vm = makeViewModel(isConnected: true)
        await vm.fetchBooks()
        
        XCTAssertEqual(vm.state, .error)
        XCTAssertNotNil(vm.errorMessage)
    }
    
    // MARK: - Offline
    
    func testFetchBooksOfflineLoadsCacheDirectly() async {
        try? mockCache.save(makeMockBooks(), forKey: "sci_fi_books")
        
        let vm = makeViewModel(isConnected: false)
        await vm.fetchBooks()
        
        XCTAssertEqual(vm.state, .loaded)
        XCTAssertEqual(vm.books.count, 2)
    }
    
    func testFetchBooksOfflineNoCacheShowsError() async {
        mockCache.shouldFailOnLoad = true
        
        let vm = makeViewModel(isConnected: false)
        await vm.fetchBooks()
        
        XCTAssertEqual(vm.state, .error)
        XCTAssertNotNil(vm.errorMessage)
    }
    
    // MARK: - Reload
    
    func testReloadResetsStateAndFetches() async {
        let response = SubjectResponse(works: makeMockBooks())
        mockNetwork.result = .success(response)
        
        let vm = makeViewModel(isConnected: true)
        await vm.fetchBooks()
        XCTAssertEqual(vm.state, .loaded)
        
        await vm.reload()
        
        XCTAssertEqual(vm.state, .loaded)
        XCTAssertEqual(vm.books.count, 2)
    }
    
    func testReloadOfflineShowsAlert() async {
        let vm = makeViewModel(isConnected: false)
        
        await vm.reload()
        
        XCTAssertNotNil(vm.alertMessage)
    }
    
    // MARK: - Delete All
    
    func testDeleteAllClearsBooksAndCache() async {
        let response = SubjectResponse(works: makeMockBooks())
        mockNetwork.result = .success(response)
        
        let vm = makeViewModel(isConnected: true)
        await vm.fetchBooks()
        XCTAssertEqual(vm.books.count, 2)
        
        vm.deleteAll()
        
        XCTAssertEqual(vm.state, .empty)
        XCTAssertTrue(vm.books.isEmpty)
        XCTAssertNil(mockCache.storage["sci_fi_books"])
    }
    
    // MARK: - Author Name
    
    func testBookAuthorNameReturnsFirstAuthor() {
        let book = makeMockBooks()[0]
        XCTAssertEqual(book.authorName, "Frank Herbert")
    }
    
    func testBookAuthorNameReturnsUnknownWhenEmpty() {
        let book = Book(title: "Test", authors: [], coverID: nil, coverImageData: nil)
        XCTAssertEqual(book.authorName, "Unknown Author")
    }
}
