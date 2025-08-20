//
//  RectangleDTO.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//


struct RectangleDTO: Decodable {

    let x: Double
    let y: Double
    let width: Double
    let height: Double
    
    enum CodingKeys: String, CodingKey {
        case x, y, width, height
        case left, top, right, bottom
    }
    
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        if let left = try c.decodeIfPresent(Double.self, forKey: .left),
           let top = try c.decodeIfPresent(Double.self, forKey: .top),
           let right = try c.decodeIfPresent(Double.self, forKey: .right),
           let bottom = try c.decodeIfPresent(Double.self, forKey: .bottom) {
            self.x = left
            self.y = top
            self.width = max(0.0, right - left)
            self.height = max(0.0, bottom - top)
        } else {
            self.x = try c.decode(Double.self, forKey: .x)
            self.y = try c.decode(Double.self, forKey: .y)
            self.width = try c.decode(Double.self, forKey: .width)
            self.height = try c.decode(Double.self, forKey: .height)
        }
    }
}
