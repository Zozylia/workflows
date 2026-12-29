#import <Foundation/Foundation.h>
#import <objc/runtime.h>

@interface FakeINPreferences : NSObject
+ (id)sharedPreferences;
+ (NSInteger)siriAuthorizationStatus;
+ (void)requestSiriAuthorization:(id)handler;
- (void)assertThisProcessHasSiriEntitlement;
@end

@implementation FakeINPreferences

+ (id)sharedPreferences {
    return nil; // или [FakeINPreferences new]
}

+ (NSInteger)siriAuthorizationStatus {
    return 3; // Authorized
}

+ (void)requestSiriAuthorization:(id)handler {
    if (handler) {
        void (^block)(NSInteger) = handler;
        block(3);
    }
}

- (void)assertThisProcessHasSiriEntitlement {
    // ничего
}

@end

static void swizzle(Class origClass, SEL origSel, Class newClass, SEL newSel) {
    Method origMethod = class_getClassMethod(origClass, origSel);
    Method newMethod = class_getClassMethod(newClass, newSel);
    if (origMethod && newMethod) {
        method_exchangeImplementations(origMethod, newMethod);
    }
}

__attribute__((constructor))
static void init(void) {
    Class cls = objc_getClass("INPreferences");
    if (!cls) return;

    // Подменяем критичные методы
    swizzle(cls, @selector(siriAuthorizationStatus), [FakeINPreferences class], @selector(siriAuthorizationStatus));
    swizzle(cls, @selector(requestSiriAuthorization:), [FakeINPreferences class], @selector(requestSiriAuthorization:));

    // assert
    Method assertM = class_getInstanceMethod(cls, @selector(assertThisProcessHasSiriEntitlement));
    if (assertM) {
        method_setImplementation(assertM, class_getMethodImplementation([FakeINPreferences class], @selector(assertThisProcessHasSiriEntitlement)));
    }
}
