#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>

static void doNothing(id self, SEL _cmd) {
    // пусто
}

static void forceHook(void) {
    Class cls = objc_getClass("INPreferences");
    if (!cls) return;

    // Instance method
    Method m1 = class_getInstanceMethod(cls, @selector(assertThisProcessHasSiriEntitlement));
    if (m1) {
        method_setImplementation(m1, (IMP)doNothing);
    }

    // Class method
    Method m2 = class_getClassMethod(cls, @selector(assertThisProcessHasSiriEntitlement));
    if (m2) {
        method_setImplementation(m2, (IMP)doNothing);
    }

    // На некоторых версиях iOS метод может быть с подчёркиванием
    Method m3 = class_getInstanceMethod(cls, NSSelectorFromString(@"_assertThisProcessHasSiriEntitlement"));
    if (m3) {
        method_setImplementation(m3, (IMP)doNothing);
    }
}

// Запускаем как можно раньше
__attribute__((constructor))
static void earlyInit(void) {
    forceHook();
}

// И ещё раз чуть позже (на случай если класс ещё не загрузился)
__attribute__((constructor))
static void lateInit(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        forceHook();
    });
}
