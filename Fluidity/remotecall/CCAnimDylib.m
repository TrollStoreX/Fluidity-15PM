#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static IMP RCDuoCCViewDidAppearOriginal = NULL;
static BOOL RCDuoCCViewHookInstalled = NO;

static void RCDuoCCViewDidAppear(id self, SEL _cmd, BOOL animated) {
    if (RCDuoCCViewDidAppearOriginal) {
        ((void (*)(id, SEL, BOOL))RCDuoCCViewDidAppearOriginal)(
            self, _cmd, animated);
    }
    UIView *background = [self valueForKey:@"overlayBackgroundView"];
    UIView *modules = [self valueForKey:@"moduleContainerView"];
    if (background) {
        background.transform = CGAffineTransformIdentity;
        background.alpha = 1.0;
        [UIView animateWithDuration:0.45
                              delay:0
             usingSpringWithDamping:0.85
              initialSpringVelocity:0
                            options:UIViewAnimationOptionBeginFromCurrentState |
                                    UIViewAnimationOptionAllowUserInteraction
                         animations:^{
            background.transform = CGAffineTransformMakeScale(0.92, 0.92);
        } completion:nil];
    }
    if (modules) {
        modules.alpha = 0.0;
        [UIView animateWithDuration:0.30
                              delay:0.05
                            options:UIViewAnimationOptionBeginFromCurrentState |
                                    UIViewAnimationOptionAllowUserInteraction
                         animations:^{
            modules.alpha = 1.0;
        } completion:nil];
    }
}

__attribute__((visibility("default")))
int RCDuoInstallCCViewHook(void) {
    if (RCDuoCCViewHookInstalled) return 1;
    Class cls = objc_getClass("CCUIMainViewController");
    if (!cls) return 0;
    SEL selector = sel_registerName("viewDidAppear:");
    Method method = class_getInstanceMethod(cls, selector);
    if (!method) return 0;
    IMP original = method_getImplementation(method);
    const char *types = method_getTypeEncoding(method);
    if (class_addMethod(cls, selector, (IMP)RCDuoCCViewDidAppear, types)) {
        RCDuoCCViewDidAppearOriginal = original;
    } else {
        RCDuoCCViewDidAppearOriginal = original;
        method_setImplementation(method, (IMP)RCDuoCCViewDidAppear);
    }
    RCDuoCCViewHookInstalled = YES;
    return 1;
}

__attribute__((constructor))
static void RCDuoCCAnimDylibInit(void) {
    (void)RCDuoInstallCCViewHook();
}
