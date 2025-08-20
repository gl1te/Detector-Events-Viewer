import SwiftUI

struct ProfileScreen: View {
    var onLogout: (() -> Void)?
    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 10) {
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .frame(width: 96, height: 96)
                    .foregroundColor(.gray)
                Text("Profile")
                    .font(.title2)
                    .fontWeight(.semibold)
            }
            .padding(.top, 30)

            List {
                Section(header: Text("Account")) {
                    HStack {
                        Image(systemName: "person.fill")
                            .foregroundColor(.blue)
                        Text(UserDefaults.standard.string(forKey: "lastUsername") ?? "-")
                    }
                    HStack {
                        Image(systemName: "network")
                            .foregroundColor(.green)
                        Text("Connected")
                            .foregroundColor(.secondary)
                    }
                }

                Section(header: Text("About")) {
                    HStack {
                        Image(systemName: "app.fill")
                            .foregroundColor(.purple)
                        Text("Detector Events Viewer")
                    }
                    HStack {
                        Image(systemName: "number.circle")
                            .foregroundColor(.orange)
                        Text(appVersion)
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Image(systemName: "building.2.fill")
                            .foregroundColor(.teal)
                        Text("AxxonSoft")
                    }
                }

                Section {
                    Button(role: .destructive) { onLogout?() } label: {
                        HStack { Spacer(); Text("Log out"); Spacer() }
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .navigationBarBackButtonHidden(true)
    }
}

private var appVersion: String {
    let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    return "Version \(version) (\(build))"
}

