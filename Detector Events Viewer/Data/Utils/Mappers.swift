import Foundation
import CoreGraphics

extension VersionDTO {
    func toDomain() -> ServerVersion {
        return ServerVersion(version: version)
    }
}

extension DetectionEventDTO {
    func toDomain() -> DetectionEvent? {
        guard let ts = timestamp, let date = DateFormatterHelper.parseTimestamp(ts) else { return nil }
        var rects: [CGRect] = []
        if let rectangles = rectangles {
            rects = rectangles.map { CGRect(x: $0.x, y: $0.y, width: $0.width, height: $0.height) }
        }
        var extraDict: [String: String] = [:]
        if let extra = extra {
            for e in extra {
                for (k,v) in e.raw {
                    extraDict[k] = v
                }
            }
        }
        let durationSeconds: Double?
        if let duration = duration, let d = Double(duration) {
            durationSeconds = d
        } else {
            durationSeconds = nil
        }
        guard let t = type else { return nil }
        return DetectionEvent(id: id, origin: origin, source: source, timestamp: date, type: t, alertState: alertState, durationSeconds: durationSeconds, rectangles: rects.isEmpty ? nil : rects, extra: extraDict.isEmpty ? nil : extraDict)
    }
}

extension DetectionsResponseDTO {
    func toDomain() -> (events: [DetectionEvent], more: Bool) {
        let mapped = events.compactMap { $0.toDomain() }
        return (mapped, more ?? false)
    }
}

extension FramesResponseDTO {
    func toDomain() -> FrameTimestamps {
        let parsed = frames.compactMap { DateFormatterHelper.parseTimestamp($0) }
        return FrameTimestamps(timestamps: parsed, more: more)
    }
}

