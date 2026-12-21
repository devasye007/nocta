import Foundation

/// Picks an SF Symbol for words that have an obvious picture, used by the Visual and Codestyle Visual styles.
enum WordIcon {
    private static let table: [String: String] = [
        "love": "heart.fill", "heart": "heart.fill", "hearts": "heart.fill", "baby": "heart.fill", "kiss": "heart.fill",
        "night": "moon.stars.fill", "moon": "moon.fill", "midnight": "moon.stars.fill", "dark": "moon.fill", "stars": "star.fill", "star": "star.fill",
        "sun": "sun.max.fill", "sunshine": "sun.max.fill", "summer": "sun.max.fill", "morning": "sunrise.fill", "light": "lightbulb.fill",
        "fire": "flame.fill", "burn": "flame.fill", "burning": "flame.fill", "hot": "flame.fill", "flame": "flame.fill",
        "rain": "cloud.rain.fill", "storm": "cloud.bolt.fill", "thunder": "cloud.bolt.fill", "cloud": "cloud.fill", "clouds": "cloud.fill", "snow": "snowflake", "cold": "snowflake",
        "ocean": "water.waves", "sea": "water.waves", "water": "drop.fill", "tears": "drop.fill", "cry": "drop.fill", "crying": "drop.fill", "wave": "water.waves",
        "city": "building.2.fill", "town": "building.2.fill", "street": "road.lanes", "road": "road.lanes", "car": "car.fill", "drive": "car.fill", "driving": "car.fill",
        "money": "dollarsign.circle.fill", "cash": "dollarsign.circle.fill", "gold": "dollarsign.circle.fill", "rich": "dollarsign.circle.fill", "diamond": "diamond.fill", "diamonds": "diamond.fill",
        "dance": "figure.dance", "dancing": "figure.dance", "party": "party.popper.fill", "music": "music.note", "song": "music.note", "sing": "music.mic", "radio": "dot.radiowaves.left.and.right",
        "phone": "phone.fill", "call": "phone.fill", "text": "message.fill", "home": "house.fill", "house": "house.fill",
        "time": "clock.fill", "clock": "clock.fill", "minute": "clock.fill", "hour": "clock.fill", "hours": "clock.fill", "tonight": "moon.stars.fill",
        "eyes": "eye.fill", "eye": "eye.fill", "see": "eye.fill", "hand": "hand.raised.fill", "hands": "hand.raised.fill",
        "fly": "airplane", "flying": "airplane", "sky": "cloud.sun.fill", "heaven": "cloud.sun.fill", "angel": "wand.and.stars", "magic": "wand.and.stars",
        "crown": "crown.fill", "king": "crown.fill", "queen": "crown.fill", "game": "gamecontroller.fill", "key": "key.fill", "lock": "lock.fill",
        "gun": "scope", "bullet": "scope", "ring": "circle.circle", "flower": "camera.macro", "flowers": "camera.macro", "rose": "camera.macro",
    ]

    static func symbol(for word: String) -> String? {
        let cleaned = word.lowercased().trimmingCharacters(in: CharacterSet.letters.inverted)
        return table[cleaned]
    }
}
