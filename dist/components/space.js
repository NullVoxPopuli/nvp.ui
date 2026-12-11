import "./space.css"
import '../variables-goOgJf2v.js';
import { registerDestructor } from '@ember/destroyable';
import Modifier from 'ember-modifier';
import { startSpaceShader } from './-private/space-shaders.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

/**
 * A new scene needs a new shader program.
 * A new speed only changes the clock of the running one,
 * so the scene does not jump or flash.
 */
class Shader extends Modifier {
  running;
  scene;
  constructor(owner, args) {
    super(owner, args);
    registerDestructor(this, () => this.running?.stop());
  }
  modify(canvas, _, {
    scene = "starfield",
    speed = 1
  }) {
    if (this.running && this.scene === scene) {
      this.running.set({
        speed
      });
      return;
    }
    this.running?.stop();
    this.scene = scene;
    this.running = startSpaceShader(canvas, scene, {
      speed,
      onState: state => {
        canvas.dataset.state = state;
      }
    });
  }
}
/**
 * An animated space scene behind some content, drawn by a WebGL shader.
 *
 * The canvas is `aria-hidden`, so screen readers only see the content.
 *
 * The shader draws only while the canvas is on screen.
 * Under `prefers-reduced-motion: reduce`, it draws one still frame.
 * Without WebGL, a CSS gradient shows instead.
 */
const Space = setComponentTemplate(precompileTemplate("<div class=\"nvp__space\" data-scene={{if @scene @scene \"starfield\"}} ...attributes>\n  <canvas class=\"nvp__space__canvas\" aria-hidden=\"true\" {{Shader scene=@scene speed=@speed}}></canvas>\n  <div class=\"nvp__space__content\">{{yield}}</div>\n</div>", {
  strictMode: true,
  scope: () => ({
    Shader
  })
}), templateOnly());

export { Space };
//# sourceMappingURL=space.js.map
