//
//  Tab.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/5/25.
//

import Foundation

enum Tab: String, CaseIterable {
    case events, search, profile
    
    var icon: String {
        switch self {
        case .events: return "home_icon"
        case .search: return "search_icon"
        case .profile: return "profile_icon"
        }
    }
    
    var title: String {
        switch self {
        case .events: return "Events"
        case .search: return "Search"
        case .profile: return "Profile"
        
        }
    }
}
