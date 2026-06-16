import SwiftUI

// MARK: - Auth Hub
struct AuthView: View {
    @State private var showSignIn = true

    var body: some View {
        ZStack {
            AnixartTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Logo
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(AnixartTheme.accentGlow)
                            .frame(width: 100, height: 100)
                            .blur(radius: 20)

                        Image(systemName: "play.tv.fill")
                            .font(.system(size: 52))
                            .foregroundStyle(AnixartTheme.accentGradient)
                    }
                    .padding(.top, 60)

                    Text("Anixart")
                        .font(AnixartFont.title(36))
                        .foregroundColor(AnixartTheme.textPrimary)

                    Text("Аниме-платформа")
                        .font(AnixartFont.body())
                        .foregroundColor(AnixartTheme.textSecondary)
                }
                .padding(.bottom, 48)

                // Segmented Picker
                HStack(spacing: 0) {
                    ForEach(["Войти", "Регистрация"], id: \.self) { label in
                        let isSelected = (label == "Войти") == showSignIn
                        Button(action: {
                            withAnimation(.spring(response: 0.3)) {
                                showSignIn = label == "Войти"
                            }
                        }) {
                            Text(label)
                                .font(AnixartFont.headline())
                                .foregroundColor(isSelected ? .white : AnixartTheme.textSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    isSelected ? AnixartTheme.accentGradient : LinearGradient(colors: [.clear], startPoint: .top, endPoint: .bottom)
                                )
                                .cornerRadius(10)
                        }
                    }
                }
                .padding(4)
                .background(AnixartTheme.surface)
                .cornerRadius(14)
                .padding(.horizontal, 24)
                .padding(.bottom, 32)

                if showSignIn {
                    SignInForm()
                        .transition(.opacity.combined(with: .move(edge: .leading)))
                } else {
                    SignUpForm()
                        .transition(.opacity.combined(with: .move(edge: .trailing)))
                }

                Spacer()
            }
        }
    }
}

// MARK: - Sign In Form
struct SignInForm: View {
    @EnvironmentObject var authService: AuthService
    @State private var login = ""
    @State private var password = ""
    @State private var showPassword = false

    var body: some View {
        VStack(spacing: 16) {
            AnixartTextField(placeholder: "Логин или Email", text: $login, icon: "person")
            AnixartSecureField(placeholder: "Пароль", text: $password, showPassword: $showPassword)

            Button(action: {
                authService.signIn(login: login, password: password)
            }) {
                HStack {
                    if authService.isLoading {
                        ProgressView().tint(.white)
                    } else {
                        Text("Войти")
                            .font(AnixartFont.headline())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(AnixartTheme.accentGradient)
                .foregroundColor(.white)
                .cornerRadius(14)
            }
            .disabled(login.isEmpty || password.isEmpty || authService.isLoading)
            .opacity(login.isEmpty || password.isEmpty ? 0.6 : 1)

            if let error = authService.errorMessage {
                Text(error)
                    .font(AnixartFont.caption())
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }

            // Social auth
            HStack {
                Divider().background(AnixartTheme.textMuted)
                Text("или").font(AnixartFont.caption()).foregroundColor(AnixartTheme.textMuted)
                Divider().background(AnixartTheme.textMuted)
            }
            .frame(height: 20)

            HStack(spacing: 16) {
                SocialAuthButton(icon: "vk", label: "VK") {}
                SocialAuthButton(icon: "paperplane.fill", label: "Telegram") {}
                SocialAuthButton(icon: "globe", label: "Google") {}
            }
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Sign Up Form
struct SignUpForm: View {
    @EnvironmentObject var authService: AuthService
    @State private var login = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var showPassword = false

    var passwordsMatch: Bool { password == confirmPassword }
    var isValid: Bool { !login.isEmpty && !email.isEmpty && !password.isEmpty && passwordsMatch && password.count >= 6 }

    var body: some View {
        VStack(spacing: 16) {
            AnixartTextField(placeholder: "Имя пользователя", text: $login, icon: "person")
            AnixartTextField(placeholder: "Email", text: $email, icon: "envelope")
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
            AnixartSecureField(placeholder: "Пароль (мин. 6 символов)", text: $password, showPassword: $showPassword)
            AnixartSecureField(placeholder: "Подтвердите пароль", text: $confirmPassword, showPassword: $showPassword)

            if !confirmPassword.isEmpty && !passwordsMatch {
                Text("Пароли не совпадают")
                    .font(AnixartFont.caption())
                    .foregroundColor(.red)
            }

            Button(action: {
                authService.signUp(login: login, email: email, password: password)
            }) {
                HStack {
                    if authService.isLoading {
                        ProgressView().tint(.white)
                    } else {
                        Text("Зарегистрироваться")
                            .font(AnixartFont.headline())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(AnixartTheme.accentGradient)
                .foregroundColor(.white)
                .cornerRadius(14)
            }
            .disabled(!isValid || authService.isLoading)
            .opacity(isValid ? 1 : 0.6)

            if let error = authService.errorMessage {
                Text(error)
                    .font(AnixartFont.caption())
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Custom Text Fields
struct AnixartTextField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: UITextAutocapitalizationType = .sentences

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(AnixartTheme.textMuted)
                .frame(width: 20)

            TextField(placeholder, text: $text)
                .foregroundColor(AnixartTheme.textPrimary)
                .font(AnixartFont.body())
                .keyboardType(keyboardType)
                .autocapitalization(autocapitalization)
                .autocorrectionDisabled()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(AnixartTheme.surface)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(text.isEmpty ? AnixartTheme.surfaceElevated : AnixartTheme.accent.opacity(0.5), lineWidth: 1)
        )
    }
}

struct AnixartSecureField: View {
    let placeholder: String
    @Binding var text: String
    @Binding var showPassword: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "lock")
                .foregroundColor(AnixartTheme.textMuted)
                .frame(width: 20)

            Group {
                if showPassword {
                    TextField(placeholder, text: $text)
                } else {
                    SecureField(placeholder, text: $text)
                }
            }
            .foregroundColor(AnixartTheme.textPrimary)
            .font(AnixartFont.body())
            .autocorrectionDisabled()

            Button(action: { showPassword.toggle() }) {
                Image(systemName: showPassword ? "eye.slash" : "eye")
                    .foregroundColor(AnixartTheme.textMuted)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(AnixartTheme.surface)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(text.isEmpty ? AnixartTheme.surfaceElevated : AnixartTheme.accent.opacity(0.5), lineWidth: 1)
        )
    }
}

struct SocialAuthButton: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                Text(label)
            }
            .font(AnixartFont.body(13))
            .foregroundColor(AnixartTheme.textPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(AnixartTheme.surface)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AnixartTheme.surfaceElevated, lineWidth: 1)
            )
        }
    }
}
