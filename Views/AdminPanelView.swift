import SwiftUI

struct AdminPanelView: View {
    @EnvironmentObject var itemsViewModel: ItemsViewModel
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showingDeleteConfirmation = false
    @State private var itemToDelete: Item?
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("All Items (\(itemsViewModel.items.count))")) {
                    ForEach(itemsViewModel.items) { item in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(item.title)
                                    .font(.headline)
                                Text("Seller: \(item.sellerId)")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text("€\(item.cost, specifier: "%.2f")")
                                    .font(.subheadline)
                                    .foregroundColor(.green)
                            }
                            Spacer()
                            Button(action: {
                                itemToDelete = item
                                showingDeleteConfirmation = true
                            }) {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                Section(header: Text("Quick Stats")) {
                    HStack {
                        Text("Total Items")
                        Spacer()
                        Text("\(itemsViewModel.items.count)")
                            .fontWeight(.bold)
                    }
                    HStack {
                        Text("Total Vendors")
                        Spacer()
                        Text("\(getUniqueVendors().count)")
                            .fontWeight(.bold)
                    }
                }
            }
            .navigationTitle("Admin Panel")
            .refreshable {
                itemsViewModel.loadItems()
            }
            .alert("Delete Item", isPresented: $showingDeleteConfirmation, presenting: itemToDelete) { item in
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    deleteItem(item)
                }
            } message: { item in
                Text("Are you sure you want to delete \"\(item.title)\"? This action cannot be undone.")
            }
        }
    }
    
    private func getUniqueVendors() -> Set<String> {
        Set(itemsViewModel.items.map { $0.sellerId })
    }
    
    private func deleteItem(_ item: Item) {
        if let index = itemsViewModel.items.firstIndex(where: { $0.id == item.id }) {
            itemsViewModel.items.remove(at: index)
            itemsViewModel.saveItems()
        }
    }
}

#Preview {
    AdminPanelView()
        .environmentObject(ItemsViewModel())
        .environmentObject(AuthViewModel())
}
