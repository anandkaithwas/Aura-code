---
paths:
  - "app/src/main/java/ai/antigem/ui/**/*.kt"
  - "app/src/main/java/ai/antigem/theme/**/*.kt"
  - "app/src/main/res/**/*.xml"
---

# Aura-Code screens

## This app's design system

- Colours come from `AppColors` (`theme/ThemeManager.kt`) or `MaterialTheme.colorScheme`, so every built-in and user-made
  theme works. Never write a hex colour in a screen.
- Pages can have a wallpaper. Use the helpers in `theme/ThemeExtras.kt` (`chatPartBackground()`, `pageWallpaper()`).
- All text goes through `L`, never a fixed string.
- A new row on a Settings page is tagged for settings search, as `AGENTS.md` describes.
- Most screens are AntiGem's and are merged every day. Don't restyle them as a side effect. Put Aura-Code's own UI in new
  files and keep the hook in the existing file to a line or two.
- This is a work tool: dense, fast and readable beats decorative.

## Structure

- Screens show state and send events. Business logic, storage and network stay out of composables.
- Pass state down and events up. Keep screen state in one immutable class where the screen already works that way.
- Reuse an existing component before writing a new one. Move a pattern into a shared component at its second use.
- Add no UI library without asking.

## Every screen

- Handles loading, empty, error and success. An error says what happened and what to do next.
- Works in every theme the app has, at 320 dp width, and with 1.5x text. Nothing is cut off, overlaps or sits under the
  system bars or the keyboard.
- Touch targets are at least 48 dp. Icons that act have a content description; decorative ones have `null`.
- Text contrast is at least 4.5:1. Colour is never the only sign of a state.
- Long lists use lazy layouts with stable keys.

## Look and motion

- Material 3 is the base, not the finished look. Stay inside this app's own identity.
- Motion explains a change (what opened, what moved). Keep it short, interruptible, and respect reduced motion.

## Before saying it is done

Look at the screen itself, as a preview, render or screenshot, in each theme. If you couldn't see it, say so.
