import SwiftUI
import SwiftData

// orders page
struct OrderView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \OrderItem.orderNumber) private var orders: [OrderItem]

    @State private var searchText = ""
    @State private var pendingDeletion: [OrderItem] = []

    var body: some View {
        NavigationStack {
            VStack {
                // search
                TextField("Search orders...", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.none)
                    .padding(.horizontal)

                if filteredOrders().isEmpty {
                    Spacer()
                    Image(systemName: "shippingbox")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.gray)
                    Text("No orders found")
                        .font(.headline)
                        .foregroundColor(.gray)
                    Spacer()
                } else {
                    // confirm delete
                    if !pendingDeletion.isEmpty {
                        VStack(spacing: 8) {
                            Text("Are you sure you want to delete this order?")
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
                        ForEach(filteredOrders()) { order in
                            NavigationLink(destination: OrderDetailView(order: order)) {
                                OrderRowView(order: order)
                            }
                        }
                        .onDelete(perform: deleteOrders)
                    }
                }
            }
            .navigationTitle("My Orders")
        }
    }

    // search by product name
    func filteredOrders() -> [OrderItem] {
        if searchText.isEmpty {
            return orders
        }

        var result: [OrderItem] = []
        for order in orders {
            if order.productName.contains(searchText) {
                result.append(order)
            }
        }
        return result
    }

    private func deleteOrders(offsets: IndexSet) {
        let list = filteredOrders()
        pendingDeletion = offsets.map { list[$0] }
    }

    // delete order
    private func confirmDeletion() {
        withAnimation {
            for order in pendingDeletion {
                modelContext.delete(order)
            }
        }
        pendingDeletion = []
    }
}

// order row
struct OrderRowView: View {
    let order: OrderItem

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Order #\(order.orderNumber)")
                    .font(.headline)
                Spacer()
                StatusBadge(status: order.status)
            }

            HStack(spacing: 15) {
                Image(order.icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 55, height: 55)
                    .cornerRadius(10)

                VStack(alignment: .leading) {
                    Text(order.productName)
                        .fontWeight(.bold)
                    Text("AED \(order.price)")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.top, 5)
        .padding(.bottom, 5)
    }
}

// status (green or blue)
struct StatusBadge: View {
    let status: String

    var body: some View {
        HStack(spacing: 4) {
            if status == "Delivered" {
                Image(systemName: "checkmark.circle.fill")
            } else {
                Image(systemName: "box.truck.fill")
            }
            Text(status)
        }
        .font(.subheadline)
        .fontWeight(.bold)
        .padding(6)
        .background(status == "Delivered" ? Color.green.opacity(0.2) : Color.blue.opacity(0.2))
        .foregroundColor(status == "Delivered" ? .green : .blue)
        .cornerRadius(10)
    }
}

// order details page
struct OrderDetailView: View {
    let order: OrderItem

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Image(order.icon)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .frame(height: 160)
                .cornerRadius(16)

            Text(order.productName)
                .font(.title2)
                .fontWeight(.bold)

            StatusBadge(status: order.status)

            Text("Order number: #\(order.orderNumber)")
            Text("Quantity: \(order.quantity)")
            Text("Total: AED \(order.price)")
            Text("Deliver to: \(order.address)")

            if let place = order.deliveryAddress {
                Text("Phone: \(place.phone)")
            }

            Spacer()

            if order.status == "In Transit" {
                Button(action: markDelivered) {
                    Text("Mark as Delivered")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                }
            }
        }
        .padding()
        .navigationTitle("Order #\(order.orderNumber)")
        .navigationBarTitleDisplayMode(.inline)
    }

    // update status
    func markDelivered() {
        order.status = "Delivered"
    }
}

#Preview {
    OrderView()
        .modelContainer(for: [CartItem.self, OrderItem.self, Address.self])
}
