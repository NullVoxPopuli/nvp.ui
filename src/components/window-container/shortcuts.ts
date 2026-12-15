import { trackedObject } from "@ember/reactive/collections";

import { modifier } from "ember-modifier";

import type { Direction, WindowTile } from "./tile-tree.ts";

/**
 * By the place of the key, as on a QWERTY keyboard,
 * so the keys keep their shape on each layout.
 */
export const DIRECTION_KEYS: readonly { code: string; direction: Direction }[] = [
  { code: "KeyI", direction: "up" },
  { code: "KeyJ", direction: "left" },
  { code: "KeyK", direction: "down" },
  { code: "KeyL", direction: "right" },
];

const QWERTY: Record<string, string> = { KeyI: "I", KeyJ: "J", KeyK: "K", KeyL: "L" };

const STORAGE_KEY = "nvp.ui/keyboard-layout";

/**
 * The letter on each direction key, for the layout of the user.
 */
const letters = trackedObject<Record<string, string>>({ ...QWERTY });

export const letterOf = (code: string) => letters[code] ?? code;

/**
 * On a Mac, ⌘ can type the QWERTY letter, as in the "Dvorak - QWERTY ⌘" layout.
 */
const isMac = () => /Mac|iPhone|iPad/.test(navigator.platform);

interface LayoutMap {
  get(code: string): string | undefined;
}

/**
 * Not in the TypeScript DOM types. Only Chromium has it.
 */
interface WithKeyboard {
  keyboard?: { getLayoutMap?: () => Promise<LayoutMap> };
}

function load(): Record<string, string> | undefined {
  try {
    const saved: unknown = JSON.parse(localStorage.getItem(STORAGE_KEY) ?? "null");

    return typeof saved === "object" && saved !== null
      ? (saved as Record<string, string>)
      : undefined;
  } catch {
    return undefined;
  }
}

function store() {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify({ ...letters }));
  } catch {
    /**
     * Storage can be blocked, as in a private window. The letters are learned again.
     */
  }
}

/**
 * While it is on the page, learns the letters of the direction keys.
 * A key press is the truth. Some browsers report QWERTY in the layout map
 * for other layouts, so the map counts only until the first key press.
 * The letters stay in `localStorage` for the next visit.
 */
export const learnLayout = modifier(() => {
  const learned = load();
  let pressed = learned !== undefined;

  Object.assign(letters, QWERTY, learned);

  (navigator as WithKeyboard).keyboard?.getLayoutMap?.().then(
    (layout) => {
      if (pressed) return;

      for (const { code } of DIRECTION_KEYS) {
        const key = layout.get(code);

        if (key) letters[code] = key.toUpperCase();
      }
    },
    () => {},
  );

  const learn = (event: KeyboardEvent) => {
    if (!(event.code in letters) || event.key.length !== 1) return;
    if (event.ctrlKey || event.altKey || (isMac() && event.metaKey)) return;

    pressed = true;
    letters[event.code] = event.key.toUpperCase();
    store();
  };

  window.addEventListener("keydown", learn, { capture: true });

  return () => window.removeEventListener("keydown", learn, { capture: true });
});

/**
 * Keyboard shortcuts for a window in a `WindowContainer`,
 * with the focus in the window:
 *
 * - Super (⌘ on a Mac) and a direction key moves the focus to the next window.
 * - Super, Shift, and a direction key moves the window.
 * - Super and R turns the split of the window.
 *
 * The direction keys are in the places of I, J, K, and L on a QWERTY keyboard.
 * R goes by its letter.
 */
export const windowShortcuts = modifier<{
  Element: HTMLElement;
  Args: { Positional: [tile: WindowTile] };
}>((element, [tile]) => {
  const press = (event: KeyboardEvent) => {
    if (!event.metaKey || event.ctrlKey || event.altKey) return;

    const found = DIRECTION_KEYS.find((each) => each.code === event.code);

    if (found && event.shiftKey) tile.move(found.direction);
    else if (found) tile.focus(found.direction);
    else if (!event.shiftKey && event.key.toLowerCase() === "r") tile.rotate();
    else return;

    /**
     * ⌘R reloads the page, and an app can listen for ⌘K on the document.
     */
    event.preventDefault();
    event.stopPropagation();
  };

  element.addEventListener("keydown", press);

  return () => element.removeEventListener("keydown", press);
});
