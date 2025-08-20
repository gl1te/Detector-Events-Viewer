import Foundation

@MainActor
class LoginViewModel: ObservableObject {
    @Published var isLoggedIn = false
    @Published var errorMessage: String?
    @Published var username = ""
    @Published var password = ""
    @Published var apiConfig: APIConfig?
    private let defaultBaseURLString = "http://148.251.183.252:80"
    
    // Default base URL — можно заменить на UI поле при необходимости
    
    init() { }
    
    func login() async {
        // Basic validation
        errorMessage = nil
        guard !username.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter username and password."
            isLoggedIn = false
            return
        }
        
        // Build APIConfig and network stack using the new network layer
        guard let baseURL = URL(string: defaultBaseURLString) else {
            errorMessage = "Invalid base URL."
            isLoggedIn = false
            return
        }
        
        let config = APIConfig(baseURL: baseURL, username: username, password: password, requestTimeout: 10.0, allowInvalidSSLCertificates: (baseURL.scheme?.lowercased() == "https"))
        let client = NetworkClient(config: config)
        let repository = ServerRepositoryImpl(client: client)
        let getVersionUseCase = GetServerVersionUseCase(repo: repository)
        
        do {
            // call the API version endpoint to validate credentials & server reachability
            let version = try await getVersionUseCase.execute()
            // success
            print("API version received: \(version.version)")
            isLoggedIn = true
            errorMessage = nil
            apiConfig = config
            // persist login
            UserDefaults.standard.set(true, forKey: "isLoggedIn")
            UserDefaults.standard.set(username, forKey: "lastUsername")
            UserDefaults.standard.set(password, forKey: "lastPassword")
        } catch {
            // Map network/domain errors to user friendly messages
            errorMessage = friendlyMessage(for: error)
            isLoggedIn = false
            print("Login failed: \(String(describing: error))")
        }
    }
    
    func logout() {
        isLoggedIn = false
        UserDefaults.standard.set(false, forKey: "isLoggedIn")
    }
    
    // MARK: - Helpers
    
    private func friendlyMessage(for error: Error) -> String {
        // If NetworkError is used from Data layer map it
        if let netErr = error as? NetworkError {
            switch netErr {
            case .invalidURL:
                return "Invalid server URL."
            case .httpError(let status, let data):
                // try to decode server message if present
                if let d = data, let serverText = String(data: d, encoding: .utf8), !serverText.isEmpty {
                    return "Server error \(status): \(serverText)"
                } else {
                    if status == 401 || status == 403 {
                        return "Invalid credentials."
                    }
                    return "Server returned error \(status)."
                }
            case .decodingError:
                return "Failed to decode server response."
            case .timeout:
                return "Request timed out. Try again or reduce request size."
            case .emptyResponse:
                return "Empty response from server."
            case .other(let e):
                if let ue = e as? URLError, ue.code == .appTransportSecurityRequiresSecureConnection {
                    return "ATS policy blocks HTTP. Allow HTTP in Info.plist or use HTTPS."
                }
                return "Network error: \(e.localizedDescription)"
            }
        }
        // Fallback general error
        return error.localizedDescription
    }
}
