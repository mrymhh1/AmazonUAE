import SwiftUI
import SwiftData

// cart page
struct CartView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var cartItems: [CartItem]

    @State private var showCheckout = false
    @State private var pendingDeletion: [CartItem] = []

    var body: some View {
        NavigationStack {
            VStack {
                if cartItems.isEmpty {
                    Spacer()
                    Image(systemName: "cart")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.gray)
                    Text("Your cart is empty")
                        .font(.headline)
                        .foregroundColor(.gray)
                    Spacer()
                } else {
                    // confirm delete
                    if !pendingDeletion.isEmpty {
                        VStack(spacing: 8) {
                            Text("Are you sure you want to remove this item from the cart?")
                                .font(.subheadline)
                                .fontWeight(.bold)
                            HStack(spacing: 20) {
                                Button("Cancel") {
                                    pendingDeletion = []
                                }
                                Button("Delete") {
                                    confirmDeletion()
                                }
                                .foregroundColor(.red)
                                .fontWeight(.bold)
                            }
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }

                    List {
                        ForEach(cartItems) { item in
                            CartRowView(item: item)
                        }
                        .onDelete(perform: deleteItems)
                    }

                    VStack(spacing: 8) {
                        HStack {
                            Text("Subtotal")
                            Spacer()
                            Text("AED \(subtotal())")
                        }
                        HStack {
                            Text("Delivery")
                            Spacer()
                            Text("AED \(deliveryFee)")
                        }
                        HStack {
                            Text("Total")
                                .font(.title2)
                                .fontWeight(.bold)
                            Spacer()
                            Text("AED \(subtotal() + deliveryFee)")
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                    .padding(.horizontal)

                    Button(action: { showCheckout = true }) {
                        Text("Checkout")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(16)
                    }
                    .padding()
                }
            }
            .navigationTitle("My Cart")
            .sheet(isPresented: $showCheckout) {
                CheckoutView()
            }
        }
    }

    // total price
    func subtotal() -> Int {
        var total = 0
        for item in cartItems {
            total += item.price * item.quantity
        }
        return total
    }

    private func deleteItems(offsets: IndexSet) {
        pendingDeletion = offsets.map { cartItems[$0] }
    }

    // delete item
    private func confirmDeletion() {
        withAnimation {
            for item in pendingDeletion {
                modelContext.delete(item)
            }
        }
        pendingDeletion = []
    }
}

// cart item row
struct CartRowView: View {
    let item: CartItem

    var body: some View {
        HStack(spacing: 15) {
            Image(item.icon)
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)
                .cornerRadius(10)

            VStack(alignment: .leading, spacing: 6) {
                Text(item.productName)
                    .font(.headline)
                Text("AED \(item.price)")
                    .foregroundColor(.gray)

                HStack(spacing: 15) {
                    Image(systemName: "minus.circle")
                        .font(.title2)
                        .onTapGesture {
                            if item.quantity > 1 {
                                item.quantity -= 1
                            }
                        }

                    Text("\(item.quantity)")
                        .fontWeight(.bold)

                    Image(systemName: "plus.circle")
                        .font(.title2)
                        .onTapGesture {
                            if item.quantity < 10 {
                                item.quantity += 1
                            }
                        }
                }
            }

            Spacer()
        }
        .padding(.top, 5)
        .padding(.bottom, 5)
    }
}

#Preview {
    CartView()
        .modelContainer(for: [CartItem.self, OrderItem.self, Address.self])
}
