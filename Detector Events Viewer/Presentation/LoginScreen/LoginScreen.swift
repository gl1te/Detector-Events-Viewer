//
//  LoginScreen.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/5/25.
//

import SwiftUI
import Foundation

// MARK: - View

struct LoginScreen: View {
    
    @StateObject private var viewModel = LoginViewModel()
    @State private var isLoading = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    Image("axxonsoft_logo")
                        .scaledToFit()
                    
                    Spacer().frame(height: 12)
                    
                    Text("DETECTOR EVENTS VIEWER")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                    
                    Spacer().frame(height: 12)
                    
                    TextField("Username", text: $viewModel.username)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .frame(height: 45)
                        .padding(.horizontal, 10)
                        .background(Color.gray.opacity(0.04))
                        .cornerRadius(5)
                        .overlay(
                            RoundedRectangle(cornerRadius: 5)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 0.5)
                        )
                    
                    Spacer().frame(height: 12)
                    
                    SecureField("Password", text: $viewModel.password)
                        .frame(height: 45)
                        .padding(.horizontal, 10)
                        .background(Color.gray.opacity(0.04))
                        .cornerRadius(5)
                        .overlay(
                            RoundedRectangle(cornerRadius: 5)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 0.5)
                        )
                    
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.footnote)
                            .multilineTextAlignment(.center)
                            .padding(.top, 8)
                    }
                    
                    Spacer().frame(height: 28)
                    
                    Button(action: {
                        Task {
                            isLoading = true
                            await viewModel.login()
                            isLoading = false
                        }
                    }) {
                        Text("Log in")
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue.opacity(0.7))
                            .cornerRadius(8)
                    }
                    
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white)
                
                if isLoading {
                    Color.black.opacity(0.3)
                        .edgesIgnoringSafeArea(.all)
                    
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(1.5)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.clear)
                }
            }
            .onAppear {
                if UserDefaults.standard.bool(forKey: "isLoggedIn") {
                    viewModel.username = UserDefaults.standard.string(forKey: "lastUsername") ?? ""
                    viewModel.password = UserDefaults.standard.string(forKey: "lastPassword") ?? ""
                    Task {
                        isLoading = true
                        await viewModel.login()
                        isLoading = false
                    }
                }
            }
            .navigationDestination(isPresented: $viewModel.isLoggedIn) {
                if let cfg = viewModel.apiConfig {
                    DetectorEventsViewer(config: cfg)
                } else {
                    Text("Configuration not found")
                }
                   
            }
        } .navigationBarBackButtonHidden(true)
    }
}

// Quick preview (works if you have SwiftUI preview set up)
#Preview {
    LoginScreen()
}
