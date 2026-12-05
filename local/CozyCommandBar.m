#import "StdPatch/StdPatch.h"

extern DPPatch DPCozyCommandBar;

static char DPCozyBackdropKey;
static char DPCozyBorderKey;

static BOOL DPPanelIsDark(NSView *view) {
    NSAppearanceName match = [view.effectiveAppearance bestMatchFromAppearancesWithNames:@[
        NSAppearanceNameDarkAqua,
        NSAppearanceNameAqua,
    ]];
    return [match isEqualToString:NSAppearanceNameDarkAqua];
}

static void DPApplyCozyStyle(NSView *panel) {
    if (!panel) return;

    NSVisualEffectView *backdrop = DPGet(panel, &DPCozyBackdropKey);
    NSView *borderView = DPGet(panel, &DPCozyBorderKey);

    if (!DPCozyCommandBar.on || !DPIsKind(panel.superview, "DPCommandBarOverlay")) {
        [backdrop removeFromSuperview];
        [borderView removeFromSuperview];
        DPSet(panel, &DPCozyBackdropKey, nil);
        DPSet(panel, &DPCozyBorderKey, nil);
        return;
    }

    BOOL dark = DPPanelIsDark(panel);

    if (!backdrop) {
        backdrop = [[NSVisualEffectView alloc] initWithFrame:panel.bounds];
        backdrop.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        backdrop.blendingMode = NSVisualEffectBlendingModeWithinWindow;
        backdrop.state = NSVisualEffectStateActive;
        backdrop.wantsLayer = YES;
        backdrop.layer.cornerRadius = 22.0;
        backdrop.layer.cornerCurve = kCACornerCurveContinuous;
        backdrop.layer.masksToBounds = YES;
        [panel addSubview:backdrop positioned:NSWindowBelow relativeTo:nil];
        DPSet(panel, &DPCozyBackdropKey, backdrop);
    }
    backdrop.material = dark ? NSVisualEffectMaterialHUDWindow : NSVisualEffectMaterialPopover;
    if (!NSEqualRects(backdrop.frame, panel.bounds)) backdrop.frame = panel.bounds;

    if (!borderView) {
        Class borderCls = NSClassFromString(@"DPCozyBorderOverlayView") ?: NSView.class;
        borderView = [[borderCls alloc] initWithFrame:panel.bounds];
        borderView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        borderView.wantsLayer = YES;
        borderView.layer.cornerRadius = 22.0;
        borderView.layer.cornerCurve = kCACornerCurveContinuous;
        borderView.layer.borderWidth = 1.0;
        borderView.layer.masksToBounds = YES;
        [panel addSubview:borderView positioned:NSWindowAbove relativeTo:nil];
        DPSet(panel, &DPCozyBorderKey, borderView);
    }
    if (!NSEqualRects(borderView.frame, panel.bounds)) borderView.frame = panel.bounds;

    // Warm subtle rim highlight + soft cozy tint on the frosted glass.
    NSColor *rim = dark
        ? [NSColor colorWithSRGBRed:1.0 green:0.96 blue:0.90 alpha:0.15]
        : [NSColor colorWithSRGBRed:0.18 green:0.14 blue:0.10 alpha:0.10];
    NSColor *tint = dark
        ? [NSColor colorWithSRGBRed:0.11 green:0.10 blue:0.11 alpha:0.42]
        : [NSColor colorWithSRGBRed:0.99 green:0.98 blue:0.96 alpha:0.48];
    borderView.layer.borderColor = rim.CGColor;
    backdrop.layer.backgroundColor = tint.CGColor;

    // Soften Dia's flat solid background layers inside the lifted panel so the frosted glass comes through.
    panel.wantsLayer = YES;
    panel.layer.cornerRadius = 22.0;
    panel.layer.cornerCurve = kCACornerCurveContinuous;
    if (panel.layer.backgroundColor) {
        NSColor *bg = [NSColor colorWithCGColor:panel.layer.backgroundColor];
        if (bg && bg.alphaComponent > 0.78) {
            panel.layer.backgroundColor = [bg colorWithAlphaComponent:0.55].CGColor;
        }
    }
    for (NSView *sub in panel.subviews) {
        if (sub == backdrop || sub == borderView || DPIsKind(sub, DPDiaShadowView)) continue;
        if (sub.layer.cornerRadius > 0) {
            sub.layer.cornerRadius = 22.0;
            sub.layer.cornerCurve = kCACornerCurveContinuous;
        }
        if (sub.layer.backgroundColor) {
            NSColor *bg = [NSColor colorWithCGColor:sub.layer.backgroundColor];
            if (bg && bg.alphaComponent > 0.78) {
                sub.layer.backgroundColor = [bg colorWithAlphaComponent:0.58].CGColor;
            }
        }
        if (DPIsKind(sub, DPDiaCommandBar)) {
            for (NSView *child in sub.subviews) {
                if (child.layer.backgroundColor) {
                    NSColor *bg = [NSColor colorWithCGColor:child.layer.backgroundColor];
                    if (bg && bg.alphaComponent > 0.78) {
                        child.layer.backgroundColor = [bg colorWithAlphaComponent:0.58].CGColor;
                    }
                }
            }
        }
    }
}

static void DPPanel_layout(NSView *self, SEL _cmd) {
    DPCallOriginal(DPPanel_layout, self);
    DPApplyCozyStyle(self);
}

static NSView *DPBorder_hitTest(NSView *self, SEL _cmd, NSPoint point) {
    return nil;
}

static void DPInstallCozyCommandBar(void) {
    // Ensure borderView never intercepts mouse clicks.
    Class borderCls = objc_allocateClassPair(NSView.class, "DPCozyBorderOverlayView", 0);
    if (borderCls) {
        class_addMethod(borderCls, @selector(hitTest:), (IMP)DPBorder_hitTest, "@@:{CGPoint=dd}");
        objc_registerClassPair(borderCls);
    }
    DPHook(DPDiaAssistantPanel, @selector(layout), (IMP)DPPanel_layout);
}

static void DPApplyCozyCommandBar(DPPatch *patch) {
    for (NSView *panel in DPFindAllViews(DPDiaAssistantPanel)) {
        DPApplyCozyStyle(panel);
    }
}

DP_PATCH(DPCozyCommandBar) {
    .key = @"cozyCommandBar",
    .defaultOn = YES,
    .requires = @"commandBar",
    .order = 96,
    .section = @"Command Bar",
    .title = @"Cozy Command Bar",
    .detail = @"Style the floating ⌘T and ⌘L command bar with frosted glass, softer 22pt squircle corners, and a warm subtle rim highlight.",
    .symbol = @"sparkles.rectangle.stack",
    .tint = @"systemOrangeColor",
    .classes = DPClasses(DPDiaAssistantPanel, DPDiaCommandBar, "DPCommandBarOverlay"),
    .install = DPInstallCozyCommandBar,
    .apply = DPApplyCozyCommandBar,
};
