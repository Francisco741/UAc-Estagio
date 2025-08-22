import SwiftUI
import UIKit

struct TeamLogoPlaceholder: View {
    let imageUrl: String?
    let size: CGFloat
    
    private static let cache = NSCache<NSURL, UIImage>()
    @State private var uiImage: UIImage?
    
    init(imageUrl: String?, size: CGFloat = 50) {
        self.imageUrl = imageUrl
        self.size = size
    }
    
    var body: some View {
        Group {
            if let urlString = imageUrl,
               let url = URL(string: urlString)
            {
                if let image = uiImage ?? TeamLogoPlaceholder.cache.object(forKey: url as NSURL) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                } else {
                    Image(systemName: "shield.slash")
                        .resizable()
                        .scaledToFit()
                        .padding(6)
                        .onAppear {
                            Task {
                                if let (data, _) = try? await URLSession.shared.data(from: url),
                                   let fetched = UIImage(data: data)
                                {
                                    TeamLogoPlaceholder.cache.setObject(fetched, forKey: url as NSURL)
                                    uiImage = fetched
                                }
                            }
                        }
                }
            } else {
                Image(systemName: "shield.slash")
                    .resizable()
                    .scaledToFit()
                    .padding(6)
            }
        }
        .frame(width: size, height: size)
    }
}
