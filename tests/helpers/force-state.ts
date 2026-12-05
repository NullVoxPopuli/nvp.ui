/**
 * Only the browser can put an element in `:hover`, `:active`, or `:focus-visible`.
 * To test the styles of those states, every stylesheet is copied with
 * each of those pseudo-classes changed to an attribute that a test can set.
 * The originals are disabled while the copy is in place.
 *
 * `(hover: hover)` changes to `all`, because the test browser can be
 * headless, and so have no pointer that can hover.
 *
 * Transitions are off in the copy, so that computed colors are the end colors.
 */
const STATES = {
  hover: "data-force-hover",
  active: "data-force-active",
  "focus-visible": "data-force-focus-visible",
} as const;

export type ForcedState = keyof typeof STATES;

export function forceState(element: Element, state: ForcedState) {
  element.setAttribute(STATES[state], "");
}

function rewrite(css: string) {
  return css
    .replace(/\(hover:\s*hover\)/g, "all")
    .replace(
      /:(hover|active|focus-visible)(?![\w-])/g,
      (_, state: ForcedState) => `[${STATES[state]}]`,
    );
}

export function setupForcedStates(hooks: NestedHooks) {
  let copy: HTMLStyleElement | undefined;
  let originals: CSSStyleSheet[] = [];

  hooks.before(function () {
    let css = "";

    originals = Array.from(document.styleSheets).filter((sheet) => !sheet.disabled);

    for (const sheet of originals) {
      for (const rule of Array.from(sheet.cssRules)) {
        css += rewrite(rule.cssText) + "\n";
      }
    }

    css += "*, *::before, *::after { transition: none !important; }\n";

    copy = document.createElement("style");
    copy.textContent = css;
    document.head.append(copy);

    for (const sheet of originals) {
      sheet.disabled = true;
    }
  });

  hooks.after(function () {
    for (const sheet of originals) {
      sheet.disabled = false;
    }

    copy?.remove();
    originals = [];
  });
}
