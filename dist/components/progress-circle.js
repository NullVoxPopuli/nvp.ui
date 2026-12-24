import "./progress-circle.css"
import { Progress } from 'ember-primitives/components/progress';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

const r = 60;
const size = Math.PI * 2 * r;
const toOffset = x => (100 - x) / 100 * size;
const ProgressCircle = setComponentTemplate(precompileTemplate("<Progress class=\"nvp_progress-circle\" @value={{@value}} ...attributes as |x|>\n  <x.Indicator class=\"nvp_progress\" />\n  <svg width=\"200\" height=\"200\" viewBox=\"0 0 200 200\">\n    <circle r={{r}} cx=\"100\" cy=\"100\" fill=\"transparent\" stroke-dasharray={{size}} stroke-dashoffset=\"0\"></circle>\n    <circle r={{r}} cx=\"100\" cy=\"100\" fill=\"transparent\" {{!-- template-lint-disable no-inline-styles style-concatenation --}} style=\"stroke: {{@color}}\" stroke-linecap=\"round\" stroke-dasharray={{size}} stroke-dashoffset=\"{{toOffset x.percent}}\"></circle>\n  </svg>\n</Progress>", {
  strictMode: true,
  scope: () => ({
    Progress,
    r,
    size,
    toOffset
  })
}), templateOnly());

export { ProgressCircle };
//# sourceMappingURL=progress-circle.js.map
