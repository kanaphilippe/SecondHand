import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var selectedRole: UserRole = .customer
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Account Information")) {
                    TextField("Email", text: $email)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)
                    
                    SecureField("Password", text: $password)
                    
                    SecureField("Confirm Password", text: $confirmPassword)
                }
                
                Section(header: Text("Role")) {
                    Picker("Register as", selection: $selectedRole) {
                        Text("Customer").tag(UserRole.customer)
                        Text("Vendor").tag(UserRole.vendor)
                    }
                    .pickerStyle(.segmented)
                }
                
                Section {
                    Button(action: performRegistration) {
                        Text("Register")
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color.blue)
                }
            }
            .navigationTitle("Create Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private func performRegistration() {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill all fields"
            showError = true
            return
        }
        
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match"
            showError = true
            return
        }
        
        guard password.count >= 4 else {
            errorMessage = "Password must be at least 4 characters"
            showError = true
            return
        }
        
        let success = authViewModel.register(email: email, password: password, role: selectedRole)
        if success {
            dismiss()
        } else {
            errorMessage = "Email already exists"
            showError = true
        }
    }
}

#Preview {
    RegisterView()
        .environmentObject(AuthViewModel())
}
