import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false

    var body: some View {
        if isLoggedIn {
            TabView {
                ProductView()
                    .tabItem {
                        Image(systemName: "house")
                        Text("Home")
                    }

                CartView()
                    .tabItem {
                        Image(systemName: "cart")
                        Text("Cart")
                    }

                DeliveryLocationView()
                    .tabItem {
                        Image(systemName: "mappin.and.ellipse")
                        Text("Location")
                    }

                OrderView()
                    .tabItem {
                        Image(systemName: "shippingbox")
                        Text("Orders")
                    }

                ProfileView()
                    .tabItem {
                        Image(systemName: "person")
                        Text("Profile")
                    }
            }
        } else {
            SignUpView()
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [CartItem.self, OrderItem.self, Address.self])
}
