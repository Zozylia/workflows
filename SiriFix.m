// SiriFix.m
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <Intents/Intents.h>

static id stub_alloc(id self, SEL _cmd) {
    return class_createInstance(object_getClass(self) == object_getClass([INPreferences class])
        ? [INPreferences class] : self, 0);
}

static void fake_request(id self, SEL _cmd, void (^handler)(INSiriAuthorizationStatus)) {
    if (handler) dispatch_async(dispatch_get_main_queue(), ^{
        handler(INSiriAuthorizationStatusDenied);
    });
}

__attribute__((constructor))
static void init(void) {
    Class cls = objc_getClass("INPreferences");
    if (!cls) return;
    Class meta = object_getClass(cls);

    Method allocM = class_getClassMethod(cls, @selector(alloc));
    if (allocM) method_setImplementation(allocM, (IMP)stub_alloc);

    class_replaceMethod(meta, @selector(requestSiriAuthorization:),
                         (IMP)fake_request, "v@:@?");
}
