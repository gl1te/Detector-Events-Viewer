//
//  EventDTO.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//
import Foundation

struct EventDTO: Decodable {
    let id: String
    let name: String
    let date: String  
    
    func toDomain() throws -> Event {
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: self.date) else {
            throw NSError(domain: "Invalid date format", code: 0)
        }
        return Event(id: id, name: name, date: date)
    }
}
