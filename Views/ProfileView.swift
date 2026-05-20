import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var isVendorModeActive = false
    @State private var showingLogoutAlert = false
    
    var body: some View {
        NavigationView {
            List {
                if let user = authViewModel.currentUser {
                    Section(header: Text("Account Info")) {
                        HStack {
                            Text("Email:")
                                .fontWeight(.semibold)
                            Text(user.email)
                        }
                        
                        HStack {
                            Text("Role:")
                                .fontWeight(.semibold)
                            Text(user.role.rawValue.capitalized)
                                .foregroundColor(roleColor(for: user.role))
                        }
                        
                        if user.role == .vendor {
                            HStack {
                                Text("Current Mode:")
                                    .fontWeight(.semibold)
                                Text(authViewModel.currentEffectiveRole == .vendor ? "Vendor Mode" : "Customer Mode")
                                    .foregroundColor(authViewModel.currentEffectiveRole == .vendor ? .green : .blue)
                            }
                        }
                    }
                    
                    // Role switch section (only for vendors)
                    if user.role == .vendor {
                        Section(header: Text("Switch Role")) {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("As a vendor, you can also use the app as a customer to browse and favorite items.")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                
                                if authViewModel.currentEffectiveRole == .vendor {
                                    Button(action: switchToCustomerMode) {
                                        HStack {
                                            Image(systemName: "person.fill")
                                            Text("Use as Customer")
                                            Spacer()
                                            Image(systemName: "arrow.right")
                                        }
                                        .foregroundColor(.blue)
                                    }
                                } else {
                                    Button(action: switchToVendorMode) {
                                        HStack {
                                            Image(systemName: "storefront.fill")
                                            Text("Back to Vendor Mode")
                                            Spacer()
                                            Image(systemName: "arrow.right")
                                        }
                                        .foregroundColor(.green)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                
                Section {
                    Button(action: { showingLogoutAlert = true }) {
                        HStack {
                            Spacer()
                            Text("Logout")
                                .foregroundColor(.red)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Profile")
            .alert("Logout", isPresented: $showingLogoutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Logout", role: .destructive) {
                    authViewModel.logout()
                }
            } message: {
                Text("Are you sure you want to logout?")
            }
        }
    }
    
    private func roleColor(for role: UserRole) -> Color {
        switch role {
        case .admin: return .red
        case .vendor: return .green
        case .customer: return .blue
        }
    }
    
    private func switchToCustomerMode() {
        authViewModel.switchRoleForVendor(to: .customer)
    }
    
    private func switchToVendorMode() {
        authViewModel.switchRoleForVendor(to: .vendor)
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthViewModel())
}
