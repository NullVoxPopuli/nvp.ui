import "../variables.css";
import "../focus.css";
import "./styles.css";
import Component from "@glimmer/component";
import type { FileTreeEntry, TreeNode } from "./entries.ts";
export interface Signature {
    /**
     * The `<nav>` around the tree.
     */
    Element: HTMLElement;
    Args: {
        /**
         * The files, as paths or as `FileTreeInfo` objects.
         * A `/` in a path makes a folder:
         * `src/app.js` shows the file `app.js` in the folder `src`.
         */
        files: readonly FileTreeEntry[];
        /**
         * The accessible name of the tree, and the text above it.
         * Default: "Files".
         */
        label?: string;
        /**
         * The path of the open file. It shows as the current file.
         */
        current?: string;
        /**
         * Called with the path of the file that the user clicked.
         */
        onOpen?: (path: string) => void;
        /**
         * Shows the "New file" button.
         *
         * Called with the name that the user typed.
         * Return a problem, such as "That name is taken", to keep the name field open
         * and show the problem. Return nothing when the file was added.
         */
        onAdd?: (path: string) => string | undefined;
        /**
         * Shows a rename button on each file. A double click on a file also renames it.
         *
         * Return a problem to keep the name field open and show the problem.
         */
        onRename?: (from: string, to: string) => string | undefined;
        /**
         * Shows a delete button on each file. The user confirms first.
         */
        onRemove?: (path: string) => unknown;
        /**
         * Shows the "Import files" button, and takes files dropped on the tree.
         *
         * Return a problem, such as "app.js is already in the project", to show it.
         */
        onImport?: (files: File[]) => string | undefined | Promise<string | undefined>;
        /**
         * The text in the name field when the user adds a file.
         * Default: an empty field.
         */
        newFileName?: string;
    };
    Blocks: {
        /**
         * Shows after the name of each file, for example a tag such as "entry".
         */
        badge: [path: string];
        /**
         * Shows below the tree, for example a hint about how to add files.
         */
        footer: [];
    };
}
/**
 * A list of the files of a project, with folders.
 * Each `@on…` argument adds the action that goes with it.
 */
export declare class FileTree extends Component<Signature> {
    isAdding: boolean;
    renaming: string | undefined;
    importProblem: string | undefined;
    isDropTarget: boolean;
    collapsed: Set<string>;
    nav: HTMLElement | undefined;
    registerNav: import("ember-modifier").FunctionBasedModifier<{
        Args: {
            Positional: unknown[];
            Named: import("ember-modifier/-private/signature").EmptyObject;
        };
        Element: HTMLElement;
    }>;
    /**
     * The render removes the focused name field or row, and the focus falls to the page.
     * After the render, the focus goes to the element that `find` returns,
     * unless the user already moved the focus somewhere else.
     */
    focusAfterRender(wait: unknown, find: () => HTMLElement | null | undefined): void;
    rowButton(path: string): HTMLElement | null | undefined;
    get label(): string;
    get files(): import("./entries.ts").FileTreeInfo[];
    get pinned(): string[];
    get tree(): TreeNode[];
    isCurrent: (path: string) => boolean;
    isRenaming: (path: string) => boolean;
    isCollapsed: (path: string) => boolean;
    toggle: (path: string) => void;
    /**
     * Left and Right on a row follow the APG tree view:
     * Right opens a folder and Left closes it.
     * Left on a file or on a closed folder goes to the folder above it.
     * Tabster finds no button to the side of these rows, so it does not move the focus.
     */
    handleRowKey: (event: KeyboardEvent) => void;
    open: (path: string) => void;
    startAdding: () => void;
    /**
     * The name field fires blur when it leaves the page after a save,
     * so this does not write when the field is already closed.
     */
    stopAdding: () => void;
    escapeAdding: () => void;
    add: (name: string) => string | undefined;
    startRenaming: (path: string, pinned?: boolean) => void;
    stopRenaming: () => void;
    escapeRenaming: () => void;
    renameTo: (to: string) => string | undefined;
    /**
     * The focus goes to the next row, or else to the row before.
     * They are found before the delete, while the row is still on the page.
     */
    remove: (path: string) => unknown;
    importFiles: (files: File[]) => Promise<void>;
    handleImport: (event: Event) => Promise<void>;
    handleDragOver: (event: DragEvent) => void;
    handleDragLeave: (event: DragEvent) => void;
    handleDrop: (event: DragEvent) => Promise<void>;
}
//# sourceMappingURL=component.d.ts.map