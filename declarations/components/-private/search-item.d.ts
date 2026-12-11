/**
 * One result in the list.
 *
 * Extra properties stay on the object, and `@onSelect` gets the same object back.
 */
export interface SearchItem {
    /**
     * The main text of the result.
     */
    label: string;
    /**
     * A second, smaller line under the label.
     */
    description?: string;
    /**
     * Makes the result a link.
     * Enter, or a click, goes to this URL.
     */
    href?: string;
}
//# sourceMappingURL=search-item.d.ts.map