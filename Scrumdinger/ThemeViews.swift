import SwiftUI
import ThemeKit

struct ThemeView: View {
    var theme: Theme
    var body: some View {
        Text(theme.name)
            .padding(10)
            .frame(maxWidth: .infinity)
            .background(theme.mainColor)
            .foregroundColor(theme.accentColor)
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    ThemeView(theme: .buttercup)
}
