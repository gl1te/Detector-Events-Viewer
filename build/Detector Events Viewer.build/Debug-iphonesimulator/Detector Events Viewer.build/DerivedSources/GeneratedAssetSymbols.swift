import Foundation
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif
#if canImport(SwiftUI)
import SwiftUI
#endif
#if canImport(DeveloperToolsSupport)
import DeveloperToolsSupport
#endif

#if SWIFT_PACKAGE
private let resourceBundle = Foundation.Bundle.module
#else
private class ResourceBundleClass {}
private let resourceBundle = Foundation.Bundle(for: ResourceBundleClass.self)
#endif

// MARK: - Color Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ColorResource {

}

// MARK: - Image Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ImageResource {

    /// The "axxonsoft_logo" asset catalog image resource.
    static let axxonsoftLogo = DeveloperToolsSupport.ImageResource(name: "axxonsoft_logo", bundle: resourceBundle)

    /// The "back_icon" asset catalog image resource.
    static let backIcon = DeveloperToolsSupport.ImageResource(name: "back_icon", bundle: resourceBundle)

    /// The "home_icon" asset catalog image resource.
    static let homeIcon = DeveloperToolsSupport.ImageResource(name: "home_icon", bundle: resourceBundle)

    /// The "profile_icon" asset catalog image resource.
    static let profileIcon = DeveloperToolsSupport.ImageResource(name: "profile_icon", bundle: resourceBundle)

    /// The "search_icon" asset catalog image resource.
    static let searchIcon = DeveloperToolsSupport.ImageResource(name: "search_icon", bundle: resourceBundle)

    /// The "test_image" asset catalog image resource.
    static let test = DeveloperToolsSupport.ImageResource(name: "test_image", bundle: resourceBundle)

}

// MARK: - Color Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

}
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.Color {

}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

}
#endif

// MARK: - Image Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    /// The "axxonsoft_logo" asset catalog image.
    static var axxonsoftLogo: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .axxonsoftLogo)
#else
        .init()
#endif
    }

    /// The "back_icon" asset catalog image.
    static var backIcon: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .backIcon)
#else
        .init()
#endif
    }

    /// The "home_icon" asset catalog image.
    static var homeIcon: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .homeIcon)
#else
        .init()
#endif
    }

    /// The "profile_icon" asset catalog image.
    static var profileIcon: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .profileIcon)
#else
        .init()
#endif
    }

    /// The "search_icon" asset catalog image.
    static var searchIcon: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .searchIcon)
#else
        .init()
#endif
    }

    /// The "test_image" asset catalog image.
    static var test: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .test)
#else
        .init()
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    /// The "axxonsoft_logo" asset catalog image.
    static var axxonsoftLogo: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .axxonsoftLogo)
#else
        .init()
#endif
    }

    /// The "back_icon" asset catalog image.
    static var backIcon: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .backIcon)
#else
        .init()
#endif
    }

    /// The "home_icon" asset catalog image.
    static var homeIcon: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .homeIcon)
#else
        .init()
#endif
    }

    /// The "profile_icon" asset catalog image.
    static var profileIcon: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .profileIcon)
#else
        .init()
#endif
    }

    /// The "search_icon" asset catalog image.
    static var searchIcon: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .searchIcon)
#else
        .init()
#endif
    }

    /// The "test_image" asset catalog image.
    static var test: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .test)
#else
        .init()
#endif
    }

}
#endif

// MARK: - Thinnable Asset Support -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@available(watchOS, unavailable)
extension DeveloperToolsSupport.ColorResource {

    private init?(thinnableName: Swift.String, bundle: Foundation.Bundle) {
#if canImport(AppKit) && os(macOS)
        if AppKit.NSColor(named: NSColor.Name(thinnableName), bundle: bundle) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#elseif canImport(UIKit) && !os(watchOS)
        if UIKit.UIColor(named: thinnableName, in: bundle, compatibleWith: nil) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
#if !os(watchOS)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.Color {

    private init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
        if let resource = thinnableResource {
            self.init(resource)
        } else {
            return nil
        }
    }

}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

    private init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
        if let resource = thinnableResource {
            self.init(resource)
        } else {
            return nil
        }
    }

}
#endif

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@available(watchOS, unavailable)
extension DeveloperToolsSupport.ImageResource {

    private init?(thinnableName: Swift.String, bundle: Foundation.Bundle) {
#if canImport(AppKit) && os(macOS)
        if bundle.image(forResource: NSImage.Name(thinnableName)) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#elseif canImport(UIKit) && !os(watchOS)
        if UIKit.UIImage(named: thinnableName, in: bundle, compatibleWith: nil) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ImageResource?) {
#if !targetEnvironment(macCatalyst)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ImageResource?) {
#if !os(watchOS)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

