/**
 * Icons drawn for nvp.ui, under the nvp.ui MIT license.
 *
 * The stroke icons set no `stroke-width` or `stroke-linecap`.
 * Each component sets them on the `<svg>`, and the path inherits them.
 */
import type { TOC } from "@ember/component/template-only";

interface StrokeIcon {
  Element: SVGSVGElement;
}

export const Cross: TOC<StrokeIcon> = <template>
  <svg
    viewBox="0 0 16 16"
    width="1em"
    height="1em"
    fill="none"
    stroke="currentColor"
    aria-hidden="true"
    ...attributes
  ><path d="M4 4l8 8M12 4l-8 8" /></svg>
</template>;

export const Plus: TOC<StrokeIcon> = <template>
  <svg
    viewBox="0 0 16 16"
    width="1em"
    height="1em"
    fill="none"
    stroke="currentColor"
    aria-hidden="true"
    ...attributes
  ><path d="M8 3v10M3 8h10" /></svg>
</template>;

export const Minimize: TOC<StrokeIcon> = <template>
  <svg
    viewBox="0 0 16 16"
    width="1em"
    height="1em"
    fill="none"
    stroke="currentColor"
    aria-hidden="true"
    ...attributes
  ><path d="M4 8h8" /></svg>
</template>;

export const Maximize: TOC<{
  Element: SVGSVGElement;
  Args: {
    /**
     * The corner radius of the square, in 16ths of the icon.
     */
    radius?: number;
  };
}> = <template>
  <svg
    viewBox="0 0 16 16"
    width="1em"
    height="1em"
    fill="none"
    stroke="currentColor"
    aria-hidden="true"
    ...attributes
  ><rect x="3" y="3" width="10" height="10" rx={{@radius}} /></svg>
</template>;

export const Back: TOC<StrokeIcon> = <template>
  <svg
    viewBox="0 0 16 16"
    width="1em"
    height="1em"
    fill="none"
    stroke="currentColor"
    aria-hidden="true"
    ...attributes
  ><path d="M10 3L5 8l5 5" /></svg>
</template>;

export const Forward: TOC<StrokeIcon> = <template>
  <svg
    viewBox="0 0 16 16"
    width="1em"
    height="1em"
    fill="none"
    stroke="currentColor"
    aria-hidden="true"
    ...attributes
  ><path d="M6 3l5 5-5 5" /></svg>
</template>;

export const Reload: TOC<StrokeIcon> = <template>
  <svg
    viewBox="0 0 16 16"
    width="1em"
    height="1em"
    fill="none"
    stroke="currentColor"
    aria-hidden="true"
    ...attributes
  ><path d="M13.5 8a5.5 5.5 0 1 1-1.3-3.5M12.5 2v3h-3" /></svg>
</template>;

/**
 * The 4-point star from the replay-repeat welcome art.
 * It has no fill, so the component sets it in CSS.
 */
export const Sparkle: TOC<{ Element: SVGSVGElement }> = <template>
  <svg viewBox="0 0 20 20" aria-hidden="true" focusable="false" ...attributes>
    <path d="M10 0Q10 10 20 10Q10 10 10 20Q10 10 0 10Q10 10 10 0Z" />
  </svg>
</template>;
