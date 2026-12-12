// clang++ -std=c++17 -fobjc-arc -framework Cocoa -Iinc tests/automationnode.mm -o /tmp/automationnode && /tmp/automationnode
#import <Cocoa/Cocoa.h>
#include "avalonia-native-guids.h"
#include "comimpl.h"
#import "../src/OSX/AvnAutomationNode.h"
#include <cassert>

@interface TestElement : NSAccessibilityElement <AvnAccessibility>
@property int changes;
@end
@implementation TestElement
- (void)raiseChildrenChanged { self.changes++; }
- (void)raiseFocusChanged {}
- (void)raisePropertyChanged:(AvnAutomationProperty)property {}
@end

int main()
{
    ComPtr<AvnAutomationNode> node(new AvnAutomationNode(nil), true);
    __weak TestElement* released;
    @autoreleasepool
    {
        TestElement* element = [TestElement new];
        released = element;
        node->SetOwner(element);
        node->ChildrenChanged();
        assert(element.changes == 1);
    }
    assert(released == nil && node->GetOwner() == nil);
    node->ChildrenChanged();
    @autoreleasepool
    {
        TestElement* replacement = [TestElement new];
        node->SetOwner(replacement);
        assert(node->GetOwner() == replacement);
        node->ChildrenChanged();
        assert(replacement.changes == 1);
        node->Dispose();
        assert(node->GetOwner() == nil);
    }
}
