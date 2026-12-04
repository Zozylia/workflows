#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <Intents/Intents.h>

static void fake_request(id self, SEL _cmd, void (^handler)(INSiriAuthorizationStatus)) {
    if (handler) dispatch_async(dispatch_get_main_queue(), ^{
        handler(INSiriAuthorizationStatusDenied);
    });
}

static INSiriAuthorizationStatus fake_status(id self, SEL _cmd) {
    return INSiriAuthorizationStatusDenied;
}

__attribute__((constructor)) static void init(void) {
    Class meta = object_getClass([INPreferences class]);
    class_replaceMethod(meta, @selector(requestSiriAuthorization:), (IMP)fake_request, "v@:@?");
    class_replaceMethod(meta, @selector(siriAuthorizationStatus), (IMP)fake_status, "q@:");
}
