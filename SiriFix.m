#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>

// Хук метода assertThisProcessHasSiriEntitlement
static void hooked_assertThisProcessHasSiriEntitlement(id self, SEL _cmd) {
    // Просто ничего не делаем — краш больше не происходит
    // NSLog(@"[SiriFix] Bypassed assertThisProcessHasSiriEntitlement");
}

__attribute__((constructor))
static void siriFixInit(void) {
    @autoreleasepool {
        Class cls = objc_getClass("INPreferences");
        if (!cls) {
            // NSLog(@"[SiriFix] INPreferences class not found");
            return;
        }

        // Instance method
        Method instanceMethod = class_getInstanceMethod(cls, @selector(assertThisProcessHasSiriEntitlement));
        if (instanceMethod) {
            method_setImplementation(instanceMethod, (IMP)hooked_assertThisProcessHasSiriEntitlement);
        }

        // Class method (на всякий случай)
        Method classMethod = class_getClassMethod(cls, @selector(assertThisProcessHasSiriEntitlement));
        if (classMethod) {
            method_setImplementation(classMethod, (IMP)hooked_assertThisProcessHasSiriEntitlement);
        }

        // NSLog(@"[SiriFix] Successfully hooked INPreferences");
    }
}
