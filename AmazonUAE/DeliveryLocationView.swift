import SwiftUI
import SwiftData
import MapKit
import CoreLocation
import Combine

// location permission
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func locationManager(_ manager: CLLocationManager,
                         didChangeAuthorization status: CLAuthorizationStatus) {
        switch status {
        case .notDetermined:
            print("Location permission: not determined.")
        case .restricted, .denied:
            print("Location permission: denied/restricted.")
        case .authorizedWhenInUse, .authorizedAlways:
            print("Location permission: granted.")
        @unknown default:
            print("Unknown authorization status.")
        }
    }
}

struct DeliveryLocationView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Address.title) private var addresses: [Address]
    @Query private var orders: [OrderItem]

    @ObservedObject var locationManager = LocationManager()

    @AppStorage("selectedAddress") private var savedDeliveryAddress: String = ""
    @AppStorage("mapStyleName") private var mapStyleName: String = "Standard"

    @State private var selectedAddressID: UUID?
    @State private var showAddAddress = false
    @State private var showEditAddress = false
    @State private var showAlert = false
    @State private var pendingDeletion: [Address] = []
    @State private var alertMessage = ""

    let mapStyles = ["Standard", "Hybrid"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                // map
                Map(interactionModes: .all) {
                    ForEach(addresses) { address in
                        Annotation(address.title,
                                   coordinate: CLLocationCoordinate2D(latitude: address.latitude,
                                                                      longitude: address.longitude),
                                   anchor: .bottom) {
                            VStack {
                                Image(systemName: "shippingbox.circle.fill")
                                    .font(.title)
                                    .foregroundColor(address.id == selectedAddressID ? .orange : .red)
                                Text(address.title)
                            }
                            .font(.subheadline)
                            .padding(5)
                            .background()
                            .cornerRadius(10)
                            .shadow(radius: 5)
                            // tap to select
                            .onTapGesture {
                                selectedAddressID = address.id
                            }
                        }
                    }
                }
                .mapStyle(mapStyleName == "Hybrid" ? .hybrid(elevation: .flat) : .standard(elevation: .realistic))
                .mapControls {
                    MapPitchToggle()
                    MapUserLocationButton()
                    MapCompass()
                }
                .frame(height: 250)
                .cornerRadius(16)
                .padding(.horizontal)

                // map style
                Picker("Map Style", selection: $mapStyleName) {
                    ForEach(mapStyles, id: \.self) { style in
                        Text(style)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)

                if let address = selectedAddress() {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(address.title)
                                .font(.headline)
                            Text(address.details)
                                .font(.subheadline)
                            Text("Phone: \(address.phone)")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            Text("Orders to this address: \(ordersCount(for: address))")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }

                        Spacer()

                        VStack(spacing: 6) {
                            Button("Deliver Here") {
                                save(address)
                            }
                            .padding(8)
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(10)

                            Button("Edit") {
                                showEditAddress = true
                            }
                            .font(.subheadline)
                        }
                    }
                    .padding(10)
                    .background(Color.gray.opacity(0.12))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }

                // confirm delete
                if !pendingDeletion.isEmpty {
                    VStack(spacing: 8) {
                        Text("Are you sure you want to delete this address?")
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

                // saved addresses
                List {
                    Section("Select Delivery Address") {
                        if addresses.isEmpty {
                            Text("No addresses yet")
                                .foregroundColor(.gray)
                        }

                        ForEach(addresses) { address in
                            HStack {
                                Image(systemName: address.id == selectedAddressID ? "largecircle.fill.circle" : "circle")
                                    .foregroundColor(address.id == selectedAddressID ? .orange : .gray)

                                VStack(alignment: .leading) {
                                    Text(address.title)
                                        .fontWeight(.bold)
                                    Text(address.details)
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }
                            }
                            .onTapGesture {
                                selectedAddressID = address.id
                            }
                        }
                        .onDelete(perform: deleteAddresses)

                        HStack {
                            Image(systemName: "plus")
                            Text("Add New Address")
                                .fontWeight(.bold)
                        }
                        .onTapGesture {
                            showAddAddress = true
                        }
                    }
                }

                Button(action: saveSelected) {
                    Text("Save Location")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                }
                .padding(.horizontal)
                .padding(.bottom, 8)
            }
            .navigationTitle("Delivery Location")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                locationManager.requestPermission()
                loadSavedAddress()
            }
            .sheet(isPresented: $showAddAddress) {
                AddAddressView()
            }
            .sheet(isPresented: $showEditAddress) {
                if let address = selectedAddress() {
                    EditAddressView(address: address)
                }
            }
            .alert(isPresented: $showAlert) {
                Alert(title: Text("Delivery Location"),
                      message: Text(alertMessage),
                      dismissButton: .default(Text("OK")))
            }
        }
    }

    func loadSavedAddress() {
        for address in addresses {
            if savedDeliveryAddress == "\(address.title) - \(address.details)" {
                selectedAddressID = address.id
            }
        }
    }

    func selectedAddress() -> Address? {
        for address in addresses {
            if address.id == selectedAddressID {
                return address
            }
        }
        return nil
    }

    // how many orders for this address
    func ordersCount(for address: Address) -> Int {
        var count = 0
        for order in orders {
            if order.deliveryAddress?.id == address.id {
                count += 1
            }
        }
        return count
    }

    func saveSelected() {
        if let address = selectedAddress() {
            save(address)
        } else {
            alertMessage = "Please select an address from the list first."
            showAlert = true
        }
    }

    // save delivery address
    func save(_ address: Address) {
        savedDeliveryAddress = "\(address.title) - \(address.details)"
        alertMessage = "Your orders will be delivered to:\n\(savedDeliveryAddress)"
        showAlert = true
    }

    private func deleteAddresses(offsets: IndexSet) {
        pendingDeletion = offsets.map { addresses[$0] }
    }

    // delete address
    private func confirmDeletion() {
        withAnimation {
            for address in pendingDeletion {
                if selectedAddressID == address.id {
                    selectedAddressID = nil
                }
                if savedDeliveryAddress == "\(address.title) - \(address.details)" {
                    savedDeliveryAddress = ""
                }
                modelContext.delete(address)
            }
        }
        pendingDeletion = []
    }
}

