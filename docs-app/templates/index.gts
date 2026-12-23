import { tracked } from "@glimmer/tracking";

import Route from "ember-route-template";

import { BrowserWindow, Button, Menu, ToggleButton } from "#src/index.ts";

const starred = tracked(false);
const lastAction = tracked("nothing yet");

const toggleStarred = () => starred.set(!starred.value);
const setLastAction = (action: string) => lastAction.set(action);

export default Route(
  <template>
    <div class="docs-landing">
      <section class="docs-hero">
        <h1>nvp.ui</h1>
        <p class="docs-hero__tagline">
          A UI kit for building professional, sleek Ember apps quickly. Accessible components with
          light and dark themes, built on
          <a href="https://ember-primitives.pages.dev/">ember-primitives</a>.
        </p>

        <p class="docs-hero__install"><code>pnpm add nvp.ui</code></p>

        <p class="docs-hero__actions">
          <a class="nvp__button" data-variant="primary" href="/Docs/1-get-started/intro">
            Get started
          </a>
          <a class="nvp__button" href="/Docs/6-actions/button">
            Browse components
          </a>
        </p>
      </section>

      <section class="docs-landing__section">
        <h2>See it in action</h2>
        <p>
          These are live components. The docs site is built with nvp.ui too.
        </p>

        <BrowserWindow @os="mac" @url="https://your-app.example">
          <div class="docs-showcase">
            <div class="docs-showcase__row">
              <Button @onClick={{fn setLastAction "saved"}}>Save</Button>
              <Button @variant="primary" @onClick={{fn setLastAction "published"}}>
                Publish
              </Button>
              <Button @variant="secondary" @onClick={{fn setLastAction "previewed"}}>
                Preview
              </Button>
              <Button @variant="danger" @onClick={{fn setLastAction "deleted"}}>
                Delete
              </Button>
            </div>

            <div class="docs-showcase__row">
              <Menu as |menu|>
                <menu.Trigger>Actions</menu.Trigger>
                <menu.Content as |Items|>
                  <Items.Item @onSelect={{fn setLastAction "renamed"}}>Rename</Items.Item>
                  <Items.Item @onSelect={{fn setLastAction "duplicated"}}>Duplicate</Items.Item>
                  <Items.Separator />
                  <Items.Item @onSelect={{fn setLastAction "archived"}}>Archive</Items.Item>
                </menu.Content>
              </Menu>

              <ToggleButton @pressed={{starred.value}} @onClick={{toggleStarred}}>
                {{if starred.value "★ Starred" "☆ Star"}}
              </ToggleButton>
            </div>

            <p class="docs-showcase__status" aria-live="polite">
              Last action:
              {{lastAction.value}}
            </p>
          </div>
        </BrowserWindow>
      </section>

      <section class="docs-landing__section">
        <h2>What you get</h2>

        <ul class="docs-features">
          <li class="surface elevation-sm">
            <h3>Accessible by default</h3>
            <p>
              Components handle keyboard navigation, focus, and ARIA. The tests run an axe audit on
              every docs page.
            </p>
          </li>
          <li class="surface elevation-sm">
            <h3>Light and dark themes</h3>
            <p>
              Components follow the user's color scheme. Change their styles with CSS custom
              properties.
            </p>
          </li>
          <li class="surface elevation-sm">
            <h3>Surfaces and elevation</h3>
            <p>
              Nested panels, cards, and menus get their background color from their depth.
            </p>
          </li>
          <li class="surface elevation-sm">
            <h3>Typed</h3>
            <p>
              Components have Glint signatures.
            </p>
          </li>
        </ul>
      </section>
    </div>

    <style>
      .docs-hero {
        padding-top: 2rem;
      }

      .docs-hero h1 {
        font-size: 3rem;
        letter-spacing: -0.03em;
      }

      .docs-hero__tagline {
        max-width: 38rem;
        font-size: 1.1875rem;
      }

      .docs-hero__install code {
        display: inline-block;
        margin-top: 0.5rem;
        padding: 0.5rem 1rem;
        border: var(--docs-border);
        border-radius: var(--docs-radius);
        font-size: 0.9375rem;
      }

      .docs-hero__actions {
        display: flex;
        flex-wrap: wrap;
        gap: var(--gap-3);
        margin-top: 1.25rem;
      }

      .docs-landing a.nvp__button {
        text-decoration: none;
      }

      .docs-landing__section {
        margin-top: 1.5rem;
      }

      .docs-showcase {
        display: grid;
        gap: var(--gap-4);
        padding: 1.5rem;
      }

      .docs-showcase__row {
        display: flex;
        flex-wrap: wrap;
        align-items: center;
        gap: var(--gap-3);
      }

      .docs-showcase__status {
        margin: 0;
        font-size: 0.875rem;
        color: var(--docs-muted);
      }

      .docs-features {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(min(100%, 20rem), 1fr));
        gap: var(--gap-4);
        margin: 1.25rem 0 0;
        padding: 0;
        list-style: none;
      }

      .docs-features li {
        margin: 0;
        padding: 1.25rem;
        border: var(--docs-border);
        border-radius: var(--docs-radius);
      }

      .docs-features h3 {
        margin: 0 0 0.5rem;
        font-size: 1.0625rem;
      }

      .docs-features p {
        margin: 0;
        font-size: 0.9375rem;
        line-height: 1.6;
        color: color-mix(in oklab, var(--color-text) 80%, transparent);
      }
    </style>
  </template>,
);
