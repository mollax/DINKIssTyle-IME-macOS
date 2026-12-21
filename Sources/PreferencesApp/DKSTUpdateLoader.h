#import <Cocoa/Cocoa.h>

@protocol DKSTUpdateService <NSObject>
+ (void)checkManually:(BOOL)manual;
@end

// This fork distributes updates through its own GitHub releases.
static inline void DKSTCheckUpdates(BOOL manual) {
  if (manual) {
    [NSWorkspace.sharedWorkspace openURL:[NSURL URLWithString:
        @"https://github.com/mollax/DINKIssTyle-IME-macOS/releases"]];
  }
}
