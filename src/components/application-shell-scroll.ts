/**
 * The element that scrolls in an `ApplicationShell`. The document does not scroll.
 *
 * Pass this as `element` to `@scrollRestoration` from ember-primitives.
 */
export function applicationShellScrollElement(): Element | null {
  return (
    document
      .querySelector(".nvp__application-shell__content")
      ?.closest(".mobile-menu-wrapper__content") ?? null
  );
}
