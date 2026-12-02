// Easily allow apps, which are not yet using strict mode templates, to consume your Glint types, by importing this file.
// Add all your components, helpers and modifiers to the template registry here, so apps don't have to do this.
// See https://typed-ember.gitbook.io/glint/using-glint/ember/authoring-addons

import type { StatusBar } from "./components/status-bar";
import type { ThemeToggle } from "./components/theme-toggle";
import type { Toast, Toaster } from "./components/toast";

// import type MyComponent from './components/my-component';

// Remove this once entries have been added! 👇

export default interface Registry {
  // components
  StatusBar: typeof StatusBar;
  ThemeToggle: typeof ThemeToggle;
  Toast: typeof Toast;
  Toaster: typeof Toaster;
}
