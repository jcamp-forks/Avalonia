// From native/Avalonia.Native on macOS:
// clang++ -std=c++11 -fobjc-arc -framework Foundation -Iinc tests/automationchildren.mm -o /tmp/automationchildren && /tmp/automationchildren
#import "../src/OSX/automationchildren.h"
#include <cassert>

struct Counted
{
    unsigned int refs = 1;
    void AddRef() { ++refs; }
    void Release() { assert(refs > 0); --refs; }
};

struct PeerArray : Counted
{
    Counted peers[2];
    unsigned int count = 4;
    unsigned int GetCount() { return count; }

    HRESULT Get(unsigned int index, Counted** result)
    {
        if (index == 1) return E_FAIL;
        if (index == 2) return S_OK; // an unavailable peer
        *result = &peers[index == 0 ? 0 : 1];
        (*result)->AddRef();
        return S_OK;
    }
};

int main()
{
    @autoreleasepool
    {
        Counted focused;
        auto existingElement = [&](Counted* peer) -> id {
            assert(peer == &focused && peer->refs == 2);
            return @"existing element";
        };
        for (int i = 0; i < 100; ++i)
        {
            focused.AddRef(); // the owned reference returned on each lookup
            assert(AcquireOwnedAccessibilityPeer(&focused, existingElement) != nil);
            assert(focused.refs == 1);
        }
        assert(AcquireOwnedAccessibilityPeer(static_cast<Counted*>(nullptr), existingElement) == nil);

        PeerArray children;
        auto acquire = [&](Counted* peer) -> id {
            assert(children.refs == 2 && peer->refs == 2);
            return peer == &children.peers[0] ? @"first" : @"last";
        };
        for (int i = 0; i < 100; ++i)
        {
            children.AddRef(); // the owned reference returned by GetChildren
            NSArray* result = CollectAccessibilityChildren<Counted>(&children, acquire);
            assert(([result isEqualToArray:@[@"first", @"last"]]));
            assert(children.refs == 1);
            for (const auto& peer : children.peers) assert(peer.refs == 1);
        }
        children.count = 0;
        children.AddRef();
        assert(CollectAccessibilityChildren<Counted>(&children, acquire) == nil);
        assert(children.refs == 1);
        assert(CollectAccessibilityChildren<Counted>(static_cast<PeerArray*>(nullptr), acquire) == nil);
    }
}
