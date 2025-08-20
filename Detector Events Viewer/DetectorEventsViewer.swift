//
//  ContentView.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/5/25.
//

import SwiftUI

struct DetectorEventsViewer: View {
    
    @State private var selectedTab: Tab = .events
    @State private var searchText: String = ""
    @Environment(\.dismiss) private var dismiss
    
    private let serverRepository: ServerRepository
    
    @StateObject private var feedViewModel: FeedViewModel
    
    init(config: APIConfig) {
        let networkClient = NetworkClient(config: config)
        let serverRepo = ServerRepositoryImpl(client: networkClient)
        self.serverRepository = serverRepo
        let feedVM = FeedViewModel(serverRepository: serverRepo)
        _feedViewModel = StateObject(wrappedValue: feedVM)
    }
    
    var body: some View {
        NavigationStack {
            VStack() {
                switch selectedTab {
                case .events:
                    FeedScreen(viewModel: feedViewModel)
                        .frame(maxHeight: .infinity) // 2. Занимает всё доступное пространство
                case .search:
                    SearchScreen(viewModel: SearchViewModel(serverRepository: serverRepository))
                        .frame(maxHeight: .infinity)
                case .profile:
                    ProfileScreen(onLogout: {
                        UserDefaults.standard.set(false, forKey: "isLoggedIn")
                        selectedTab = .events
                        feedViewModel.feedItems = []
                        feedViewModel.events = []
                        feedViewModel.errorMessage = nil
                        dismiss()
                    })
                    .frame(maxHeight: .infinity)
                }
                
                
                HStack(spacing: 0) {
                    ForEach(Tab.allCases, id: \.self) { tab in
                        Button {
                            withAnimation(.easeInOut(duration: 0.15)) {
                                selectedTab = tab
                            }
                        } label: {
                            VStack(spacing: 4) {
                                Spacer()
                                    .frame(height: 15)
                                
                                Image(tab.icon)
                                    .font(.system(size: 22))
                                    .symbolVariant(selectedTab == tab ? .fill : .none)
                                
                                if selectedTab == tab {
                                    Circle()
                                        .frame(width: 6, height: 6)
                                }
                            }
                            .frame(width: 44, height: 35)
                            .foregroundColor(selectedTab == tab ? .blue : .gray)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 60)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 120)
                .padding(.bottom, 20)
                .background(Color.white)
                
            }
            .edgesIgnoringSafeArea(.bottom)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(selectedTab.title)
                        .font(.title2)
                        .fontWeight(.semibold)
                }
                

            }
        }
    }
}

