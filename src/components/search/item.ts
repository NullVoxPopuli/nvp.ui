/**
 * A result. `@onSelect` receives the same object, so it can have extra properties.
 */
export interface SearchItem {
  /**
   * The main text.
   */
  label: string;

  /**
   * A smaller line under the label.
   */
  description?: string;

  /**
   * Makes the result a link to this URL.
   */
  href?: string;
}
