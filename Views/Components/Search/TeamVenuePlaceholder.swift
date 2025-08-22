import SwiftUI
import UIKit

struct TeamVenuePlaceholder: View {
    let imageUrl: String?
    private static let cache = NSCache<NSURL, UIImage>()
    @State private var uiImage: UIImage?
    
    var body: some View {
        Group {
            if let urlString = imageUrl,
               let url = URL(string: urlString)
            {
                if let image = uiImage ?? TeamVenuePlaceholder.cache.object(forKey: url as NSURL) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "sportscourt")
                        .resizable()
                        .scaledToFit()
                        .padding(8)
                        .onAppear {
                            Task {
                                if let (data, _) = try? await URLSession.shared.data(from: url),
                                   let fetched = UIImage(data: data)
                                {
                                    TeamVenuePlaceholder.cache.setObject(fetched, forKey: url as NSURL)
                                    uiImage = fetched
                                }
                            }
                        }
                }
            } else {
                Image(systemName: "sportscourt")
                    .resizable()
                    .scaledToFit()
                    .padding(8)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: 200)
        .clipped()
    }
}
