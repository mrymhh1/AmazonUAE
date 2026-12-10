import Foundation
import SwiftUI
import SwiftData

struct Product: Identifiable {
    var id: UUID = UUID()
    var name: String
    var fullName: String
    var price: Int
    var icon: String
    var category: String
    var rating: Double
    var features: [String]
}

let allProducts: [Product] = [
    Product(name: "MacBook Air", fullName: "MacBook Air (13-inch, M3)", price: 3999,
            icon: "Laptop", category: "Devices", rating: 4.8,
            features: ["Apple M3 chip", "13-inch Retina display",
                       "Lightweight and portable", "Long battery life"]),

    Product(name: "AirPods Max", fullName: "AirPods Max", price: 1899,
            icon: "HeadPhone", category: "Audio", rating: 4.7,
            features: ["High-fidelity audio", "Active Noise Cancellation",
                       "Spatial audio", "20 hours of battery"]),

    Product(name: "Apple Watch Series 10", fullName: "Apple Watch Series 10", price: 1599,
            icon: "SmartWatch", category: "Watches", rating: 4.9,
            features: ["Thinnest Apple Watch", "Bigger display",
                       "Sleep tracking", "Fast charging"]),

    Product(name: "Instax Mini 12", fullName: "Fujifilm Instax Mini 12", price: 449,
            icon: "Camera", category: "Cameras", rating: 4.6,
            features: ["Instant photos", "Automatic exposure",
                       "Selfie mirror", "Easy to use"]),

    Product(name: "iPhone 18 Pro", fullName: "iPhone 18 Pro (256GB)", price: 5099,
            icon: "iPhone", category: "Devices", rating: 4.9,
            features: ["A20 Pro chip", "Variable aperture camera",
                       "Up to 36 hours video playback", "Titanium design"]),

    Product(name: "iPad Air", fullName: "iPad Air (11-inch, M2)", price: 2499,
            icon: "iPad", category: "Devices", rating: 4.8,
            features: ["Apple M2 chip", "11-inch Liquid Retina display",
                       "Works with Apple Pencil", "Touch ID"]),

    Product(name: "JBL Flip 6", fullName: "JBL Flip 6 Portable Speaker", price: 449,
            icon: "Speaker", category: "Audio", rating: 4.6,
            features: ["Powerful sound", "Waterproof and dustproof",
                       "12 hours of playtime", "Bluetooth connection"]),

    Product(name: "PlayStation 5", fullName: "Sony PlayStation 5 Slim", price: 1899,
            icon: "PlayStation", category: "Gaming", rating: 4.9,
            features: ["Ultra-fast SSD", "4K gaming",
                       "DualSense controller", "1TB storage"])
]

let categories = ["All", "Devices", "Audio", "Watches", "Cameras", "Gaming"]

let deliveryFee = 15

@Model
class CartItem: Identifiable {
    @Attribute(.unique) var id: UUID = UUID()
    var productName: String
    var price: Int
    var icon: String
    var quantity: Int

    init(productName: String, price: Int, icon: String, quantity: Int) {
        self.productName = productName
        self.price = price
        self.icon = icon
        self.quantity = quantity
    }
}

@Model
class OrderItem: Identifiable {
    @Attribute(.unique) var id: UUID = UUID()
    var orderNumber: Int
    var productName: String
    var price: Int
    var icon: String
    var quantity: Int
    var address: String
    var status: String
    var deliveryAddress: Address?

    init(orderNumber: Int, productName: String, price: Int, icon: String,
         quantity: Int, address: String, deliveryAddress: Address? = nil,
         status: String = "In Transit") {
        self.orderNumber = orderNumber
        self.productName = productName
        self.price = price
        self.icon = icon
        self.quantity = quantity
        self.address = address
        self.deliveryAddress = deliveryAddress
        self.status = status
    }
}

@Model
class Address: Identifiable {
    @Attribute(.unique) var id: UUID = UUID()
    var title: String
    var details: String
    var phone: String
    var latitude: Double
    var longitude: Double

    init(title: String, details: String, phone: String, latitude: Double, longitude: Double) {
        self.title = title
        self.details = details
        self.phone = phone
        self.latitude = latitude
        self.longitude = longitude
    }
}

func addToCart(product: Product, quantity: Int, cartItems: [CartItem], modelContext: ModelContext) {
    var found = false

    for item in cartItems {
        if item.productName == product.name {
            item.quantity += quantity
            found = true
        }
    }

    if !found {
        let newItem = CartItem(productName: product.name, price: product.price,
                               icon: product.icon, quantity: quantity)
        modelContext.insert(newItem)
    }
}
