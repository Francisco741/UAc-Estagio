import SwiftUI
import UIKit

struct PlayerPhotoPlaceholder: View {
    let url: String?
    
    private static let cache = NSCache<NSURL, UIImage>()
    @State private var uiImage: UIImage?
    
    var body: some View {
        Group {
            if let urlString = url,
               let url = URL(string: urlString)
            {
                if let image = uiImage ?? PlayerPhotoPlaceholder.cache.object(forKey: url as NSURL) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "person.circle")
                        .resizable()
                        .scaledToFit()
                        .padding(6)
                        .onAppear {
                            Task {
                                if let (data, _) = try? await URLSession.shared.data(from: url),
                                   let fetched = UIImage(data: data)
                                {
                                    PlayerPhotoPlaceholder.cache.setObject(fetched, forKey: url as NSURL)
                                    uiImage = fetched
                                }
                            }
                        }
                }
            } else {
                Image(systemName: "person.circle")
                    .resizable()
                    .scaledToFit()
                    .padding(6)
            }
        }
        .clipShape(Circle())
        .frame(width: 40, height: 40)
    }
}
