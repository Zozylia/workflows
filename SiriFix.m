#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <Intents/Intents.h>

static uintptr_t zero_imp(id self, SEL _cmd) { return 0; }

static void fake_request(id self, SEL _cmd, void (^handler)(INSiriAuthorizationStatus)) {
    if (handler) dispatch_async(dispatch_get_main_queue(), ^{
        handler(INSiriAuthorizationStatusDenied);
    });
}

__attribute__((constructor)) static void init(void) {
    Class meta = object_getClass([INPreferences class]);

    unsigned int n = 0;
    Method *list = class_copyMethodList(meta, &n);
    for (unsigned int i = 0; i < n; i++) {
        method_setImplementation(list[i], (IMP)zero_imp);
    }
    free(list);

    class_replaceMethod(meta, @selector(requestSiriAuthorization:), (IMP)fake_request, "v@:@?");
}
