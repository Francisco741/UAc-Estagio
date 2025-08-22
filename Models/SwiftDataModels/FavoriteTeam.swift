import SwiftData

@Model
final class FavoriteTeam {
    @Attribute(.unique) var id: Int
    var name: String
    var logoUrl: String?
    var country: String?
    var founded: Int?
    var venueName: String?
    var venueCity: String?
    var venueCapacity: Int?
    var venueSurface: String?
    var venueImageUrl: String?

    init(id: Int,
         name: String,
         logoUrl: String?,
         country: String?,
         founded: Int?,
         venueName: String?,
         venueCity: String?,
         venueCapacity: Int?,
         venueSurface: String?,
         venueImageUrl: String?)
    {
        self.id = id
        self.name = name
        self.logoUrl = logoUrl
        self.country = country
        self.founded = founded
        self.venueName = venueName
        self.venueCity = venueCity
        self.venueCapacity = venueCapacity
        self.venueSurface = venueSurface
        self.venueImageUrl = venueImageUrl
    }
}
