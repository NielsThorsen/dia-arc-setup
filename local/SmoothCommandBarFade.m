#import "StdPatch/StdPatch.h"

extern DPPatch DPSmoothCommandBarFade;

static char DPAnimatedKey;
static char DPPendingFadeKey;

static void DPAnimatePanelIn(NSView *panel) {
    if (!panel) return;
    panel.wantsLayer = YES;
    CALayer *layer = panel.layer;
    CGFloat w = NSWidth(panel.bounds), h = NSHeight(panel.bounds);
    if (!layer || w <= 0 || h <= 0) return;

    CATransform3D start = CATransform3DIdentity;
    start = CATransform3DTranslate(start, w * 0.5, h * 0.5 + 4.0, 0);
    start = CATransform3DScale(start, 0.975, 0.975, 1.0);
    start = CATransform3DTranslate(start, -w * 0.5, -h * 0.5, 0);

    CABasicAnimation *anim = [CABasicAnimation animationWithKeyPath:@"transform"];
    anim.fromValue = [NSValue valueWithCATransform3D:start];
    anim.toValue = [NSValue valueWithCATransform3D:CATransform3DIdentity];
    anim.duration = 0.18;
    anim.timingFunction = [CAMediaTimingFunction functionWithControlPoints:0.16f :1.0f :0.3f :1.0f];
    anim.removedOnCompletion = YES;
    [layer addAnimation:anim forKey:@"DPSmoothCommandBarFadeTransform"];
}

static void DPOverlay_setShade(NSView *self, SEL _cmd, NSView *shade) {
    DPCallOriginal(DPOverlay_setShade, self, shade);
    if (shade && DPGet(self, &DPPendingFadeKey)) {
        shade.alphaValue = 0.0;
    }
}

static void DPOverlay_setWindowBlur(NSView *self, SEL _cmd, NSView *windowBlur) {
    DPCallOriginal(DPOverlay_setWindowBlur, self, windowBlur);
    if (windowBlur && DPGet(self, &DPPendingFadeKey)) {
        windowBlur.alphaValue = 0.0;
    }
}

static void DPOverlay_viewDidMoveToWindow(NSView *self, SEL _cmd) {
    DPCallOriginal(DPOverlay_viewDidMoveToWindow, self);
    if (!self.window) {
        DPSet(self, &DPAnimatedKey, nil);
        DPSet(self, &DPPendingFadeKey, nil);
        return;
    }
    if (!DPSmoothCommandBarFade.on || self.hidden || DPGet(self, &DPAnimatedKey)) return;

    DPSet(self, &DPAnimatedKey, @YES);
    DPSet(self, &DPPendingFadeKey, @YES);
    self.alphaValue = 0.0;

    NSView *initialShade = DPValueForKey(self, @"shade");
    NSView *initialBlur = DPValueForKey(self, @"windowBlur");
    if (initialShade) initialShade.alphaValue = 0.0;
    if (initialBlur) initialBlur.alphaValue = 0.0;

    __weak NSView *weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        NSView *overlay = weakSelf;
        if (!overlay) return;
        DPSet(overlay, &DPPendingFadeKey, nil);
        NSView *shade = DPValueForKey(overlay, @"shade");
        NSView *windowBlur = DPValueForKey(overlay, @"windowBlur");
        NSView *panel = DPValueForKey(overlay, @"panel");
        if (!overlay.window || overlay.hidden) {
            overlay.alphaValue = 1.0;
            if (shade) shade.alphaValue = 1.0;
            if (windowBlur) windowBlur.alphaValue = 1.0;
            return;
        }
        [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
            context.duration = 0.18;
            context.timingFunction = [CAMediaTimingFunction functionWithControlPoints:0.16f :1.0f :0.3f :1.0f];
            overlay.animator.alphaValue = 1.0;
            if (shade) shade.animator.alphaValue = 1.0;
            if (windowBlur) windowBlur.animator.alphaValue = 1.0;
        }];
        DPAnimatePanelIn(panel);
    });
}

static void DPInstallSmoothCommandBarFade(void) {
    DPHook("DPCommandBarOverlay", @selector(viewDidMoveToWindow), (IMP)DPOverlay_viewDidMoveToWindow);
    DPHook("DPCommandBarOverlay", @selector(setShade:), (IMP)DPOverlay_setShade);
    DPHook("DPCommandBarOverlay", @selector(setWindowBlur:), (IMP)DPOverlay_setWindowBlur);
}

DP_PATCH(DPSmoothCommandBarFade) {
    .key = @"smoothCommandBarFade",
    .defaultOn = YES,
    .requires = @"commandBar",
    .order = 94,
    .section = @"Command Bar",
    .title = @"Smooth Command Bar Fade",
    .detail = @"Fade and gently scale in the floating command bar and backdrop when pressing ⌘T.",
    .symbol = @"sparkles.rectangle.stack eye",
    .tint = @"systemOrangeColor",
    .classes = DPClasses("DPCommandBarOverlay"),
    .install = DPInstallSmoothCommandBarFade,
};
