//
//  BookListView.swift
//  JamesBuckleyCTM
//
//  Created by James Buckley on 28/02/2026.
//

import SwiftUI

struct BookListView: View {
    
    @StateObject private var viewModel = BookListViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                switch viewModel.state {
                case .empty:
                    emptyView
                case .loading:
                    Color(.systemBackground)
                case .refreshing, .loaded:
                    bookList
                case .error:
                    errorView
                }
                
                if viewModel.state == .loading || viewModel.state == .refreshing {
                    loadingOverlay
                }
            }
            .navigationTitle("Sci-Fi Books")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        viewModel.deleteAll()
                    } label: {
                        Image(systemName: "trash")
                            .font(.title3)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .disabled(viewModel.state == .error || viewModel.state == .empty || viewModel.state == .loading)
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await viewModel.reload() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.title3)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .disabled(viewModel.state == .loading || viewModel.state == .refreshing)
                }
            }
            .alert("Error", isPresented: Binding(
                get: { viewModel.alertMessage != nil },
                set: { if !$0 { viewModel.alertMessage = nil } }
            )) {
                Button("OK") { viewModel.alertMessage = nil }
            } message: {
                Text(viewModel.alertMessage ?? "")
            }
            .task {
                await viewModel.fetchBooks()
            }
        }
    }
    
    // MARK: - Book List
    
    private var bookList: some View {
        List(viewModel.books) { book in
            BookRowView(book: book)
        }
        .listStyle(.plain)
    }
    
    // MARK: - Empty View
    
    private var emptyView: some View {
        ContentUnavailableView {
            Label("No Books", systemImage: "books.vertical")
        } description: {
            Text("No books available. Tap refresh to download.")
        } actions: {
            Button("Refresh") {
                Task { await viewModel.reload() }
            }
            .buttonStyle(.borderedProminent)
        }
    }
    
    // MARK: - Error View
    
    private var errorView: some View {
        ContentUnavailableView {
            Label("Something Went Wrong", systemImage: "wifi.slash")
        } description: {
            Text(viewModel.errorMessage ?? "Something went wrong.")
        } actions: {
            Button("Try Again") {
                Task { await viewModel.reload() }
            }
            .buttonStyle(.borderedProminent)
        }
    }
    
    // MARK: - Loading Overlay
    
    private var loadingOverlay: some View {
        VStack(spacing: 12) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Loading books...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .transition(.opacity)
    }
}

#Preview {
    BookListView()
}
