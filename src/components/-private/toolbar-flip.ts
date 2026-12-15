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

const DURATION = 240;

/**
 * The way back takes as long as the way there took, but not less than this.
 */
const SHORTEST = 80;

/**
 * Starts slowly, so a part that turns around does not change its speed at once.
 */
const EASE = "cubic-bezier(0.4, 0, 0.2, 1)";

/**
 * The labels show late, when their controls are almost in place,
 * and hide early, before their controls move away.
 */
const LATE = "cubic-bezier(0.6, 0, 1, 1)";
const EARLY = "cubic-bezier(0, 0, 0.4, 1)";

const LABEL = ".nvp__toolbar__label";

/**
 * A control can wrap its label in more elements, as a Button does.
 * The part that moves is the item of the toolbar or of its ButtonGroup.
 */
const CONTROL = ".nvp__toolbar > *, .nvp__button-group > *";
const BACKGROUND = ".nvp__toolbar__background";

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

interface Clip {
  animation: Animation;
  from: number;
  to: number;
}

interface Running {
  animations: Animation[];
  clips: Map<HTMLElement, Clip>;
}

const running = new WeakMap<HTMLElement, Running>();

/**
 * The box of the toolbar can be scaled, as in a test.
 * The animations are in the pixels of the toolbar, not of the screen.
 */
function scaleOf(toolbar: HTMLElement) {
  return toolbar.getBoundingClientRect().width / toolbar.offsetWidth || 1;
}

function isRtl(toolbar: HTMLElement) {
  return getComputedStyle(toolbar).direction === "rtl";
}

function placeOf(element: Element, rtl: boolean): Place {
  const rect = element.getBoundingClientRect();

  return { end: rtl ? rect.left : rect.right, top: rect.top };
}

function isActive(animation: Animation) {
  return animation.playState === "running" || animation.playState === "paused";
}

/**
 * The clip is on the label side only.
 * The other sides keep the focus ring.
 */
function clipFrom(hidden: number, rtl: boolean) {
  const far = "-100vmax";

  return rtl
    ? `inset(${far} ${hidden}px ${far} ${far})`
    : `inset(${far} ${far} ${far} ${hidden}px)`;
}

/**
 * The shown part of a control, also in the middle of its clip animation.
 */
function shownWidth(control: HTMLElement, width: number, now: Running | undefined) {
  const clip = now?.clips.get(control);

  if (!clip || !isActive(clip.animation)) return width;

  const progress = clip.animation.effect?.getComputedTiming().progress ?? 1;

  return clip.from + (clip.to - clip.from) * progress;
}

export function measure(toolbar: HTMLElement): Snapshot {
  const rtl = isRtl(toolbar);
  const now = running.get(toolbar);
  const snapshot: Snapshot = {
    controls: new Map(),
    labels: new Map(),
    background: undefined,
    elapsed: 0,
  };

  for (const animation of now?.animations ?? []) {
    if (!isActive(animation)) continue;

    snapshot.elapsed = Math.max(snapshot.elapsed, Number(animation.currentTime ?? 0));
  }

  for (const label of toolbar.querySelectorAll<HTMLElement>(LABEL)) {
    const control = label.closest<HTMLElement>(CONTROL);

    if (!control) continue;

    const width = control.getBoundingClientRect().width;
    const controlPlace = placeOf(control, rtl);
    const labelPlace = placeOf(label, rtl);

    snapshot.controls.set(control, {
      end: controlPlace.end,
      top: controlPlace.top,
      shown: shownWidth(control, width, now),
    });
    snapshot.labels.set(label, {
      end: labelPlace.end,
      top: labelPlace.top,
      opacity: Number(getComputedStyle(label).opacity),
    });
  }

  const background = toolbar.querySelector(BACKGROUND);

  if (background) {
    const rect = background.getBoundingClientRect();

    snapshot.background = {
      left: rect.left,
      top: rect.top,
      width: rect.width,
      height: rect.height,
      opacity: Number(getComputedStyle(background).opacity),
    };
  }

  return snapshot;
}

/**
 * Call it after the toolbar rendered its new layout, before the next frame.
 */
export function play(toolbar: HTMLElement, first: Snapshot, labelsShown: boolean) {
  for (const animation of running.get(toolbar)?.animations ?? []) animation.cancel();

  running.delete(toolbar);

  if (matchMedia("(prefers-reduced-motion: reduce)").matches) return;

  const scale = scaleOf(toolbar);
  const rtl = isRtl(toolbar);
  const ring = parseFloat(getComputedStyle(toolbar).getPropertyValue("--ring-size")) || 4;
  const duration =
    first.elapsed > 0 ? Math.min(DURATION, Math.max(SHORTEST, first.elapsed)) : DURATION;
  const next: Running = { animations: [], clips: new Map() };
  const moved = new Map<HTMLElement, Place>();

  /**
   * A pending animation does not apply to the next frame,
   * and the parts would show their new places for that frame.
   */
  const start = document.timeline.currentTime;
  const add = (animation: Animation) => {
    animation.startTime = start;
    next.animations.push(animation);

    return animation;
  };

  /**
   * Measures all parts before the first animation starts,
   * because a label moves with the animation of its control.
   */
  const last = measure(toolbar);

  for (const [control, was] of first.controls) {
    const now = last.controls.get(control);

    if (!now) continue;

    const x = (was.end - now.end) / scale;
    const y = (was.top - now.top) / scale;

    /**
     * At the end, the clip leaves room for the focus ring.
     */
    const to = now.shown + ring * scale;
    const animation = add(
      control.animate(
        [
          { translate: `${x}px ${y}px`, clipPath: clipFrom((now.shown - was.shown) / scale, rtl) },
          { translate: "0px 0px", clipPath: clipFrom(-ring, rtl) },
        ],
        { duration, easing: EASE },
      ),
    );

    next.clips.set(control, { animation, from: was.shown, to });
    moved.set(control, { end: x, top: y });
  }

  for (const [label, was] of first.labels) {
    const control = label.closest<HTMLElement>(CONTROL);
    const now = last.labels.get(label);

    if (!control || !now) continue;

    /**
     * The label moves with its control, so it moves only by the rest.
     */
    const withControl = moved.get(control) ?? { end: 0, top: 0 };
    const x = (was.end - now.end) / scale - withControl.end;
    const y = (was.top - now.top) / scale - withControl.top;

    /**
     * The label moves on the same curve as its control, so it stays next to its icon.
     */
    add(
      label.animate([{ translate: `${x}px ${y}px` }, { translate: "0px 0px" }], {
        duration,
        easing: EASE,
      }),
    );
    add(
      label.animate([{ opacity: was.opacity }, { opacity: now.opacity }], {
        duration,
        easing: labelsShown ? LATE : EARLY,
      }),
    );
  }

  const background = toolbar.querySelector(BACKGROUND);
  const was = first.background;
  const now = last.background;

  /**
   * A plain color can scale with no stretched text.
   */
  if (background && was && now && now.width > 0 && now.height > 0) {
    add(
      background.animate(
        [
          {
            translate: `${(was.left - now.left) / scale}px ${(was.top - now.top) / scale}px`,
            scale: `${was.width / now.width} ${was.height / now.height}`,
            opacity: was.opacity,
          },
          { translate: "0px 0px", scale: "1 1", opacity: now.opacity },
        ],
        { duration, easing: EASE },
      ),
    );
  }

  running.set(toolbar, next);
}
