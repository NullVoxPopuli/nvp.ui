import { tracked } from "@glimmer/tracking";
import { trackedArray, trackedObject } from "@ember/reactive/collections";

import Route from "ember-route-template";

import { ProgressCircle } from "#src/components/progress-circle.gts";
import { Tabs } from "#src/components/tabs.gts";
import {
  Avatar,
  AvatarGroup,
  Banner,
  BrowserWindow,
  Button,
  KeyCombo,
  Menu,
  RangeSlider,
  Timeline,
  Toast,
  Toaster,
  ToggleButton,
  Window,
  WindowContainer,
} from "#src/index.ts";

import type { TOC } from "@ember/component/template-only";

const starred = tracked(false);
const lastAction = tracked("nothing yet");

const toggleStarred = () => starred.set(!starred.value);
const setLastAction = (action: string) => lastAction.set(action);

const TeamBody: TOC<object> = <template>
  <p class="docs-tile__lead">4 people edit this project.</p>
  <AvatarGroup aria-label="Team">
    <Avatar @src="/images/sc2/kerrigan.jpg" @alt="Kerrigan">
      <:fallback>KE</:fallback>
    </Avatar>
    <Avatar @src="/images/sc2/artanis.jpg" @alt="Artanis">
      <:fallback>AR</:fallback>
    </Avatar>
    <Avatar @src="/images/sc2/nova.jpg" @alt="Nova">
      <:fallback>NO</:fallback>
    </Avatar>
    <Avatar @src="/images/sc2/tassadar.jpg" @alt="Tassadar">
      <:fallback>TA</:fallback>
    </Avatar>
  </AvatarGroup>
</template>;

const ProgressBody: TOC<object> = <template>
  <div class="docs-tile__progress">
    <ProgressCircle @color="#FF1E7D" @value={{72}} aria-label="Build" />
  </div>
</template>;

const ActivityBody: TOC<object> = <template>
  <Timeline as |Item|>
    <Item @status="complete" @indicator="✓">Opened a pull request</Item>
    <Item @status="complete" @indicator="✓">Checks passed</Item>
    <Item @status="current" @indicator="●">Waiting for a review</Item>
  </Timeline>
</template>;

const NotesBody: TOC<object> = <template>
  <textarea class="docs-tile__notes" aria-label="Notes">Drag a title bar onto another tile.</textarea>
</template>;

const KINDS = {
  team: { title: "Team", Body: TeamBody },
  progress: { title: "Progress", Body: ProgressBody },
  activity: { title: "Activity", Body: ActivityBody },
  notes: { title: "Notes", Body: NotesBody },
};

type Kind = keyof typeof KINDS;

const STARTING_TILES: Kind[] = ["team", "activity", "progress", "notes"];

const tiles = trackedArray(STARTING_TILES.map((kind) => ({ kind })));

const kindOf = (tile: { kind: Kind }) => KINDS[tile.kind];
const addNote = () => tiles.push({ kind: "notes" });
const closeTile = (tile: { kind: Kind }) => tiles.splice(tiles.indexOf(tile), 1);
const resetTiles = () => {
  tiles.splice(0, tiles.length);

  for (const kind of STARTING_TILES) tiles.push({ kind });
};

const loop = trackedObject({ start: 12, end: 18 });
const setLoop = (start: number, end: number) => {
  loop.start = start;
  loop.end = end;
};
const seconds = (value: number) => `${value.toFixed(1)}s`;

const toasts = trackedArray<{ id: number; text: string }>();
let toastCount = 0;

const saveDraft = () => toasts.push({ id: ++toastCount, text: `Saved draft ${toastCount}` });
const dismissToast = (toast: { id: number; text: string }) =>
  toasts.splice(toasts.indexOf(toast), 1);

const copied = tracked(false);
let copiedTimer: ReturnType<typeof setTimeout> | undefined;

const copyLink = () => {
  copied.value = true;
  clearTimeout(copiedTimer);
  copiedTimer = setTimeout(() => (copied.value = false), 2000);
};