// add address page
struct AddAddressView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss

    @State private var title = ""
    @State private var details = ""
    @State private var phone = ""
    @State private var area = "Downtown Dubai"

    let areas = ["Downtown Dubai", "Dubai Marina", "Deira", "Al Barsha", "Jumeirah", "Sharjah"]

    var body: some View {
        NavigationView {
            Form {
                Section("Address Information") {
                    TextField("Name (e.g. Home, Work)", text: $title)

                    TextField("Building, Street, Area", text: $details)

                    TextField("Phone (05XXXXXXXX)", text: $phone)
                        .keyboardType(.numberPad)
                    // check phone
                    if !phone.isEmpty && phone.count != 10 {
                        Text("Phone must be 10 digits")
                            .font(.subheadline)
                            .foregroundColor(.red)
                    }
                }

                Section("Delivery Area") {
                    Picker("Area", selection: $area) {
                        ForEach(areas, id: \.self) { name in
                            Text(name)
                        }
                    }
                }
            }
            .navigationTitle("Add New Address")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveAddress()
                        dismiss()
                    }
                    .disabled(title.isEmpty || details.isEmpty || phone.count != 10)
                }
            }
        }
    }

    // save new address
    private func saveAddress() {
        var latitude = 25.1972
        var longitude = 55.2744

        switch area {
        case "Dubai Marina":
            latitude = 25.0805
            longitude = 55.1403
        case "Deira":
            latitude = 25.2711
            longitude = 55.3075
        case "Al Barsha":
            latitude = 25.1130
            longitude = 55.2000
        case "Jumeirah":
            latitude = 25.2048
            longitude = 55.2470
        case "Sharjah":
            latitude = 25.3463
            longitude = 55.4209
        default:
            latitude = 25.1972
            longitude = 55.2744
        }

        let newAddress = Address(title: title, details: details, phone: phone,
                                 latitude: latitude, longitude: longitude)
        modelContext.insert(newAddress)
    }
}

#Preview {
    DeliveryLocationView()
        .modelContainer(for: [CartItem.self, OrderItem.self, Address.self])
}
