#import "StdPatch/StdPatch.h"

extern DPPatch DPHideAddressBarChatToggle;

static BOOL DPIsChatToggleView(NSView *view) {
    return DPIsKind(view, DPDiaToggleControl);
}

static BOOL DPInsideAddressField(NSView *view) {
    for (NSView *up = view; up; up = up.superview) {
        if (DPIsKind(up, DPDiaAddressField) || DPIsKind(up, DPDiaToggleControl)) return YES;
    }
    return NO;
}

static void DPHideChatInMenu(NSMenu *menu, NSView *view) {
    if (!DPHideAddressBarChatToggle.on || !menu || !view || !DPInsideAddressField(view)) return;
    for (NSMenuItem *item in menu.itemArray) {
        if ([item.title isEqualToString:@"Chat"]) {
            item.hidden = YES;
        }
    }
}

static BOOL DPNSMenu_popUp(NSMenu *self, SEL _cmd, NSMenuItem *item, NSPoint location, NSView *view) {
    DPHideChatInMenu(self, view);
    return DPCallOriginal(DPNSMenu_popUp, self, item, location, view);
}

static void DPNSMenu_popUpContext(id self, SEL _cmd, NSMenu *menu, NSEvent *event, NSView *view) {
    DPHideChatInMenu(menu, view);
    DPCallOriginal(DPNSMenu_popUpContext, self, menu, event, view);
}

static void DPInstallHideAddressBarChatToggle(void) {
    DPHook("NSMenu", @selector(popUpMenuPositioningItem:atLocation:inView:), (IMP)DPNSMenu_popUp);
    DPHookClass(object_getClass(NSMenu.class), @selector(popUpContextMenu:withEvent:forView:), (IMP)DPNSMenu_popUpContext);
}

DP_PATCH(DPHideAddressBarChatToggle) {
    .key = @"hideAddressBarChatToggle",
    .defaultOn = YES,
    .requires = @"turnOffAI",
    .order = 96,
    .section = @"AI",
    .title = @"Hide Address Bar Chat Toggle",
    .detail = @"Hide the Google/Chat switcher button in the address bar and remove Chat from its dropdown menu.",
    .symbol = @"bubble.left.and.exclamationmark.bubble.right.fill eye.slash.fill",
    .tint = @"systemPurpleColor",
    .classes = DPClasses(DPDiaToggleControl, DPDiaAddressField),
    .hides = DPIsChatToggleView,
    .install = DPInstallHideAddressBarChatToggle,
};
