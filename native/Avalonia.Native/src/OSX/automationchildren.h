#pragma once

#import <Foundation/Foundation.h>
#include "comimpl.h"

// Single-peer getters transfer a COM reference even when Cocoa already has the element.
template<class Peer, class Acquire>
id AcquireOwnedAccessibilityPeer(Peer* ownedPeer, Acquire acquire)
{
    ComPtr<Peer> peer(ownedPeer, true);
    return peer ? acquire(peer.getRaw()) : nil;
}

// GetChildren transfers one COM reference, as does every successful Get. Cocoa owns
// the resulting accessibility elements independently of those temporary references.
template<class Peer, class Array, class Acquire>
NSMutableArray* CollectAccessibilityChildren(Array* ownedChildren, Acquire acquire)
{
    ComPtr<Array> children(ownedChildren, true);
    auto count = children ? children->GetCount() : 0;
    if (!count)
        return nil;

    auto result = [[NSMutableArray alloc] initWithCapacity:count];
    for (unsigned int i = 0; i < count; ++i)
    {
        ComPtr<Peer> child;
        if (children->Get(i, child.getPPV()) == S_OK && child)
        {
            if (id element = acquire(child.getRaw()))
                [result addObject:element];
        }
    }
    return result;
}
