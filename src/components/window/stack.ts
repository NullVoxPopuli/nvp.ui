import { modifier } from "ember-modifier";

import { tileOf } from "../-private/window-tiles.ts";

/**
 * The open windows of the page, from the back to the front.
 */
const windows: HTMLElement[] = [];

/**
 * New windows start a bit lower and to the right of the one before,
 * so that a window does not hide the window under it.
 * After this many, the offset starts again from the center.
 */
const CASCADE_STEPS = 6;

function restack() {
  const front = windows.length - 1;

  windows.forEach((element, index) => {
    element.style.setProperty("--window-layer", String(index));
    element.toggleAttribute("data-active", index === front);
  });
}

function raise(element: HTMLElement) {
  if (windows.at(-1) === element) return;

  const index = windows.indexOf(element);

  if (index !== -1) windows.splice(index, 1);

  windows.push(element);
  restack();
}

const FOCUSABLE =
  "a[href], button:not(:disabled), input:not(:disabled), select:not(:disabled), textarea:not(:disabled), [tabindex]:not([tabindex='-1'])";

/**
 * A field with `autofocus` first, then the first control in the body, then any control.
 */
function focusInto(element: HTMLElement) {
  const body = element.querySelector(":scope > .nvp__window__body");
  const control =
    element.querySelector<HTMLElement>("[autofocus]") ??
    body?.querySelector<HTMLElement>(FOCUSABLE) ??
    element.querySelector<HTMLElement>(FOCUSABLE);

  control?.focus();
}

function isFocusable(element: Element | null): element is HTMLElement {
  return element instanceof HTMLElement && element.isConnected && element !== document.body;
}

/**
 * Shows a floating window, a `<dialog>`, without a backdrop.
 * A tiled window is a `<section>` in the page, and it does not take the focus when it renders.
 * The window that last got the focus or a pointer press is in front.
 *
 * When the window goes away with the focus in it,
 * the focus goes back to where it was before the window opened.
 */
export const windowStack = modifier(
  (element: HTMLElement, [onEscape]: [(() => void) | undefined]) => {
    const previous = document.activeElement;

    element.style.setProperty("--window-cascade", String(windows.length % CASCADE_STEPS));
    raise(element);

    /**
     * `show()`, not `showModal()`: the page behind stays usable.
     * It also moves the focus into the window.
     */
    if (element instanceof HTMLDialogElement) {
      element.show();
    } else if (tileOf(element)?.host.rendered) {
      /**
       * The container puts the slot of a new window in its tile after this runs.
       */
      queueMicrotask(() => {
        if (element.isConnected) focusInto(element);
      });
    }

    let lastFocused: HTMLElement | undefined;

    const focusIn = (event: FocusEvent) => {
      if (event.target instanceof HTMLElement) lastFocused = event.target;

      raise(element);
    };

    /**
     * A press on the title bar does not move the focus by itself.
     * The focus must follow the press, so that Escape closes the front window.
     * It goes back to where it was in this window, or to the first control.
     */
    const press = (event: PointerEvent) => {
      raise(element);

      const target = event.target instanceof Element ? event.target : null;

      if (element.contains(document.activeElement) || target?.closest(FOCUSABLE)) return;

      const next =
        lastFocused && element.contains(lastFocused)
          ? lastFocused
          : element.querySelector<HTMLElement>(FOCUSABLE);

      next?.focus({ preventScroll: true });
    };

    const keydown = (event: KeyboardEvent) => {
      if (event.key !== "Escape" || !onEscape) return;

      event.preventDefault();
      onEscape();
    };

    element.addEventListener("pointerdown", press, { capture: true });
    element.addEventListener("focusin", focusIn);
    element.addEventListener("keydown", keydown);

    return () => {
      element.removeEventListener("pointerdown", press, { capture: true });
      element.removeEventListener("focusin", focusIn);
      element.removeEventListener("keydown", keydown);

      const index = windows.indexOf(element);

      if (index !== -1) windows.splice(index, 1);

      restack();

      const active = document.activeElement;
      const hadFocus = !isFocusable(active) || element.contains(active);

      if (!hadFocus) return;

      if (isFocusable(previous)) {
        previous.focus();
      } else {
        windows.at(-1)?.querySelector<HTMLElement>(FOCUSABLE)?.focus();
      }
    };
  },
);
