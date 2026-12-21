import SwiftUI

struct Tomato: View {
  var body: some View {
    GeometryReader { geometry in
      let unit = geometry.size.width / 100
      ZStack {
        Ellipse()
          .fill(Color(red: 0.93, green: 0.32, blue: 0.24).gradient)
          .frame(width: 92 * unit, height: 79 * unit)
          .offset(y: 9 * unit)
        Capsule()
          .fill(.white.opacity(0.5))
          .frame(width: 8 * unit, height: 17 * unit)
          .rotationEffect(.degrees(32))
          .offset(x: -28 * unit, y: -3 * unit)
        ForEach([-64.0, 10.0, 68.0], id: \.self) { angle in
          Ellipse()
            .fill(Color(red: 0.17, green: 0.53, blue: 0.32))
            .frame(width: 15 * unit, height: 32 * unit)
            .offset(y: -10 * unit)
            .rotationEffect(.degrees(angle))
            .offset(y: -23 * unit)
        }
      }
      .frame(width: geometry.size.width, height: geometry.size.height)
    }
  }
}
