import SwiftUI

extension View {
    func textStyle(_ style: TextStyle) -> some View {
        font(.custom(style.weight.rawValue, size: style.size, relativeTo: .body))
            .tracking(style.size * style.tracking)
            .lineHeight(.multiple(factor: style.lineHeight / style.size))
    }
}
