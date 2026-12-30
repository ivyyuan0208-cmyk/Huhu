import SwiftUI

extension Journal {
    static var file: URL? {
        guard let id = Bundle.main.bundleIdentifier else { return nil }
        let base = id.hasSuffix(".widget") ? String(id.dropLast(7)) : id
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group." + base)?
            .appendingPathComponent("journal.json")
    }
}

struct Room: View {
    let time: Date
    var body: some View {
        GeometryReader { geo in
            let night = !(7..<19).contains(Calendar.current.component(.hour, from: time))
            let side = max(geo.size.width, geo.size.height) * 1.04
            Image(uiImage: UIImage(named: "Huhu") ?? UIImage())
                .resizable()
                .frame(width: 2 * side, height: side)
                .offset(x: (geo.size.width - side)/2 - (night ? side : 0),
                        y: (geo.size.height - side)/2)
        }.clipped().accessibilityHidden(true)
    }
}
