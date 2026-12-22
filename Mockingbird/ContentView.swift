import SwiftUI
import Playgrounds

struct ContentView: View {
    var body: some View {
      VStack(alignment: .center) {
        Text(.appDescription)
          .multilineTextAlignment(.center)
        Text(Localizable.Settings.equalizer)
        Text(Localizable.totalTracks(20))
      }
      .padding()
    }
}

#Preview {
    ContentView()
}

#Playground {
    _ = 1 + 2
}
