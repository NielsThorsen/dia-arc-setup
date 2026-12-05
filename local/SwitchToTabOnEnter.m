#import "StdPatch/StdPatch.h"

#define DPDiaSuggestionArrowLabel "_TtC15BoostCommandBar24SuggestionArrowLabelView"

extern DPPatch DPSwitchToTabOnEnter;

static char DPSwitchRowKey;
static char DPOrigLabelKey;
static _Thread_local BOOL gForceCommandModifier;

static const NSEventModifierFlags DPUserMods =
    NSEventModifierFlagCommand | NSEventModifierFlagOption | NSEventModifierFlagControl | NSEventModifierFlagShift;

static BOOL DPTextIsSwitchHint(NSString *text) {
    if (!text.length) return NO;
    return [text rangeOfString:@"to switch" options:NSCaseInsensitiveSearch].location != NSNotFound
        || [text isEqualToString:@"Switch to tab"];
}

static BOOL DPViewHasSwitchHint(NSView *root) {
    if (!root) return NO;
    if ([DPGet(root, &DPSwitchRowKey) boolValue]) return YES;
    NSView *arrowLabel = DPFindView(root, ^BOOL(NSView *view) {
        return DPIsKind(view, DPDiaSuggestionArrowLabel);
    });
    NSView *found = DPFindView(arrowLabel ?: root, ^BOOL(NSView *view) {
        if (![view isKindOfClass:NSTextField.class]) return NO;
        return DPTextIsSwitchHint(((NSTextField *)view).stringValue);
    });
    return found != nil;
}

static NSView *DPCommandBarOf(NSView *view) {
    for (NSView *up = view; up; up = up.superview) {
        if (DPIsKind(up, DPDiaCommandBar)) return up;
    }
    return nil;
}

static NSTableView *DPSuggestionsTableIn(NSView *bar) {
    NSView *suggestions = DPFindView(bar, ^BOOL(NSView *view) {
        return DPIsKind(view, DPDiaCommandBarSuggestions);
    });
    return (NSTableView *)DPFindView(suggestions, ^BOOL(NSView *view) {
        return [view isKindOfClass:NSTableView.class];
    });
}

static BOOL DPSelectedRowIsSwitchToTab(NSView *bar) {
    NSTableView *table = DPSuggestionsTableIn(bar);
    if (!table) return NO;
    NSInteger row = table.selectedRow;
    if (row < 0 || row >= table.numberOfRows) return NO;
    NSView *rowView = [table rowViewAtRow:row makeIfNecessary:NO];
    return DPViewHasSwitchHint(rowView);
}

static NSEventModifierFlags DPEvent_modifierFlags(NSEvent *self, SEL _cmd) {
    NSEventModifierFlags flags = DPCallOriginal(DPEvent_modifierFlags, self);
    return gForceCommandModifier ? (flags | NSEventModifierFlagCommand) : flags;
}

static NSEventModifierFlags DPEventClass_modifierFlags(id self, SEL _cmd) {
    NSEventModifierFlags flags = DPCallOriginal(DPEventClass_modifierFlags, self);
    return gForceCommandModifier ? (flags | NSEventModifierFlagCommand) : flags;
}

static BOOL DPCommandBarText_doCommand(NSView *self, SEL _cmd, NSTextView *text, SEL command) {
    if (DPSwitchToTabOnEnter.on
        && command == @selector(insertNewline:)
        && !text.hasMarkedText
        && (NSApp.currentEvent.modifierFlags & DPUserMods) == 0
        && DPSelectedRowIsSwitchToTab(DPCommandBarOf(self))) {
        gForceCommandModifier = YES;
        @try {
            return DPCallOriginal(DPCommandBarText_doCommand, self, text, command);
        } @finally {
            gForceCommandModifier = NO;
        }
    }
    return DPCallOriginal(DPCommandBarText_doCommand, self, text, command);
}

static void DPSuggestionCell_mouseDown(NSView *self, SEL _cmd, NSEvent *event) {
    if (DPSwitchToTabOnEnter.on
        && (event.modifierFlags & DPUserMods) == 0
        && DPViewHasSwitchHint(self)) {
        gForceCommandModifier = YES;
        @try {
            DPCallOriginal(DPSuggestionCell_mouseDown, self, event);
        } @finally {
            gForceCommandModifier = NO;
        }
        return;
    }
    DPCallOriginal(DPSuggestionCell_mouseDown, self, event);
}

