// SiriFix.m — no external deps, inline interpose
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <Intents/Intents.h>
#import <dlfcn.h>

extern void objc_exception_throw(id exception);

static void (*orig_objc_exception_throw)(id);

static void hooked_objc_exception_throw(id exception) {
    NSString *reason = [exception respondsToSelector:@selector(reason)] ? [exception reason] : nil;
    if (reason && [reason rangeOfString:@"com.apple.developer.siri"].location != NSNotFound) {
        NSLog(@"[VKSiriFix] swallowed Siri entitlement exception");
        return;
    }
    if (orig_objc_exception_throw) orig_objc_exception_throw(exception);
}

__attribute__((constructor))
static void init(void) {
    orig_objc_exception_throw = (void(*)(id))dlsym(RTLD_DEFAULT, "objc_exception_throw");

    Class cls = objc_getClass("INPreferences");
    if (cls) {
        Class meta = object_getClass(cls);
        unsigned int n = 0;
        Method *list = class_copyMethodList(meta, &n);
        for (unsigned int i = 0; i < n; i++) {
            class_replaceMethod(meta, method_getName(list[i]),
                imp_implementationWithBlock(^(id self) { return (id)nil; }),
                method_getTypeEncoding(list[i]));
        }
        free(list);

        class_replaceMethod(meta, @selector(requestSiriAuthorization:), imp_implementationWithBlock(
            ^(id self, void (^handler)(INSiriAuthorizationStatus)) {
                if (handler) dispatch_async(dispatch_get_main_queue(), ^{ handler(INSiriAuthorizationStatusDenied); });
            }), "v@:@?");

        NSLog(@"[VKSiriFix] INPreferences neutralized");
    }
}

typedef struct { const void *replacement; const void *replacee; } interpose_t;
__attribute__((used)) static const interpose_t interposers[]
    __attribute__((section("__DATA,__interpose"))) = {
    { (const void *)hooked_objc_exception_throw, (const void *)objc_exception_throw }
};
