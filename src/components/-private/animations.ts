/**
 * Shared steps of the FLIP animations: measure, change the layout, and animate from the old place.
 *
 * A new animation is pending until the next frame, but it shows its first keyframe in that frame.
 * So the animations do not set `startTime`, which would skip the first frame.
 */

export function reducedMotion() {
  return matchMedia("(prefers-reduced-motion: reduce)").matches;
}

/**
 * The box of an element can be scaled, as in a test.
 * `getBoundingClientRect` is in the pixels of the screen,
 * and an animation is in the pixels of the element.
 */
export function scaleOf(element: HTMLElement) {
  return element.getBoundingClientRect().width / element.offsetWidth || 1;
}
