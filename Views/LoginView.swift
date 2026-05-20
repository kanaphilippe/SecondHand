import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showRegister = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Logo / Title
                VStack(spacing: 10) {
                    Image(systemName: "cart.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("SecondHand Marketplace")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Buy and sell used items")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.bottom, 50)
                
                // Login Form
                VStack(spacing: 15) {
                    TextField("Email", text: $email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)
                    
                    SecureField("Password", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding(.horizontal, 40)
                
                // Login Button
                Button(action: performLogin) {
                    Text("Login")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.horizontal, 40)
                .padding(.top, 20)
                
                // Register Link
                Button("Don't have an account? Register") {
                    showRegister = true
                }
                .foregroundColor(.blue)
                
                Spacer()
            }
            .padding(.top, 50)
            .navigationBarHidden(true)
            .sheet(isPresented: $showRegister) {
                RegisterView()
                    .environmentObject(authViewModel)
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private func performLogin() {
        if email.isEmpty || password.isEmpty {
            errorMessage = "Please enter both email and password"
            showError = true
            return
        }
        
        let success = authViewModel.login(email: email, password: password)
        if !success {
            errorMessage = "Invalid email or password"
            showError = true
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
