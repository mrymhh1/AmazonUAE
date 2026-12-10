import SwiftUI
import SwiftData

struct ProductDetailsView: View {
    let product: Product

    @Environment(\.modelContext) private var modelContext
    @Query private var cartItems: [CartItem]

    @State private var quantity = 1
    @State private var showAlert = false

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Image(product.icon)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .frame(height: 200)
                .cornerRadius(16)

            Text(product.fullName)
                .font(.title2)
                .fontWeight(.bold)

            HStack(spacing: 3) {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                Text(String(format: "%.1f", product.rating))
                    .foregroundColor(.gray)
            }

            Text("AED \(product.price)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.orange)

            VStack(alignment: .leading, spacing: 6) {
                ForEach(product.features, id: \.self) { feature in
                    Text(feature)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)

            HStack(spacing: 20) {
                Button("-") {
                    if quantity > 1 {
                        quantity -= 1
                    }
                }
                .font(.title2)

                Text("\(quantity)")
                    .font(.title2)
                    .fontWeight(.bold)

                Button("+") {
                    if quantity < 10 {
                        quantity += 1
                    }
                }
                .font(.title2)
            }
            .padding(.horizontal, 20)
            .padding(.top, 5)
            .padding(.bottom, 5)
            .background(Color.gray.opacity(0.15))
            .cornerRadius(20)

            Spacer()

            Button(action: addButtonTapped) {
                HStack {
                    Image(systemName: "cart")
                    Text("Add to Cart")
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(16)
            }
        }
        .padding()
        .navigationTitle("Product Details")
        .navigationBarTitleDisplayMode(.inline)
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Added to Cart"),
                  message: Text("\(quantity) x \(product.name) added to your cart."),
                  dismissButton: .default(Text("OK")))
        }
    }

    func addButtonTapped() {
        addToCart(product: product, quantity: quantity,
                  cartItems: cartItems, modelContext: modelContext)
        showAlert = true
    }
}

#Preview {
    NavigationStack {
        ProductDetailsView(product: allProducts[0])
    }
    .modelContainer(for: [CartItem.self, OrderItem.self, Address.self])
}
