import SwiftUI
import SwiftData

// home page
struct ProductView: View {
    @Query private var cartItems: [CartItem]

    @AppStorage("userName") private var userName: String = ""

    @State private var searchText = ""
    @State private var selectedCategory = "All"

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Hello, \(userName.isEmpty ? "there" : userName)")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("What are you shopping for today?")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "cart.fill")
                        Text("\(cartCount())")
                            .fontWeight(.bold)
                    }
                    .padding(10)
                    .background(Color.orange.opacity(0.15))
                    .foregroundColor(.orange)
                    .cornerRadius(20)
                }
                .padding(.horizontal)

                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Search for products...", text: $searchText)
                        .autocapitalization(.none)
                }
                .padding(12)
                .background(Color.gray.opacity(0.12))
                .cornerRadius(14)
                .padding(.horizontal)

                NavigationLink(destination: ProductDetailsView(product: allProducts[2])) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.black)
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.blue.opacity(0.55))

                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("NEW ARRIVAL")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.orange)
                                Text("Apple Watch Series 10")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Text("Now AED 1,599")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.8))
                                Text("Shop Now")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .padding(.horizontal, 14)
                                    .padding(.top, 6)
                                    .padding(.bottom, 6)
                                    .background(Color.orange)
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                            }
                            Spacer()
                            Image("SmartWatch")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 100, height: 100)
                        }
                        .padding()
                    }
                    .frame(height: 140)
                }
                .padding(.horizontal)

                Picker("Category", selection: $selectedCategory) {
                    ForEach(categories, id: \.self) { category in
                        Text(category)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)

                List {
                    ForEach(filteredProducts()) { product in
                        NavigationLink(destination: ProductDetailsView(product: product)) {
                            ProductRowView(product: product)
                        }
                    }

                    if filteredProducts().isEmpty {
                        Text("No products found")
                            .foregroundColor(.gray)
                    }
                }
            }
            .navigationTitle("Amazon UAE")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // search and category
    func filteredProducts() -> [Product] {
        var result: [Product] = []
        for product in allProducts {
            let matchesCategory = selectedCategory == "All" || product.category == selectedCategory
            let matchesSearch = searchText.isEmpty || product.name.contains(searchText)
            if matchesCategory && matchesSearch {
                result.append(product)
            }
        }
        return result
    }

    func cartCount() -> Int {
        var count = 0
        for item in cartItems {
            count += item.quantity
        }
        return count
    }
}

// product row
struct ProductRowView: View {
    let product: Product

    var body: some View {
        HStack(spacing: 15) {
            Image(product.icon)
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .padding(6)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(14)

            VStack(alignment: .leading, spacing: 5) {
                Text(product.name)
                    .font(.headline)

                HStack(spacing: 3) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.subheadline)
                    Text(String(format: "%.1f", product.rating))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }

                Text("AED \(product.price)")
                    .font(.headline)
                    .foregroundColor(.orange)

                Text("View Details")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .padding(.horizontal, 12)
                    .padding(.top, 6)
                    .padding(.bottom, 6)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(14)
            }
        }
        .padding(.top, 6)
        .padding(.bottom, 6)
    }
}

#Preview {
    ProductView()
        .modelContainer(for: [CartItem.self, OrderItem.self, Address.self])
}
