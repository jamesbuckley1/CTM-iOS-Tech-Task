//
//  BookRowView.swift
//  JamesBuckleyCTM
//
//  Created by James Buckley on 01/03/2026.
//

import SwiftUI

struct BookRowView: View {
    
    let book: Book
    
    var body: some View {
        HStack(spacing: 12) {
            coverImage
                .frame(width: 60, height: 90)
                .clipShape(RoundedRectangle(cornerRadius: 6))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title)
                    .font(.headline)
                    .lineLimit(2)
                
                Text(book.authorName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
    
    @ViewBuilder
    private var coverImage: some View {
        if let data = book.coverImageData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
        } else if let url = book.coverURL {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    imagePlaceholder
                case .empty:
                    ProgressView()
                @unknown default:
                    imagePlaceholder
                }
            }
        } else {
            imagePlaceholder
        }
    }
    
    private var imagePlaceholder: some View {
        Image(systemName: "photo")
            .foregroundStyle(.secondary)
            .frame(width: 60, height: 90)
            .background(Color(.systemGray6))
    }
}

#Preview {
    BookRowView(book: Book(
        title: "Dune",
        authors: [Author(name: "Frank Herbert")],
        coverID: 123,
        coverImageData: nil
    ))
}
