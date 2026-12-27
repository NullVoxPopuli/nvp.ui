/**
 * The element that scrolls the page inside an `ApplicationShell`.
 *
 * The content pane scrolls, not the document,
 * so that the header and the sidebar can stick.
 * Pass this to `@scrollRestoration` from ember-primitives as `element`.
 */
export function applicationShellScrollElement(): Element | null {
  return (
    document
      .querySelector(".nvp__application-shell__content")
      ?.closest(".mobile-menu-wrapper__content") ?? null
  );
}
