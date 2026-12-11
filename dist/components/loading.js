import "./loading.css"
import '../variables-goOgJf2v.js';
import { registerDestructor } from '@ember/destroyable';
import Modifier, { modifier } from 'ember-modifier';
import { loadingFloats, startLoadingShader } from './-private/loading-shader.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

class Shader extends Modifier {
  running;
  constructor(owner, args) {
    super(owner, args);
    registerDestructor(this, () => this.running?.stop());
  }
  modify(canvas, _, {
    progress,
    speed = 1
  }) {
    const floats = loadingFloats(progress);
    if (this.running) {
      this.running.set({
        speed,
        floats
      });
      return;
    }
    this.running = startLoadingShader(canvas, {
      speed,
      floats,
      onState: state => {
        canvas.dataset.state = state;
      }
    });
  }
}
function clamp(progress) {
  return Math.min(Math.max(progress, 0), 100);
}
function isProgress(progress) {
  return progress !== undefined;
}
/**
 * The CSS fallback draws the arc from this variable.
 */
const progressVariable = modifier((element, [progress]) => {
  if (progress === undefined) {
    element.style.removeProperty("--loading-progress");
  } else {
    element.style.setProperty("--loading-progress", String(clamp(progress) / 100));
  }
});
/**
 * A loading indicator: a ring of glowing plasma, drawn by a WebGL shader.
 *
 * It is a `role="status"` region with a hidden label,
 * so a screen reader reads "Loading" when it shows.
 * With `@progress`, it is a `role="progressbar"` with the label as its name.
 *
 * The shader draws only while the canvas is on screen.
 * Under `prefers-reduced-motion: reduce`, it draws one still frame.
 * Without WebGL, a CSS ring shows instead.
 */
const Loading = setComponentTemplate(precompileTemplate("<div class=\"nvp__loading\" role={{if (isProgress @progress) \"progressbar\" \"status\"}} aria-label={{if (isProgress @progress) (if @label @label \"Loading\")}} aria-valuemin={{if (isProgress @progress) \"0\"}} aria-valuemax={{if (isProgress @progress) \"100\"}} aria-valuenow={{if (isProgress @progress) (clamp @progress)}} {{progressVariable @progress}} ...attributes>\n  <canvas class=\"nvp__loading__canvas\" aria-hidden=\"true\" {{Shader progress=@progress speed=@speed}}></canvas>\n  {{#unless (isProgress @progress)}}\n    <span class=\"nvp__loading__label\">{{if @label @label \"Loading\"}}</span>\n  {{/unless}}\n</div>", {
  strictMode: true,
  scope: () => ({
    isProgress,
    clamp,
    progressVariable,
    Shader
  })
}), templateOnly());

export { Loading };
//# sourceMappingURL=loading.js.map
