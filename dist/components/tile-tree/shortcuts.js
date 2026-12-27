import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';

/**
 * By the place of the key, as on a QWERTY keyboard,
 * so the keys keep their shape on each layout.
 */
const DIRECTION_KEYS = [{
  code: "KeyI",
  direction: "up"
}, {
  code: "KeyJ",
  direction: "left"
}, {
  code: "KeyK",
  direction: "down"
}, {
  code: "KeyL",
  direction: "right"
}];
const STORAGE_KEY = "nvp.ui/keyboard-layout";
const LETTER_KEY = /^Key[A-Z]$/;

/**
 * The letter on each letter key, for the layout of the user.
 * A key that is not here has its QWERTY letter.
 */
const letters = trackedObject({});
const letterOf = code => letters[code] ?? (LETTER_KEY.test(code) ? code.slice(3) : code);

/**
 * On a Mac, Option changes the character that a key types, such as ® for R,
 * and ⌘ can type the QWERTY letter, as in the "Dvorak - QWERTY ⌘" layout.
 */
const isMac = () => /Mac|iPhone|iPad/.test(navigator.platform);

/**
 * Not in the TypeScript DOM types. Only Chromium has it.
 */

function load() {
  try {
    const saved = JSON.parse(localStorage.getItem(STORAGE_KEY) ?? "null");
    return typeof saved === "object" && saved !== null ? saved : undefined;
  } catch {
    return undefined;
  }
}
function store() {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify({
      ...letters
    }));
  } catch {
    /**
     * Storage can be blocked, as in a private window. The letters are learned again.
     */
  }
}

/**
 * While it is on the page, learns the letters of the letter keys.
 * A key press is the truth. Some browsers report QWERTY in the layout map
 * for other layouts, so the map counts only until the first key press.
 * The letters stay in `localStorage` for the next visit.
 */
const learnLayout = modifier(() => {
  const learned = load();
  let pressed = learned !== undefined;

  /**
   * Writes each key and reads none, because this runs in a render.
   */
  for (const letter of "ABCDEFGHIJKLMNOPQRSTUVWXYZ") {
    const code = `Key${letter}`;
    letters[code] = learned?.[code] ?? letter;
  }
  navigator.keyboard?.getLayoutMap?.().then(layout => {
    if (pressed) return;
    layout.forEach((key, code) => {
      if (LETTER_KEY.test(code)) letters[code] = key.toUpperCase();
    });
  }, () => {});
  const learn = event => {
    if (!LETTER_KEY.test(event.code) || event.key.length !== 1) return;
    if (event.ctrlKey || event.altKey || isMac() && event.metaKey) return;
    pressed = true;
    letters[event.code] = event.key.toUpperCase();
    store();
  };
  window.addEventListener("keydown", learn, {
    capture: true
  });
  return () => window.removeEventListener("keydown", learn, {
    capture: true
  });
});
const letterTyped = event => isMac() ? letterOf(event.code) : event.key.toUpperCase();

/**
 * Keyboard shortcuts for a window in a `TileTree`,
 * with the focus in the window:
 *
 * - Alt (Option on a Mac) and a direction key moves the focus to the next window.
 * - Alt, Shift, and a direction key moves the window.
 * - Alt and R turns the split of the window.
 *
 * Alt, and not Super, because operating systems use Super to move their own windows.
 * The direction keys are in the places of I, J, K, and L on a QWERTY keyboard.
 * R goes by its letter. On a Mac, that is the letter that `WindowShortcutHints`
 * learned for the key, because Option changes the character that the key types.
 */
const windowShortcuts = modifier((element, [tile]) => {
  const press = event => {
    /**
     * AltGr on Windows is Ctrl and Alt, and types a character.
     */
    if (!event.altKey || event.ctrlKey || event.metaKey) return;
    const found = DIRECTION_KEYS.find(each => each.code === event.code);
    if (found && event.shiftKey) tile.move(found.direction);else if (found) tile.focus(found.direction);else if (!event.shiftKey && letterTyped(event) === "R") tile.rotate();else return;

    /**
     * Option on a Mac types a character, Alt can open a browser menu,
     * and the app can have its own listeners on the document.
     */
    event.preventDefault();
    event.stopPropagation();
  };
  element.addEventListener("keydown", press);
  return () => element.removeEventListener("keydown", press);
});

export { DIRECTION_KEYS, learnLayout, letterOf, windowShortcuts };
//# sourceMappingURL=shortcuts.js.map
