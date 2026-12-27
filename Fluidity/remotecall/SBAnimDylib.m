#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <stdlib.h>
#import <string.h>

static IMP RCDuoSBGenieDidMoveOriginal = NULL;
static BOOL RCDuoSBGenieHookInstalled = NO;

static void RCDuoSBGenieDidMoveToParentModifier(id self, SEL _cmd, id parent) {
    const char *flag = getenv("RCDUO_SB_GENIE_DISABLED");
    BOOL disableGenie = (!flag || strcmp(flag, "0") != 0);
    if (disableGenie) {
        SEL setter = sel_registerName("setGenieDisabled:");
        if ([self respondsToSelector:setter]) {
            ((void (*)(id, SEL, BOOL))objc_msgSend)(self, setter, YES);
        }
    }
    if (RCDuoSBGenieDidMoveOriginal) {
        ((void (*)(id, SEL, id))RCDuoSBGenieDidMoveOriginal)(
            self, _cmd, parent);
    }
}

__attribute__((visibility("default")))
int RCDuoInstallSBGenieHook(void) {
    if (RCDuoSBGenieHookInstalled) return 1;
    Class cls = objc_getClass("SBFullScreenToHomeIconZoomSwitcherModifier");
    if (!cls) return 0;
    SEL selector = sel_registerName("didMoveToParentModifier:");
    Method method = class_getInstanceMethod(cls, selector);
    if (!method) return 0;
    IMP original = method_getImplementation(method);
    const char *types = method_getTypeEncoding(method);
    if (class_addMethod(cls, selector, (IMP)RCDuoSBGenieDidMoveToParentModifier,
                        types)) {
        RCDuoSBGenieDidMoveOriginal = original;
    } else {
        RCDuoSBGenieDidMoveOriginal = original;
        method_setImplementation(method,
                                 (IMP)RCDuoSBGenieDidMoveToParentModifier);
    }
    RCDuoSBGenieHookInstalled = YES;
    NSLog(@"RC DUO SB_GENIE hook installed=1 class=%@", cls);
    return 1;
}

__attribute__((constructor))
static void RCDuoSBAnimDylibInit(void) {
    (void)RCDuoInstallSBGenieHook();
}
