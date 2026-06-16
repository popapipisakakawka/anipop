import Foundation
import Combine

class AuthService: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: Profile? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    private let api = APIService.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        isAuthenticated = api.hasToken
        if isAuthenticated {
            loadMyProfile()
        }
    }

    func signIn(login: String, password: String) {
        isLoading = true
        errorMessage = nil

        api.signIn(login: login, password: password)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] response in
                if let token = response.token {
                    self?.api.setAuthToken(token)
                    self?.currentUser = response.profile
                    self?.isAuthenticated = true
                } else {
                    self?.errorMessage = response.error ?? "Ошибка авторизации"
                }
            }
            .store(in: &cancellables)
    }

    func signUp(login: String, email: String, password: String) {
        isLoading = true
        errorMessage = nil

        api.signUp(login: login, email: email, password: password)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] response in
                if let token = response.token {
                    self?.api.setAuthToken(token)
                    self?.currentUser = response.profile
                    self?.isAuthenticated = true
                } else {
                    self?.errorMessage = response.error ?? "Ошибка регистрации"
                }
            }
            .store(in: &cancellables)
    }

    func signOut() {
        api.clearAuthToken()
        currentUser = nil
        isAuthenticated = false
    }

    private func loadMyProfile() {
        api.getMyProfile()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure = completion {
                    self?.signOut()
                }
            } receiveValue: { [weak self] response in
                self?.currentUser = response.profile
            }
            .store(in: &cancellables)
    }
}
