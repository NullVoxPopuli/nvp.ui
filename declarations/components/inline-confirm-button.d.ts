import "./variables.css";
import "./focus.css";
import "./-private/kbd-hints.css";
import "./inline-confirm-button.css";
import Component from "@glimmer/component";
import type { Signature as ButtonSignature } from './button';
import type Owner from "@ember/owner";
export interface Signature {
    /**
     * The first-state `<button>`, provided by `<Button>`.
     */
    Element: ButtonSignature["Element"];
    Args: {
        /**
         * Runs when the user clicks the confirm button.
         *
         * If it returns a promise, both buttons are disabled
         * and `@pendingLabel` shows until the promise settles.
         *
         * After success, `@successLabel` shows for a moment,
         * then the first state comes back.
         * A rejected promise brings back the first state at once:
         * handle the error in `@onConfirm`.
         */
        onConfirm: () => unknown;
        /**
         * The accessible name of the first-state button.
         *
         * Use it when the button shows only an icon.
         */
        label?: string;
        /**
         * The text of the confirm button. Default: "Confirm".
         */
        confirmLabel?: string;
        /**
         * The text of the cancel button. Default: "Cancel".
         */
        cancelLabel?: string;
        /**
         * The text that replaces "confirm:" in the tab above the confirm step
         * while `@onConfirm` runs. Default: "Working…".
         *
         * Screen readers announce it.
         */
        pendingLabel?: string;
        /**
         * The text that replaces "confirm:" in the tab after `@onConfirm` succeeds.
         * Default: "Done".
         *
         * Screen readers announce it.
         */
        successLabel?: string;
        /**
         * Milliseconds before the confirm step goes back to the first state.
         * Default: 5000.
         *
         * The time stops while the focus or the pointer is in the confirm step.
         */
        timeout?: number;
        /**
         * Which edge of the first-state button the confirm step lines up with.
         * Default: "end".
         *
         * The confirm step unfolds away from this edge,
         * over the content next to it, so nothing next to it moves.
         * If there is no room on that side, it unfolds the other way.
         */
        align?: "start" | "end";
        /**
         * What colors to make the first-state button.
         */
        variant?: ButtonSignature["Args"]["variant"];
        /**
         * What colors to make the confirm button. Default: "danger".
         */
        confirmVariant?: ButtonSignature["Args"]["variant"];
        /**
         * Why the first-state button is disabled.
         * See `Button`.
         */
        disabled?: ButtonSignature["Args"]["disabled"];
        /**
         * A short hint on hover and on keyboard focus of the first-state button.
         */
        tooltip?: ButtonSignature["Args"]["tooltip"];
    };
    Blocks: {
        /**
         * The content of the first-state button: text, an icon, or both.
         */
        default: [];
    };
}
interface SlidePart {
    element: HTMLElement;
    /**
     * Under the copy.
     */
    closed: Keyframe;
    open: Keyframe;
    animation?: Animation;
}
export declare class InlineConfirmButton extends Component<Signature> {
    confirming: boolean;
    /**
     * The confirm step slides back under the copy, and then goes away.
     */
    closing: boolean;
    request: Promise<unknown> | undefined;
    nudged: boolean;
    trigger: HTMLButtonElement | undefined;
    /**
     * Anchor names are global, so each instance needs its own.
     */
    anchor: string;
    /**
     * The keyboard focus stays in the confirm step until the user answers.
     * The rest of the page stays readable for screen readers.
     */
    trap: string;
    group: HTMLElement | undefined;
    timer: ReturnType<typeof setTimeout> | undefined;
    /**
     * Separate from the timeout, so the pointer or the focus
     * in the confirm step does not stop it.
     */
    successTimer: ReturnType<typeof setTimeout> | undefined;
    nudgeTimer: ReturnType<typeof setTimeout> | undefined;
    pointerInside: boolean;
    returnFocus: boolean;
    slide: SlidePart[];
    closeToken: unknown;
    constructor(owner: Owner, args: Signature["Args"]);
    get isOpen(): boolean;
    get isPending(): boolean;
    get succeeded(): boolean;
    get status(): string;
    /**
     * The confirm button does nothing while the request runs,
     * and after it succeeds.
     */
    get locked(): boolean;
    get confirmLabel(): string;
    get cancelLabel(): string;
    get confirmVariant(): "default" | "danger" | "primary" | "secondary" | "bare";
    get align(): "start" | "end";
    startTimer: () => void;
    stopTimer: () => void;
    stopTimers: () => void;
    /**
     * The focus goes back to the first-state button only if it was in the confirm step.
     *
     * After a timeout the focus is somewhere else, and it stays there.
     */
    leave: () => void;
    /**
     * Slides the confirm step the other way, from where it is now.
     */
    turnSlide(open: boolean): void;
    watchSlide(): void;
    /**
     * A turn cancels the animations, so only the current one ends the slide.
     */
    slideEnded: (animation: Animation) => void;
    endClose(): void;
    ask: () => void;
    cancel: () => void;
    /**
     * A press outside the confirm step cancels it, like a click outside a menu.
     * The press goes on to its target, and the focus goes there too,
     * not back to the first-state button.
     */
    handlePointerDownOutside: (event: PointerEvent) => void;
    confirm: () => void;
    /**
     * The copy is inert, so a click on it lands on the confirm step.
     * The user likely tried to click the first-state button again.
     */
    handleClick: (event: MouseEvent) => void;
    handleKeydown: (event: KeyboardEvent) => void;
    handlePointerEnter: () => void;
    handlePointerLeave: () => void;
    handleFocusOut: (event: FocusEvent) => void;
    resume: () => void;
    /**
     * The confirm step is inert while it slides back, so the focus moves at once:
     * to the first-state button, or to the cancel button when the step opens again.
     */
    registerTrigger: import("ember-modifier").FunctionBasedModifier<{
        Args: {
            Positional: [boolean];
            Named: import("ember-modifier/-private/signature").EmptyObject;
        };
        Element: HTMLButtonElement;
    }>;
    /**
     * The cancel button takes the focus, not the confirm button.
     *
     * A second press of Enter or Space, or a quick double click,
     * then does nothing destructive.
     *
     * When the confirm step goes away, Glimmer has already shown the first-state button,
     * so it can take the focus back.
     *
     * The side is set here, not in the template,
     * because it depends on the room around the button.
     */
    registerGroup: import("ember-modifier").FunctionBasedModifier<{
        Args: {
            Positional: unknown[];
            Named: import("ember-modifier/-private/signature").EmptyObject;
        };
        Element: HTMLElement;
    }>;
}
export {};
//# sourceMappingURL=inline-confirm-button.d.ts.map