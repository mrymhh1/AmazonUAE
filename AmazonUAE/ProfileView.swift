import SwiftUI
import SwiftData

struct ProfileView: View {
    @Query private var orders: [OrderItem]

    @AppStorage("userName") private var userName: String = ""
    @AppStorage("userEmail") private var userEmail: String = ""
    @AppStorage("userPhone") private var userPhone: String = ""
    @AppStorage("selectedAddress") private var selectedAddress: String = ""
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false

    var body: some View {
        NavigationStack {
            Form {
                Section("My Information") {
                    TextField("Full name", text: $userName)

                    TextField("Email", text: $userEmail)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)

                    if !userEmail.isEmpty && !isEmailValid() {
                        Text("Enter a valid email")
                            .font(.subheadline)
                            .foregroundColor(.red)
                    }

                    TextField("Phone (05XXXXXXXX)", text: $userPhone)
                        .keyboardType(.numberPad)

                    if !userPhone.isEmpty && !isPhoneValid() {
                        Text("Phone must be 10 digits")
                            .font(.subheadline)
                            .foregroundColor(.red)
                    }
                }

                Section("Delivery Address") {
                    if selectedAddress.isEmpty {
                        Text("No address selected")
                            .foregroundColor(.gray)
                    } else {
                        Text(selectedAddress)
                    }
                }

                Section("My Activity") {
                    HStack {
                        Text("Total orders")
                        Spacer()
                        Text("\(orders.count)")
                            .fontWeight(.bold)
                    }

                    HStack {
                        Text("Delivered")
                        Spacer()
                        Text("\(deliveredCount())")
                            .fontWeight(.bold)
                    }
                }

                Section("Settings") {
                    Toggle("Dark Mode", isOn: $isDarkMode)

                    Button("Enable Notifications") {
                        requestNotificationPermission()
                    }

                    Text("If you choose Don't Allow, you can still use the app and turn notifications on later from Settings.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }

                Section("Account") {
                    Button("Log Out") {
                        isLoggedIn = false
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Profile")
        }
    }

    func isEmailValid() -> Bool {
        if userEmail.contains("@") && userEmail.contains(".") {
            return true
        }
        return false
    }

    func isPhoneValid() -> Bool {
        if userPhone.count == 10 && Int(userPhone) != nil {
            return true
        }
        return false
    }

    func deliveredCount() -> Int {
        var count = 0

        for order in orders {
            if order.status == "Delivered" {
                count += 1
            }
        }

        return count
    }
}

#Preview {
    ProfileView()
        .modelContainer(for: [
            CartItem.self,
            OrderItem.self,
            Address.self
        ])
}