export default Route(
  <template>
    <div class="docs-landing">
      <section class="docs-hero">
        <h1>nvp.ui</h1>
        <p class="docs-hero__tagline">
          A UI kit for building professional, sleek Ember apps quickly. Accessible components, light
          &amp; dark theming, and a surface-based design system &mdash; powered by
          <a href="https://ember-primitives.pages.dev/">ember-primitives</a>.
        </p>

        <p class="docs-hero__install"><code>pnpm add nvp.ui</code></p>

        <p class="docs-hero__actions">
          <a class="nvp__button" data-variant="primary" href="/Docs/1-get-started/intro">
            Get started
          </a>
          <a class="nvp__button" href="/Docs/5-actions/button">
            Browse components
          </a>
        </p>
      </section>

      <section class="docs-landing__section">
        <h2>See it in action</h2>
        <p>
          These are the real components, running live. Everything you see in these docs is built
          with nvp.ui itself.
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
        <h2>Tile windows</h2>
        <p>
          <a href="/Docs/3-layout/window-container">WindowContainer</a>
          tiles windows like a tiling window manager. Drag a gap to resize the tiles, or drag a
          title bar onto another tile to move the window there.
        </p>

        <div class="docs-tiles__bar">
          <Button @onClick={{addNote}}>New note</Button>
          <Button @onClick={{resetTiles}}>Reset</Button>
        </div>

        <WindowContainer @windows={{tiles}} class="docs-tiles" as |tile|>
          {{#let (kindOf tile) as |kind|}}
            <Window @title={{kind.title}} @onClose={{fn closeTile tile}}>
              <kind.Body />
            </Window>
          {{/let}}
        </WindowContainer>
      </section>

      <section class="docs-landing__section">
        <h2>Inputs and feedback</h2>

        <ul class="docs-gallery">
          <li class="surface elevation-sm">
            <h3><a href="/Docs/4-navigation/tabs">Tabs</a></h3>
            <Tabs as |Tab|>
              <Tab @label="Overview" @content="A summary of the project." />
              <Tab @label="Files" @content="12 files, 3 changed." />
              <Tab @label="Settings" @content="Only the owners can change these." />
            </Tabs>
          </li>
          <li class="surface elevation-sm">
            <h3><a href="/Docs/6-input/range-slider">Range Slider</a></h3>
            <RangeSlider
              @label="Loop"
              @max={{60}}
              @step={{0.5}}
              @start={{loop.start}}
              @end={{loop.end}}
              @onChange={{setLoop}}
              @formatValue={{seconds}}
            />
            <p>The loop plays from {{seconds loop.start}} to {{seconds loop.end}}.</p>
          </li>
          <li class="surface elevation-sm">
            <h3><a href="/Docs/8-feedback/toast">Toast</a>
              and
              <a href="/Docs/8-feedback/banner">Banner</a></h3>
            <div class="docs-showcase__row">
              <Button @onClick={{saveDraft}}>Save a draft</Button>
              <Button @onClick={{copyLink}}>Copy the link</Button>
            </div>
            <Banner @isShowing={{copied.value}}>Link copied to clipboard</Banner>
          </li>
          <li class="surface elevation-sm">
            <h3><a href="/Docs/7-data-display/keys">Keys</a></h3>
            <p>Press <KeyCombo @keys="Ctrl+K" @mac="⌘+K" /> to search.</p>
            <p>Press <KeyCombo @keys="Ctrl+Shift+Z" @mac="⌘+Shift+Z" /> to redo the last change.</p>
          </li>
        </ul>

        <Toaster>
          {{#each toasts as |toast|}}
            <Toast @variant="success" @onDismiss={{fn dismissToast toast}}>{{toast.text}}</Toast>
          {{/each}}
        </Toaster>
      </section>

      <section class="docs-landing__section">
        <h2>What you get</h2>

        <ul class="docs-features">
          <li class="surface elevation-sm">
            <h3>Accessible by default</h3>
            <p>
              Keyboard navigation, focus management, and sensible ARIA come built-in. Every docs
              page is audited with axe on every change.
            </p>
          </li>
          <li class="surface elevation-sm">
            <h3>Light &amp; dark, for free</h3>
            <p>
              Components are themeable through CSS custom properties and adapt to the user's color
              scheme preference automatically.
            </p>
          </li>
          <li class="surface elevation-sm">
            <h3>Surfaces &amp; elevation</h3>
            <p>
              A physical-world-inspired surface system keeps nested panels, cards, and menus
              visually consistent without manual color picking.
            </p>
          </li>
          <li class="surface elevation-sm">
            <h3>Typed, modern Ember</h3>
            <p>
              Glint-ready signatures, native
              <code>&lt;template&gt;</code>
              components, and zero-config usage with Vite.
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

      .docs-tiles__bar {
        display: flex;
        gap: var(--gap-2);
        margin-bottom: var(--gap-2);
      }

      .docs-tiles {
        height: 28rem;
        border: var(--docs-border);
        border-radius: var(--docs-radius);
      }

      @media (width < 40rem) {
        .docs-tiles {
          height: 40rem;
        }
      }

      .docs-tile__lead {
        margin-top: 0;
      }

      .docs-tile__progress {
        display: flex;
        flex-wrap: wrap;
        gap: var(--gap-4);
        zoom: 0.5;
      }

      .docs-tile__notes {
        box-sizing: border-box;
        width: 100%;
        height: 100%;
        min-height: 4rem;
        font: inherit;
        resize: none;
      }

      .docs-gallery {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(min(100%, 20rem), 1fr));
        gap: var(--gap-4);
        margin: 1.25rem 0 0;
        padding: 0;
        list-style: none;
      }

      .docs-gallery li {
        display: grid;
        align-content: start;
        gap: var(--gap-3);
        margin: 0;
        padding: 1.25rem;
        border: var(--docs-border);
        border-radius: var(--docs-radius);
      }

      .docs-gallery h3 {
        margin: 0;
        font-size: 1.0625rem;
      }

      .docs-gallery p {
        margin: 0;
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
