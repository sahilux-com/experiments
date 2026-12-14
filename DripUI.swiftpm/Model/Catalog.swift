import Foundation

// Dummy content for the three screens. All copy and prices are placeholders.

struct Product: Identifiable {
    let id = UUID()
    let art: Art
    /// Card backdrop, `0xRRGGBB`.
    let background: UInt32
    let tag: String
    let name: String
    let price: String
    let mrp: String
    let off: String
}

struct Brand: Identifiable {
    let id: String
    let name: String
    /// SF Symbol standing in for the brand logo.
    let symbol: String
    let products: [Product]
}

struct OverviewItem: Identifiable {
    let id = UUID()
    let art: Art
    /// Drawn on a grey tile, like a product photo that kept its backdrop.
    var tile = false
}

struct OverviewRow: Identifiable {
    let title: String
    var isCurrent = false
    let items: [OverviewItem]

    var id: String { title }
}

struct Upgrade: Identifiable {
    let level: Int
    let gift: String
    let nextGift: String

    var id: Int { level }
    var label: String { level < 10 ? "0\(level)" : "\(level)" }
    var spend: String { Catalog.rupees(level * 1500) }

    var ordinal: String {
        let suffix: String
        switch (level % 10, level % 100) {
        case (_, 11...13): suffix = "th"
        case (1, _): suffix = "st"
        case (2, _): suffix = "nd"
        case (3, _): suffix = "rd"
        default: suffix = "th"
        }
        return "\(level)\(suffix)"
    }
}

enum Catalog {
    /// "₹1,500". Plain thousands grouping, which matches Indian grouping below one lakh.
    static func rupees(_ amount: Int) -> String {
        let digits = String(amount)
        var grouped = ""
        for (offset, digit) in digits.reversed().enumerated() {
            if offset > 0 && offset % 3 == 0 {
                grouped.append(",")
            }
            grouped.append(digit)
        }
        return "₹" + String(grouped.reversed())
    }

    static let brands: [Brand] = [
        Brand(id: "rare-rabbit", name: "Rare Rabbit", symbol: "hare", products: [
            Product(art: .tee(color: 0xA8616A), background: 0xF0EDE8, tag: "Oversized fit",
                    name: "Men Oversized Graphic Printed T-shirt", price: "₹1,828", mrp: "₹2,999", off: "39% OFF"),
            Product(art: .shirt(color: 0xB08A3E, pattern: .diamond), background: 0xE0E0E0, tag: "Good for weekends",
                    name: "Men Regular Fit Geometric Print Shirt", price: "₹1,849", mrp: "₹3,699", off: "50% OFF"),
            Product(art: .shirt(color: 0x1F4A36, long: true), background: 0xEBE8DC, tag: "Date night ready",
                    name: "Holand Regular Fit Shirt", price: "₹1,899", mrp: "₹3,799", off: "50% OFF"),
            Product(art: .polo(color: 0x24352F), background: 0xE6E6E4, tag: "Everyday staple",
                    name: "Men Slim Fit Polo T-shirt", price: "₹1,499", mrp: "₹2,999", off: "50% OFF"),
            Product(art: .shirt(color: 0xE7C3CB, long: true, pattern: .stripe), background: 0xF0EDE8, tag: "Office to dinner",
                    name: "Men Striped Cotton Shirt", price: "₹1,999", mrp: "₹3,999", off: "50% OFF"),
        ]),
        Brand(id: "bonkers-corner", name: "Bonkers Corner", symbol: "line.3.horizontal", products: [
            Product(art: .tee(color: 0xE9D9C8, sleeves: 0x1A1D36, mark: 0x7A6A8A), background: 0xECEBE7, tag: "Street favourite",
                    name: "Raglan Sleeve Graphic T-shirt", price: "₹899", mrp: "₹1,799", off: "50% OFF"),
            Product(art: .tee(color: 0x14161C, mark: 0x6B4FA0), background: 0xE0E0E0, tag: "Oversized fit",
                    name: "Oversized Back Print T-shirt", price: "₹799", mrp: "₹1,599", off: "50% OFF"),
            Product(art: .trousers(color: 0x1C4FA8, wide: 2), background: 0xF0EDE8, tag: "Loose and easy",
                    name: "Relaxed Fit Track Pants", price: "₹1,199", mrp: "₹2,399", off: "50% OFF"),
            Product(art: .tee(color: 0x9C1620, mark: 0x1F5A3A), background: 0xEBE8DC, tag: "Bold pick",
                    name: "Boxy Fit Cotton T-shirt", price: "₹749", mrp: "₹1,499", off: "50% OFF"),
        ]),
        Brand(id: "north-loom", name: "North Loom", symbol: "circle.fill", products: [
            Product(art: .shirt(color: 0x18181B, long: true), background: 0xECEBE7, tag: "After hours",
                    name: "Men Embellished Party Shirt", price: "₹2,099", mrp: "₹3,499", off: "40% OFF"),
            Product(art: .shirt(color: 0xD9BCC0, long: true, pockets: true), background: 0xE0E0E0, tag: "Layer it",
                    name: "Twill Overshirt With Pockets", price: "₹2,299", mrp: "₹3,899", off: "41% OFF"),
            Product(art: .trousers(color: 0x3A2A24, wide: 2), background: 0xF0EDE8, tag: "Wide leg",
                    name: "Pleated Wide Leg Trousers", price: "₹1,799", mrp: "₹2,999", off: "40% OFF"),
        ]),
        Brand(id: "studio-nine", name: "Studio Nine", symbol: "diamond", products: [
            Product(art: .cap(color: 0xD2B48C, brim: 0x6B3D22, panel: 0xE3CAA3), background: 0xECEBE7, tag: "Top it off",
                    name: "Two Tone Baseball Cap", price: "₹599", mrp: "₹999", off: "40% OFF"),
            Product(art: .tee(color: 0x4B1D24, sleeves: 0xD9C9A8, neck: 0xD9C9A8), background: 0xE0E0E0, tag: "Game day",
                    name: "Varsity Jersey T-shirt", price: "₹999", mrp: "₹1,999", off: "50% OFF"),
            Product(art: .trousers(color: 0x8F9A84, wide: 0), background: 0xEBE8DC, tag: "Smart casual",
                    name: "Slim Fit Chinos", price: "₹1,399", mrp: "₹2,799", off: "50% OFF"),
        ]),
    ]

