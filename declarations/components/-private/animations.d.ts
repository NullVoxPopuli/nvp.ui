/**
 * Shared steps of the FLIP animations: measure, change the layout, and animate from the old place.
 *
 * A new animation is pending until the next frame, but it shows its first keyframe in that frame.
 * So the animations do not set `startTime`, which would skip the first frame.
 */
export declare function reducedMotion(): boolean;
/**
 * The `--duration-scale` of the element, which multiplies every duration.
 */
export declare function durationScale(element: HTMLElement): number;
/**
 * The box of an element can be scaled, as in a test.
 * `getBoundingClientRect` is in the pixels of the screen,
 * and an animation is in the pixels of the element.
 */
export declare function scaleOf(element: HTMLElement): number;
//# sourceMappingURL=animations.d.ts.map