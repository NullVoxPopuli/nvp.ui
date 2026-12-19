import type { TOC } from "@ember/component/template-only";
import type { SvgComponent } from "@svg-jar/plugin/types/ember";
/**
 * svg-jar removes the size of the file, and Material Symbols files have no fill.
 * So an icon is as big as the text and has the text color.
 * Attributes given by the caller win.
 */
export declare const Icon: TOC<{
    Element: SVGSVGElement;
    Args: {
        svg: SvgComponent;
    };
}>;
//# sourceMappingURL=icon.d.ts.map