#pragma once
#include "avalonia-native.h"
#include "AvnAccessibility.h"

// Defines a means for managed code to raise accessibility events.
class AvnAutomationNode : public ComSingleObject<IAvnAutomationNode, &IID_IAvnAutomationNode>
{
public:
    FORWARD_IUNKNOWN()
    AvnAutomationNode(id <AvnAccessibility> owner) { _owner = owner; }
    id<AvnAccessibility> GetOwner() { return _owner; }
    void SetOwner(id<AvnAccessibility> owner) { _owner = owner; }
    virtual void Dispose() override { _owner = nil; }
    virtual void ChildrenChanged () override { [_owner raiseChildrenChanged]; }
    virtual void PropertyChanged (AvnAutomationProperty property) override { [_owner raisePropertyChanged:property]; }
    virtual void FocusChanged () override { [_owner raiseFocusChanged]; }
private:
    // The Cocoa element owns a managed peer which holds this node. A strong owner
    // here pins the entire control tree even after Cocoa drops the element.
    __weak id <AvnAccessibility> _owner;
};
