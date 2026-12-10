import SwiftUI
import SwiftData
import MapKit

// checkout page
struct CheckoutView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss

    @Query private var cartItems: [CartItem]
    @Query private var orders: [OrderItem]
    @Query(sort: \Address.title) private var addresses: [Address]

    @AppStorage("selectedAddress") private var selectedAddress: String = ""
    @AppStorage("lastOrderNumber") private var lastOrderNumber: Int = 1000

    @State private var chosenAddressID: UUID?
    @State private var showAddAddress = false
    @State private var orderPlaced = false
    @State private var paidAmount = 0
    @State private var firstOrderNumber = 0

    var body: some View {
        NavigationView {
            // order done
            if orderPlaced {
                VStack(spacing: 20) {
                    Spacer()

                    Image(systemName: "checkmark.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .foregroundColor(.green)

                    Text("Order Placed")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("Order #\(firstOrderNumber)")
                        .font(.headline)

                    Text("Total: AED \(paidAmount)")
                        .foregroundColor(.gray)

                    Text("Payment: Cash on Delivery")
                        .foregroundColor(.gray)

                    Text("Delivering to: \(selectedAddress)")
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)

                    Spacer()

                    Button(action: { dismiss() }) {
                        Text("Done")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(16)
                    }
                }
                .padding()
            } else {
                Form {
                    Section("Deliver To") {
                        if addresses.isEmpty {
                            Text("No addresses yet")
                                .foregroundColor(.gray)
                        }

                        ForEach(addresses) { address in
                            HStack {
                                Image(systemName: address.id == chosenAddressID ? "largecircle.fill.circle" : "circle")
                                    .foregroundColor(address.id == chosenAddressID ? .orange : .gray)

                                VStack(alignment: .leading) {
                                    Text(address.title)
                                        .fontWeight(.bold)

                                    Text(address.details)
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }
                            }
                            .onTapGesture {
                                chosenAddressID = address.id
                            }
                        }

                        // show address on map
                        if let address = chosenAddress() {
                            Map(interactionModes: .all) {
                                Marker(address.title,
                                       systemImage: "mappin.circle",
                                       coordinate: CLLocationCoordinate2D(latitude: address.latitude,
                                                                          longitude: address.longitude))
                                    .tint(.orange)
                            }
                            .frame(height: 150)
                            .cornerRadius(12)
                        }

                        HStack {
                            Image(systemName: "plus")

                            Text("Add New Address")
                                .fontWeight(.bold)
                        }
                        .foregroundColor(.blue)
                        .onTapGesture {
                            showAddAddress = true
                        }
                    }

                    Section("Order Summary") {
                        ForEach(cartItems) { item in
                            HStack {
                                Text("\(item.quantity) x \(item.productName)")

                                Spacer()

                                Text("AED \(item.price * item.quantity)")
                            }
                        }

                        HStack {
                            Text("Delivery")

                            Spacer()

                            Text("AED \(deliveryFee)")
                        }

                        HStack {
                            Text("Total")
                                .fontWeight(.bold)

                            Spacer()

                            Text("AED \(subtotal() + deliveryFee)")
                                .fontWeight(.bold)
                        }
                    }

                    Section {
                        Button("Place Order") {
                            placeOrder()
                        }
                        // choose address first
                        .disabled(chosenAddressID == nil)

                        if chosenAddressID == nil {
                            Text("Please choose a delivery address")
                                .font(.subheadline)
                                .foregroundColor(.red)
                        }
                    }
                }
                .navigationTitle("Checkout")
                .onAppear {
                    loadSavedAddress()
                }
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") {
                            dismiss()
                        }
                    }
                }
                .sheet(isPresented: $showAddAddress) {
                    AddAddressView()
                }
            }
        }
    }

    // use saved address
    func loadSavedAddress() {
        for address in addresses {
            if selectedAddress == "\(address.title) - \(address.details)" {
                chosenAddressID = address.id
            }
        }
    }

    func chosenAddress() -> Address? {
        for address in addresses {
            if address.id == chosenAddressID {
                return address
            }
        }
        return nil
    }

    // total price
    func subtotal() -> Int {
        var total = 0

        for item in cartItems {
            total += item.price * item.quantity
        }

        return total
    }

    // place order
    func placeOrder() {
        var chosenAddress: Address? = nil

        for address in addresses {
            if address.id == chosenAddressID {
                chosenAddress = address
            }
        }

        if let address = chosenAddress {
            let addressText = "\(address.title) - \(address.details)"
            selectedAddress = addressText

            paidAmount = subtotal() + deliveryFee

            for order in orders {
                if order.orderNumber > lastOrderNumber {
                    lastOrderNumber = order.orderNumber
                }
            }

            firstOrderNumber = lastOrderNumber + 1
            var nextNumber = firstOrderNumber

            for item in cartItems {
                // save order
                let newOrder = OrderItem(
                    orderNumber: nextNumber,
                    productName: item.productName,
                    price: item.price * item.quantity,
                    icon: item.icon,
                    quantity: item.quantity,
                    address: addressText,
                    deliveryAddress: address
                )

                modelContext.insert(newOrder)

                lastOrderNumber = nextNumber
                nextNumber += 1
            }

            for item in cartItems {
                modelContext.delete(item)
            }

            // notification
            scheduleNotification(
                orderNumber: firstOrderNumber,
                address: addressText
            )

            orderPlaced = true
        }
    }
}

#Preview {
    CheckoutView()
        .modelContainer(for: [CartItem.self, OrderItem.self, Address.self])
}
