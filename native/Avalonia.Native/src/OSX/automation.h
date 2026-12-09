#pragma once

#import <Cocoa/Cocoa.h>
#include "AvnAccessibility.h"
NS_ASSUME_NONNULL_BEGIN

class IAvnAutomationPeer;

@interface AvnAccessibilityElement : NSAccessibilityElement <AvnAccessibility>
+ (NSMutableArray* _Nullable)childrenOfPeer:(IAvnAutomationPeer*)peer;
+ (id _Nullable) acquireOwned:(IAvnAutomationPeer * _Nullable)peer;
+ (id _Nullable) acquire:(IAvnAutomationPeer *) peer;
@end

NS_ASSUME_NONNULL_END
