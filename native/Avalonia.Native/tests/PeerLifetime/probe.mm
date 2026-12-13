#import <Cocoa/Cocoa.h>

static NSView* FindAutomationView(NSView* view)
{
    if ([view respondsToSelector:@selector(recalculateAccessibiltyChildren)])
        return view;
    for (NSView* child in view.subviews)
        if (NSView* found = FindAutomationView(child))
            return found;
    return nil;
}

static bool HasProbe(id element)
{
    if ([[element accessibilityIdentifier] isEqualToString:@"peer-lifetime-probe"])
        return [element accessibilityParent] != nil;
    for (id child in [element accessibilityChildren])
        if (HasProbe(child))
            return true;
    return false;
}

// Exercise native-to-managed peer callbacks through the same AppKit selectors as a screen reader.
extern "C" int QueryPeerTree(NSWindow* window)
{
    @autoreleasepool
    {
        NSView* view = FindAutomationView(window.contentView);
        for (id child in [view accessibilityChildren])
            if (HasProbe(child))
                return 1;
        return 0;
    }
}
