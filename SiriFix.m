#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>

#pragma mark - Dummy implementations

static void doNothing(id self, SEL _cmd) {}

static NSInteger alwaysAuthorized(id self, SEL _cmd) {
    return 3; // INSiriAuthorizationStatusAuthorized
}

static void fakeRequestAuthorization(id self, SEL _cmd, id handler) {
    if (handler) {
        void (^block)(NSInteger) = handler;
        block(3);
    }
}

static id returnNil(id self, SEL _cmd) {
    return nil;
}

#pragma mark - Hooking

static void applyHooks(void) {
    Class cls = objc_getClass("INPreferences");
    if (!cls) return;

    // 1. assertThisProcessHasSiriEntitlement (instance + class + private)
    Method m1 = class_getInstanceMethod(cls, @selector(assertThisProcessHasSiriEntitlement));
    if (m1) method_setImplementation(m1, (IMP)doNothing);

    Method m2 = class_getClassMethod(cls, @selector(assertThisProcessHasSiriEntitlement));
    if (m2) method_setImplementation(m2, (IMP)doNothing);

    Method m3 = class_getInstanceMethod(cls, NSSelectorFromString(@"_assertThisProcessHasSiriEntitlement"));
    if (m3) method_setImplementation(m3, (IMP)doNothing);

    // 2. siriAuthorizationStatus
    Method m4 = class_getClassMethod(cls, @selector(siriAuthorizationStatus));
    if (m4) method_setImplementation(m4, (IMP)alwaysAuthorized);

    Method m5 = class_getInstanceMethod(cls, @selector(siriAuthorizationStatus));
    if (m5) method_setImplementation(m5, (IMP)alwaysAuthorized);

    // 3. requestSiriAuthorization:
    Method m6 = class_getClassMethod(cls, @selector(requestSiriAuthorization:));
    if (m6) method_setImplementation(m6, (IMP)fakeRequestAuthorization);

    // 4. sharedPreferences (часто именно через него всё начинается)
    Method m7 = class_getClassMethod(cls, @selector(sharedPreferences));
    if (m7) method_setImplementation(m7, (IMP)returnNil);
}

#pragma mark - Early + Late constructors

__attribute__((constructor))
static void earlyInit(void) {
    applyHooks();
}

// Ещё раз через 0.1 сек и на main queue
__attribute__((constructor))
static void lateInit(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.05 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        applyHooks();
    });
    
    dispatch_async(dispatch_get_main_queue(), ^{
        applyHooks();
    });
}
