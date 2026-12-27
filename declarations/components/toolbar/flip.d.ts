/**
 * The change between the icons and the menu of labels, with FLIP:
 *
 * - First: `measure` reads where each part is on the screen, before the change.
 * - Last: the toolbar renders its new layout.
 * - Invert and Play: `play` moves each part back to where it was, and animates it to its new place.
 *
 * A second tap during the change measures the parts where they are at that moment,
 * so the way back starts from there, with no jump.
 */
/**
 * In the pixels of the screen.
 * `play` divides only the differences by the scale of the toolbar,
 * because the scale is not exact.
 */
interface Place {
    /**
     * The edge of the icon side: right, or left in a right-to-left page.
     */
    end: number;
    top: number;
}
interface ControlState extends Place {
    /**
     * How much of the control shows, from its icon side.
     * The clip of the control hides the rest.
     */
    shown: number;
}
interface LabelState extends Place {
    opacity: number;
}
interface BackgroundState {
    left: number;
    top: number;
    width: number;
    height: number;
    opacity: number;
}
export interface Snapshot {
    controls: Map<HTMLElement, ControlState>;
    labels: Map<HTMLElement, LabelState>;
    background: BackgroundState | undefined;
    /**
     * How long the change that this snapshot stops was running, in ms.
     */
    elapsed: number;
}
export declare function measure(toolbar: HTMLElement): Snapshot;
/**
 * Call it after the toolbar rendered its new layout, before the next frame.
 */
export declare function play(toolbar: HTMLElement, first: Snapshot, labelsShown: boolean): void;
export {};
//# sourceMappingURL=flip.d.ts.map