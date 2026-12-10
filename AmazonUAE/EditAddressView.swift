//
//  EditAddressView.swift
//  AmazonUAE
//
//  Created by Maryam on 07/12/2026.
//
import SwiftUI
import SwiftData

struct EditAddressView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("selectedAddress") private var savedDeliveryAddress: String = ""

    let address: Address

    @State private var title = ""
    @State private var details = ""
    @State private var phone = ""

    var body: some View {
        NavigationView {
            Form {
                Section("Current Address") {
                    Text("Name: \(address.title)")
                    Text("Address: \(address.details)")
                    Text("Phone: \(address.phone)")
                }

                Section("New Information") {
                    TextField(address.title, text: $title)
                    if !title.isEmpty && title.count < 2 {
                        Text("Name must be at least 2 letters")
                            .font(.subheadline)
                            .foregroundColor(.red)
                    }

                    TextField(address.details, text: $details)
                    if !details.isEmpty && details.count < 5 {
                        Text("Address is too short")
                            .font(.subheadline)
                            .foregroundColor(.red)
                    }

                    TextField(address.phone, text: $phone)
                        .keyboardType(.numberPad)
                    if !phone.isEmpty && !isPhoneValid() {
                        Text("Phone must be 10 digits")
                            .font(.subheadline)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Edit Address")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
                        dismiss()
                    }
                    .disabled(!isFormValid())
                }
            }
        }
    }

    func isPhoneValid() -> Bool {
        if phone.count == 10 && Int(phone) != nil {
            return true
        }
        return false
    }

    func isFormValid() -> Bool {
        if title.isEmpty && details.isEmpty && phone.isEmpty {
            return false
        }
        if !title.isEmpty && title.count < 2 {
            return false
        }
        if !details.isEmpty && details.count < 5 {
            return false
        }
        if !phone.isEmpty && !isPhoneValid() {
            return false
        }
        return true
    }

    func saveChanges() {
        let oldText = "\(address.title) - \(address.details)"

        if !title.isEmpty {
            address.title = title
        }
        if !details.isEmpty {
            address.details = details
        }
        if !phone.isEmpty {
            address.phone = phone
        }

        if savedDeliveryAddress == oldText {
            savedDeliveryAddress = "\(address.title) - \(address.details)"
        }
    }
}

#Preview {
    EditAddressView(address: Address(title: "Home", details: "Building 5, Al Nahda, Sharjah",
                                     phone: "0501234567", latitude: 25.3463, longitude: 55.4209))
        .modelContainer(for: [CartItem.self, OrderItem.self, Address.self])
}