static void DPSuggestionCell_mouseUp(NSView *self, SEL _cmd, NSEvent *event) {
    if (DPSwitchToTabOnEnter.on
        && (event.modifierFlags & DPUserMods) == 0
        && DPViewHasSwitchHint(self)) {
        gForceCommandModifier = YES;
        @try {
            DPCallOriginal(DPSuggestionCell_mouseUp, self, event);
        } @finally {
            gForceCommandModifier = NO;
        }
        return;
    }
    DPCallOriginal(DPSuggestionCell_mouseUp, self, event);
}

static void DPSuggestionsTable_mouseDown(NSTableView *self, SEL _cmd, NSEvent *event) {
    if (DPSwitchToTabOnEnter.on && (event.modifierFlags & DPUserMods) == 0) {
        NSPoint pt = [self convertPoint:event.locationInWindow fromView:nil];
        NSInteger row = [self rowAtPoint:pt];
        if (row >= 0 && row < self.numberOfRows && DPViewHasSwitchHint([self rowViewAtRow:row makeIfNecessary:NO])) {
            gForceCommandModifier = YES;
            @try {
                DPCallOriginal(DPSuggestionsTable_mouseDown, self, event);
            } @finally {
                gForceCommandModifier = NO;
            }
            return;
        }
    }
    DPCallOriginal(DPSuggestionsTable_mouseDown, self, event);
}

static void DPSuggestionCell_prepareForReuse(NSView *self, SEL _cmd) {
    DPSet(self, &DPSwitchRowKey, nil);
    DPCallOriginal(DPSuggestionCell_prepareForReuse, self);
}

static void DPSuggestionCell_layout(NSView *self, SEL _cmd) {
    DPCallOriginal(DPSuggestionCell_layout, self);
    NSView *arrowLabel = DPFindView(self, ^BOOL(NSView *view) {
        return DPIsKind(view, DPDiaSuggestionArrowLabel);
    });
    NSTextField *label = (NSTextField *)DPFindView(arrowLabel, ^BOOL(NSView *view) {
        return [view isKindOfClass:NSTextField.class];
    });
    if (!label) {
        DPSet(self, &DPSwitchRowKey, nil);
        return;
    }
    NSString *text = label.stringValue;
    if (DPSwitchToTabOnEnter.on && DPTextIsSwitchHint(text)) {
        DPSet(self, &DPSwitchRowKey, @YES);
        if (![text isEqualToString:@"Switch to tab"]) {
            DPSet(label, &DPOrigLabelKey, text);
            label.stringValue = @"Switch to tab";
        }
    } else if (!DPSwitchToTabOnEnter.on) {
        DPSet(self, &DPSwitchRowKey, nil);
        NSString *orig = DPGet(label, &DPOrigLabelKey);
        if (orig && [text isEqualToString:@"Switch to tab"]) {
            label.stringValue = orig;
            DPSet(label, &DPOrigLabelKey, nil);
        }
    } else if (!DPTextIsSwitchHint(text)) {
        DPSet(self, &DPSwitchRowKey, nil);
    }
}

static void DPInstallSwitchToTabOnEnter(void) {
    DPHookClass(NSEvent.class, @selector(modifierFlags), (IMP)DPEvent_modifierFlags);
    DPHookClass(object_getClass(NSEvent.class), @selector(modifierFlags), (IMP)DPEventClass_modifierFlags);
    DPHook(DPDiaCommandBarText, @selector(textView:doCommandBySelector:), (IMP)DPCommandBarText_doCommand);
    DPHook(DPDiaSuggestionCell, @selector(mouseDown:), (IMP)DPSuggestionCell_mouseDown);
    DPHook(DPDiaSuggestionCell, @selector(mouseUp:), (IMP)DPSuggestionCell_mouseUp);
    if (objc_getClass(DPDiaSuggestionsTable)) {
        DPHook(DPDiaSuggestionsTable, @selector(mouseDown:), (IMP)DPSuggestionsTable_mouseDown);
    }
    DPHook(DPDiaSuggestionCell, @selector(layout), (IMP)DPSuggestionCell_layout);
    DPHook(DPDiaSuggestionCell, @selector(prepareForReuse), (IMP)DPSuggestionCell_prepareForReuse);
}

DP_PATCH(DPSwitchToTabOnEnter) {
    .key = @"switchToTabOnEnter",
    .defaultOn = YES,
    .order = 95,
    .section = @"Command Bar",
    .title = @"Switch to Tab on Enter",
    .detail = @"Switch directly to existing or pinned tabs on plain Enter or click in the command bar instead of holding ⌘.",
    .symbol = @"arrow.right.circle.fill",
    .tint = @"systemOrangeColor",
    .classes = DPClasses(DPDiaCommandBar, DPDiaCommandBarSuggestions, DPDiaCommandBarText, DPDiaSuggestionCell, DPDiaSuggestionArrowLabel),
    .install = DPInstallSwitchToTabOnEnter,
};
