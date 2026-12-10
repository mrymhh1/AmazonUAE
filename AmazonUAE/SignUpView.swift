import SwiftUI

// sign up page
struct SignUpView: View {
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    @AppStorage("userName") private var userName: String = ""
    @AppStorage("userEmail") private var userEmail: String = ""

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Color.blue.opacity(0.2).ignoresSafeArea()

            VStack(spacing: 18) {
                Image("logo")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 250)
                    .padding(.top, 10)

                Text("Create your account")
                    .foregroundColor(.white.opacity(0.7))

                TextField("Full Name", text: $name)
                    .textFieldStyle(RoundedBorderTextFieldStyle())

                TextField("Email", text: $email)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)

                SecureField("Password", text: $password)
                    .textFieldStyle(RoundedBorderTextFieldStyle())

                SecureField("Confirm Password", text: $confirmPassword)
                    .textFieldStyle(RoundedBorderTextFieldStyle())

                Button(action: handleSignup) {
                    Text("Sign Up")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }

                Spacer()
            }
            .padding()
        }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Signup Error"),
                  message: Text(alertMessage),
                  dismissButton: .default(Text("OK")))
        }
    }

    // count letters without spaces
    func countLetters(_ text: String) -> Int {
        var count = 0
        for letter in text {
            if letter != " " {
                count += 1
            }
        }
        return count
    }

    // check email
    func isEmailValid() -> Bool {
        var atCount = 0
        var beforeAt = ""
        var afterAt = ""
        var lastLetter: Character = " "
        var dotAfterAt = false

        for letter in email {
            if letter == "@" {
                atCount += 1
            } else if atCount == 0 {
                beforeAt.append(letter)
            } else {
                if afterAt.isEmpty && letter == "." {
                    dotAfterAt = true
                }
                afterAt.append(letter)
            }
            lastLetter = letter
        }

        if atCount != 1 || beforeAt.isEmpty || afterAt.isEmpty {
            return false
        }
        if email.contains(" ") || !afterAt.contains(".") || lastLetter == "." || dotAfterAt {
            return false
        }
        return true
    }

    // sign up
    func handleSignup() {

        if countLetters(name) == 0 || email.isEmpty || password.isEmpty || confirmPassword.isEmpty {
            alertMessage = "All fields are required."
            showAlert = true
            return
        }

        if countLetters(name) < 2 {
            alertMessage = "Please enter your full name."
            showAlert = true
            return
        }

        if !isEmailValid() {
            alertMessage = "Please enter a valid email."
            showAlert = true
            return
        }

        if password.count < 6 || countLetters(password) == 0 {
            alertMessage = "Password must be at least 6 characters."
            showAlert = true
            return
        }

        if password != confirmPassword {
            alertMessage = "Passwords do not match."
            showAlert = true
            return
        }

        userName = name
        userEmail = email
        isLoggedIn = true
    }
}

#Preview {
    SignUpView()
}
