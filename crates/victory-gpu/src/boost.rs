//! Optional display assists. Measured runs leave both off.
//!
//! `F7` cycles Native → framegen → DLSS request → both → Native.
//! `VICTORY_FRAMEGEN=1` and `VICTORY_DLSS=1` do the same at startup.
//! Native fps counts one title present. A generated frame is logged apart
//! and is not a 30 fps result.
//!
//! Framegen repeats the image already presented. It is not NVIDIA Multi
//! Frame Generation. DLSS is a request only: the NGX runtime is not linked
//! in this tree, so selecting it does not scale, sharpen, or replace pixels.

use std::sync::atomic::{AtomicBool, AtomicU64, AtomicU8, Ordering};

/// Native. The default.
pub(crate) const OFF: u8 = 0;
/// Show the native image a second time.
pub(crate) const FRAMEGEN: u8 = 1;
/// Ask for DLSS. No NGX call exists here, so the image stays native.
pub(crate) const DLSS: u8 = 2;
/// Framegen plus the same DLSS request.
pub(crate) const BOTH: u8 = 3;

static MODE: AtomicU8 = AtomicU8::new(OFF);
static GENERATED: AtomicU64 = AtomicU64::new(0);
static KEY_HELD: AtomicBool = AtomicBool::new(false);
static DLSS_WARNED: AtomicBool = AtomicBool::new(false);

/// `VICTORY_FRAMEGEN=1` / `VICTORY_DLSS=1` at process start. Anything else is off.
pub(crate) fn boot() {
    let mode = from_flags(flag("VICTORY_FRAMEGEN"), flag("VICTORY_DLSS"));
    MODE.store(mode, Ordering::Relaxed);
    if mode != OFF {
        tracing::warn!(
            mode = name(mode),
            "display assist on; native fps ignores generated frames"
        );
    }
}

/// True when the title's present should be shown again.
pub(crate) fn framegen() -> bool {
    matches!(MODE.load(Ordering::Relaxed), FRAMEGEN | BOTH)
}

/// True when DLSS was requested. The image is still the native one.
pub(crate) fn dlss() -> bool {
    matches!(MODE.load(Ordering::Relaxed), DLSS | BOTH)
}

pub(crate) fn mode_name() -> &'static str {
    name(MODE.load(Ordering::Relaxed))
}

pub(crate) fn generated() -> u64 {
    GENERATED.load(Ordering::Relaxed)
}

pub(crate) fn note_generated() {
    GENERATED.fetch_add(1, Ordering::Relaxed);
}

/// One warning per process. Selecting DLSS does not change pixels.
pub(crate) fn note_dlss() {
    if !dlss() || DLSS_WARNED.swap(true, Ordering::Relaxed) {
        return;
    }
    tracing::warn!(
        "DLSS requested (VICTORY_DLSS or F7); NGX is not linked, so the image stays native. Not a measured fps path."
    );
}

/// Edge-triggered F7. Held key does not cycle every present.
#[cfg(windows)]
pub(crate) fn poll_menu() {
    use std::sync::Once;
    use windows_sys::Win32::UI::Input::KeyboardAndMouse::{GetAsyncKeyState, VK_F7};
    static BOOT: Once = Once::new();
    BOOT.call_once(boot);
    // SAFETY: query of one virtual key; the sign bit is down.
    let down = unsafe { GetAsyncKeyState(i32::from(VK_F7)) } < 0;
    let was = KEY_HELD.swap(down, Ordering::Relaxed);
    if down && !was {
        let next = cycle(MODE.load(Ordering::Relaxed));
        MODE.store(next, Ordering::Relaxed);
        DLSS_WARNED.store(false, Ordering::Relaxed);
        tracing::info!(
            mode = name(next),
            "F7 display assist (native fps unchanged; DLSS does not replace pixels)"
        );
    }
}

#[cfg(not(windows))]
pub(crate) fn poll_menu() {}

pub(crate) fn from_flags(framegen: bool, dlss: bool) -> u8 {
    match (framegen, dlss) {
        (false, false) => OFF,
        (true, false) => FRAMEGEN,
        (false, true) => DLSS,
        (true, true) => BOTH,
    }
}

pub(crate) fn cycle(mode: u8) -> u8 {
    match mode {
        OFF => FRAMEGEN,
        FRAMEGEN => DLSS,
        DLSS => BOTH,
        _ => OFF,
    }
}

fn flag(name: &str) -> bool {
    std::env::var(name).ok().is_some_and(|v| v.trim() == "1")
}

fn name(mode: u8) -> &'static str {
    match mode {
        FRAMEGEN => "framegen",
        DLSS => "dlss",
        BOTH => "framegen+dlss",
        _ => "native",
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn flags_default_off_and_combine() {
        assert_eq!(from_flags(false, false), OFF);
        assert_eq!(from_flags(true, false), FRAMEGEN);
        assert_eq!(from_flags(false, true), DLSS);
        assert_eq!(from_flags(true, true), BOTH);
    }

    #[test]
    fn menu_returns_to_native() {
        assert_eq!(cycle(OFF), FRAMEGEN);
        assert_eq!(cycle(FRAMEGEN), DLSS);
        assert_eq!(cycle(DLSS), BOTH);
        assert_eq!(cycle(BOTH), OFF);
        assert_eq!(cycle(9), OFF);
    }
}
