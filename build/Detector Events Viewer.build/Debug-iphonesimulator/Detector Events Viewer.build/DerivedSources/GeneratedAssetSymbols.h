#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The "axxonsoft_logo" asset catalog image resource.
static NSString * const ACImageNameAxxonsoftLogo AC_SWIFT_PRIVATE = @"axxonsoft_logo";

/// The "back_icon" asset catalog image resource.
static NSString * const ACImageNameBackIcon AC_SWIFT_PRIVATE = @"back_icon";

/// The "home_icon" asset catalog image resource.
static NSString * const ACImageNameHomeIcon AC_SWIFT_PRIVATE = @"home_icon";

/// The "profile_icon" asset catalog image resource.
static NSString * const ACImageNameProfileIcon AC_SWIFT_PRIVATE = @"profile_icon";

/// The "search_icon" asset catalog image resource.
static NSString * const ACImageNameSearchIcon AC_SWIFT_PRIVATE = @"search_icon";

/// The "test_image" asset catalog image resource.
static NSString * const ACImageNameTestImage AC_SWIFT_PRIVATE = @"test_image";

#undef AC_SWIFT_PRIVATE
