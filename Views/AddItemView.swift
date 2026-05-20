import SwiftUI

struct AddItemView: View {
    @EnvironmentObject var itemsViewModel: ItemsViewModel
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var title = ""
    @State private var description = ""
    @State private var cost = ""
    @State private var selectedCondition: Condition = .new
    @State private var selectedPayment: PaymentType = .cash
    @State private var country = ""
    @State private var town = ""
    @State private var street = ""
    @State private var photoName = "default_item"
    @State private var showingSuccess = false
    @State private var showingError = false
    @State private var errorMessage = ""
    @State private var isGeocoding = false
    
    let photoOptions = ["iphone12", "table", "book", "default_item"]
    private let geocodingService = GeocodingService()
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Item Details")) {
                    TextField("Title", text: $title)
                    TextField("Description", text: $description)
                    TextField("Cost (€)", text: $cost)
                        .keyboardType(.decimalPad)
                }
                
                Section(header: Text("Condition & Payment")) {
                    Picker("Condition", selection: $selectedCondition) {
                        ForEach(Condition.allCases, id: \.self) { condition in
                            Text(condition.rawValue).tag(condition)
                        }
                    }
                    
                    Picker("Payment Method", selection: $selectedPayment) {
                        ForEach(PaymentType.allCases, id: \.self) { payment in
                            Text(payment.rawValue).tag(payment)
                        }
                    }
                }
                
                Section(header: Text("Location Address")) {
                    TextField("Country (e.g., Italy)", text: $country)
                        .autocapitalization(.words)
                    TextField("Town/City (e.g., Alessandria)", text: $town)
                        .autocapitalization(.words)
                    TextField("Street & Number (e.g., Via Mazzini 61)", text: $street)
                        .autocapitalization(.words)
                    
                    Text("Example: Italy, Milan, Via Dante 5")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Section(header: Text("Photo")) {
                    Picker("Select Image", selection: $photoName) {
                        ForEach(photoOptions, id: \.self) { photo in
                            Text(photo).tag(photo)
                        }
                    }
                }
                
                Section {
                    Button(action: addItemWithGeocoding) {
                        if isGeocoding {
                            HStack {
                                Spacer()
                                ProgressView()
                                    .tint(.white)
                                Spacer()
                            }
                        } else {
                            Text("Add Item for Sale")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isFormValid ? Color.blue : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .disabled(!isFormValid || isGeocoding)
                    .listRowInsets(EdgeInsets())
                }
                .listRowBackground(Color.clear)
            }
            .navigationTitle("Sell an Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Success", isPresented: $showingSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Your item has been added successfully!")
            }
            .alert("Error", isPresented: $showingError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    var isFormValid: Bool {
        !title.isEmpty && !description.isEmpty &&
        !cost.isEmpty && !country.isEmpty && !town.isEmpty && !street.isEmpty &&
        Double(cost) != nil
    }
    
    private func addItemWithGeocoding() {
        // Construct full address
        let fullAddress = "\(street), \(town), \(country)"
        
        isGeocoding = true
        
        geocodingService.geocodeAddress(fullAddress) { result in
            DispatchQueue.main.async {
                self.isGeocoding = false
                
                switch result {
                case .success(let coordinates):
                    self.saveItem(address: fullAddress, latitude: coordinates.latitude, longitude: coordinates.longitude)
                case .failure(let error):
                    self.errorMessage = "Could not find location: \(error.localizedDescription)\nPlease check address and try again."
                    self.showingError = true
                }
            }
        }
    }
    
    private func saveItem(address: String, latitude: Double, longitude: Double) {
        guard let costValue = Double(cost),
              let sellerId = authViewModel.currentUser?.email else { return }
        
        let newItem = Item(
            id: UUID().uuidString,
            title: title,
            description: description,
            cost: costValue,
            condition: selectedCondition,
            payment: selectedPayment,
            address: address,
            latitude: latitude,
            longitude: longitude,
            photoName: photoName,
            sellerId: sellerId
        )
        
        itemsViewModel.addItem(newItem)
        showingSuccess = true
    }
}

#Preview {
    AddItemView()
        .environmentObject(ItemsViewModel())
        .environmentObject(AuthViewModel())
}