    /// Feed overview: one row per feed card. `isCurrent` marks the card you came from.
    static let overview: [OverviewRow] = [
        OverviewRow(title: "Socks that pop", items: [
            OverviewItem(art: .sock(color: 0xC62828, cuff: 0x111111, toe: 0xF2B01E)),
            OverviewItem(art: .sock(color: 0x8D9299, cuff: 0xC62828)),
            OverviewItem(art: .sock(color: 0x15161A, cuff: 0x15161A)),
            OverviewItem(art: .sock(color: 0x27508A, cuff: 0xE0A81E), tile: true),
            OverviewItem(art: .sock(color: 0x101114, cuff: 0x101114)),
        ]),
        OverviewRow(title: "Your first-pick tee", items: [
            OverviewItem(art: .tee(color: 0x0E1020, neck: 0xF1F1F1, stripes: 0x3F5FD0)),
            OverviewItem(art: .tee(color: 0xEAD8C8, sleeves: 0x171A33, mark: 0x7A6A8A)),
            OverviewItem(art: .tee(color: 0x141518, mark: 0x6B4FA0)),
            OverviewItem(art: .tee(color: 0x6E1A22, sleeves: 0x3B3526, neck: 0xE8DCC0, mark: 0x2B2B33)),
            OverviewItem(art: .tee(color: 0xA3121C, mark: 0x1F5A3A)),
        ]),
        OverviewRow(title: "Trousers that fit right", items: [
            OverviewItem(art: .trousers(color: 0xCDB9A5, wide: 2)),
            OverviewItem(art: .trousers(color: 0x1247A6, wide: 1)),
            OverviewItem(art: .trousers(color: 0x101114, wide: 2)),
            OverviewItem(art: .trousers(color: 0x2B1D1A, wide: 2)),
            OverviewItem(art: .trousers(color: 0x8D9A84, wide: 0)),
        ]),
        OverviewRow(title: "Cap it", items: [
            OverviewItem(art: .cap(color: 0x2F66A8, brim: 0x1C3A5E, panel: 0x5A9BD1), tile: true),
            OverviewItem(art: .cap(color: 0xD21F26, brim: 0xB3151C), tile: true),
            OverviewItem(art: .cap(color: 0x111216, brim: 0x0C0D10, mark: 0x7A5A2A)),
            OverviewItem(art: .cap(color: 0x6B3D22, brim: 0xD2B48C, panel: 0xDCC19A)),
            OverviewItem(art: .cap(color: 0x6F7379, brim: 0x585C62, mark: 0x2A2C30)),
        ]),
        OverviewRow(title: "Scents people remember", items: [
            OverviewItem(art: .bottle(glass: 0x8FB4D6, top: 0x9AA0A8, shape: .flask, label: false)),
            OverviewItem(art: .bottle(glass: 0xEEEAE6, top: 0x6B2F1C, shape: .slim)),
            OverviewItem(art: .bottle(glass: 0xCFC5A6, top: 0xC9CCD2, shape: .flask)),
            OverviewItem(art: .bottle(glass: 0xE4E2DC, top: 0x111111, shape: .square)),
            OverviewItem(art: .bottle(glass: 0x5F8FD0, top: 0xB9BEC6, shape: .square)),
        ]),
        OverviewRow(title: "Brands on Drip", isCurrent: true, items: [
            OverviewItem(art: .shirt(color: 0x18181B, long: true)),
            OverviewItem(art: .shirt(color: 0xD9BCC0, long: true, pockets: true)),
            OverviewItem(art: .shirt(color: 0xEFC9D2, long: true, pattern: .stripe)),
            OverviewItem(art: .polo(color: 0x24352F)),
            OverviewItem(art: .tee(color: 0xA8616A)),
        ]),
    ]

    /// Rewards ladder: one upgrade per ₹1,500 of lifetime spend.
    static let upgrades: [Upgrade] = {
        let gifts = [
            "Adidas Set of 3 Socks",
            "Smoor Chocolate Truffles Hamper",
            "Canvas Tote Bag",
            "Scented Candle Duo",
            "Leather Card Holder",
            "Travel Perfume Set",
            "Steel Water Bottle",
            "Wireless Earbuds",
            "Weekender Duffle",
            "Limited Edition Sneakers",
        ]
        return gifts.indices.map { index in
            Upgrade(level: index + 1, gift: gifts[index], nextGift: gifts[(index + 1) % gifts.count])
        }
    }()
}
