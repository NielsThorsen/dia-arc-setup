#import "StdPatch/StdPatch.h"

extern DPPatch DPHideEmptyCommandBarPrompts;

static char DPWasEmptyKey;
static id DPTextObserver;

static NSView *DPCommandBarOf(NSView *view) {
    for (NSView *up = view; up; up = up.superview) {
        if (DPIsKind(up, DPDiaCommandBar)) return up;
    }
    return nil;
}

static BOOL DPInFloatingChat(NSView *view) {
    for (NSView *up = view; up; up = up.superview) {
        if (DPIsKind(up, DPDiaPopover) && DPIsFloatingChat(up)) return YES;
    }
    return NO;
}

static NSTextView *DPInputTextOf(NSView *commandBar) {
    NSView *input = DPFindView(commandBar, ^BOOL(NSView *view) {
        return DPIsKind(view, DPDiaCommandBarInput);
    });
    return (NSTextView *)DPFindView(input ?: commandBar, ^BOOL(NSView *view) {
        return [view isKindOfClass:NSTextView.class];
    });
}

static BOOL DPInputIsEmpty(NSView *commandBar) {
    if (!commandBar || DPInFloatingChat(commandBar)) return NO;
    NSTextView *text = DPInputTextOf(commandBar);
    if (!text || text.hasMarkedText) return NO;
    NSString *trimmed = [text.string stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    return trimmed.length == 0;
}

static NSView *DPCommandBarIfInSuggestions(NSView *view) {
    BOOL inSuggestions = NO;
    for (NSView *up = view.superview; up; up = up.superview) {
        if (DPIsKind(up, DPDiaCommandBarSuggestions)) {
            inSuggestions = YES;
        } else if (DPIsKind(up, DPDiaCommandBar)) {
            return inSuggestions ? up : nil;
        }
    }
    return nil;
}

static void DPSyncAlpha(NSView *suggestions) {
    if (!suggestions) return;
    NSView *bar = DPCommandBarOf(suggestions);
    BOOL hide = DPHideEmptyCommandBarPrompts.on && bar && DPInputIsEmpty(bar);
    CGFloat want = hide ? 0.0 : 1.0;
    if (suggestions.alphaValue != want) suggestions.alphaValue = want;
}

static void DPReloadSuggestionsIn(NSView *bar) {
    NSView *suggestions = DPFindView(bar, ^BOOL(NSView *view) {
        return DPIsKind(view, DPDiaCommandBarSuggestions);
    });
    DPSyncAlpha(suggestions);
    NSTableView *table = (NSTableView *)DPFindView(suggestions, ^BOOL(NSView *view) {
        return [view isKindOfClass:NSTableView.class];
    });
    if (!table) return;
    @try {
        [table reloadData];
    } @catch (NSException *exception) {}
}

static NSString *DPImageView_accessibilityLabel(NSImageView *self, SEL _cmd) {
    NSString *label = DPCallOriginal(DPImageView_accessibilityLabel, self);
    if (DPHideEmptyCommandBarPrompts.on && ![label isEqualToString:@"chat"]) {
        NSView *bar = DPCommandBarIfInSuggestions(self);
        if (bar && DPInputIsEmpty(bar)) return @"chat";
    }
    return label;
}

static BOOL DPCommandBarText_doCommand(NSView *self, SEL _cmd, NSTextView *text, SEL command) {
    if (DPHideEmptyCommandBarPrompts.on && DPInputIsEmpty(DPCommandBarOf(self))) {
        if (command == @selector(insertNewline:)
            || command == @selector(moveUp:)
            || command == @selector(moveDown:)) {
            return YES;
        }
    }
    return DPCallOriginal(DPCommandBarText_doCommand, self, text, command);
}

static void DPSuggestions_viewDidMoveToWindow(NSView *self, SEL _cmd) {
    DPCallOriginal(DPSuggestions_viewDidMoveToWindow, self);
    if (!DPHideEmptyCommandBarPrompts.on || !self.window) return;
    DPSyncAlpha(self);
    NSView *bar = DPCommandBarOf(self);
    if (bar && DPInputIsEmpty(bar)) DPReloadSuggestionsIn(bar);
}

static void DPSuggestions_layout(NSView *self, SEL _cmd) {
    DPCallOriginal(DPSuggestions_layout, self);
    DPSyncAlpha(self);
}

static void DPHandleTextChange(NSNotification *note) {
    if (!DPHideEmptyCommandBarPrompts.on) return;
    NSTextView *text = note.object;
    if (![text isKindOfClass:NSTextView.class]) return;
    NSView *bar = DPCommandBarOf(text);
    if (!bar || DPInFloatingChat(bar)) return;
    BOOL empty = DPInputIsEmpty(bar);
    NSNumber *prev = DPGet(bar, &DPWasEmptyKey);
    if (prev && prev.boolValue == empty) return;
    DPSet(bar, &DPWasEmptyKey, @(empty));
    NSView *suggestions = DPFindView(bar, ^BOOL(NSView *view) {
        return DPIsKind(view, DPDiaCommandBarSuggestions);
    });
    DPSyncAlpha(suggestions);
    __weak NSView *weakBar = bar;
    dispatch_async(dispatch_get_main_queue(), ^{
        if (weakBar) DPReloadSuggestionsIn(weakBar);
    });
}

static void DPInstallHideEmptyCommandBarPrompts(void) {
    DPHookClass(NSImageView.class, @selector(accessibilityLabel), (IMP)DPImageView_accessibilityLabel);
    DPHook(DPDiaCommandBarSuggestions, @selector(viewDidMoveToWindow), (IMP)DPSuggestions_viewDidMoveToWindow);
    DPHook(DPDiaCommandBarSuggestions, @selector(layout), (IMP)DPSuggestions_layout);
    DPHook(DPDiaCommandBarText, @selector(textView:doCommandBySelector:), (IMP)DPCommandBarText_doCommand);
    DPTextObserver = [NSNotificationCenter.defaultCenter addObserverForName:NSTextDidChangeNotification
                                                                     object:nil
                                                                      queue:NSOperationQueue.mainQueue
                                                                 usingBlock:^(NSNotification *note) {
                                                                     DPHandleTextChange(note);
                                                                 }];
}

static void DPApplyHideEmptyCommandBarPrompts(DPPatch *patch) {
    for (NSView *bar in DPFindAllViews(DPDiaCommandBar)) {
        if (!DPInFloatingChat(bar)) DPReloadSuggestionsIn(bar);
    }
}

DP_PATCH(DPHideEmptyCommandBarPrompts) {
    .key = @"hideEmptyCommandBarPrompts",
    .defaultOn = YES,
    .requires = @"turnOffAI",
    .order = 93,
    .section = @"Command Bar",
    .title = @"Hide Empty Command Bar Prompts",
    .detail = @"Hide Dia’s built-in AI prompt suggestions when the command bar is empty. Real suggestions still appear as soon as you type.",
    .symbol = @"sparkles.slash eye.slash.fill",
    .tint = @"systemOrangeColor",
    .classes = DPClasses(DPDiaCommandBar, DPDiaCommandBarInput, DPDiaCommandBarText, DPDiaCommandBarSuggestions),
    .install = DPInstallHideEmptyCommandBarPrompts,
    .apply = DPApplyHideEmptyCommandBarPrompts,
};
