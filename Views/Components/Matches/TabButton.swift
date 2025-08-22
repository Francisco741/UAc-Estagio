import SwiftUI

struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? Color(red: 0.0, green: 0.5, blue: 0.0) : Color(red: 0.0, green: 0.5, blue: 0.0))
                .padding(.bottom, 8)
                .overlay(
                    Rectangle()
                        .frame(height: 2)
                        .foregroundColor(isSelected ? Color(red: 0.0, green: 0.5, blue: 0.0) : .clear)
                        .offset(y: 4),
                    alignment: .bottom
                )
        }
    }
}
