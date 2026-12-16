import "./app-layout.css";

import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { trackedArray, trackedSet } from "@ember/reactive/collections";
import { htmlSafe } from "@ember/template";

import ArchiveSvg from "@material-symbols/svg-600/outlined/archive.svg";
import BarChartSvg from "@material-symbols/svg-600/outlined/bar_chart.svg";
import CenterFocusSvg from "@material-symbols/svg-600/outlined/center_focus_strong.svg";
import DraftSvg from "@material-symbols/svg-600/outlined/draft.svg";
import InboxSvg from "@material-symbols/svg-600/outlined/inbox.svg";
import MailSvg from "@material-symbols/svg-600/outlined/mail.svg";
import PersonSvg from "@material-symbols/svg-600/outlined/person.svg";
import SendSvg from "@material-symbols/svg-600/outlined/send.svg";
import SpaceDashboardSvg from "@material-symbols/svg-600/outlined/space_dashboard.svg";
import StarSvg from "@material-symbols/svg-600/outlined/star.svg";
import StarFillSvg from "@material-symbols/svg-600/outlined/star-fill.svg";
import ViewSidebarSvg from "@material-symbols/svg-600/outlined/view_sidebar.svg";
import WebAssetSvg from "@material-symbols/svg-600/outlined/web_asset.svg";

import { Icon } from "#src/components/-private/icon.gts";
import { Button, Window, WindowContainer, windowShortcuts } from "#src/index.ts";

import type { TOC } from "@ember/component/template-only";
import type { SvgComponent } from "@svg-jar/plugin/types/ember";

type PaneId = "nav" | "list" | "reader" | "contact" | "stats";
type FolderId = "inbox" | "starred" | "sent" | "drafts" | "archive";

/**
 * The format of the `@storageKey` of `WindowContainer`:
 * a number is the index of a window in `@windows`.
 */
type Layout =
  | number
  | {
      orientation: "horizontal" | "vertical";
      sizes: [number, number];
      first: Layout;
      second: Layout;
    };

interface Preset {
  id: string;
  label: string;
  icon: SvgComponent;
  windows: PaneId[];
  layout: Layout;
}

interface Message {
  id: string;
  from: string;
  email: string;
  hue: number;
  subject: string;
  body: string[];
  time: string;
  /**
   * 0 is Monday.
   */
  day: number;
  folder: "inbox" | "sent" | "drafts";
  tag?: string;
}

const STORAGE_KEY = "nvp.ui/demos/app-layout";
const LAYOUT_KEY = "nvp.ui/demos/app-layout/layout";

const PANES: Record<PaneId, { title: string; icon: SvgComponent }> = {
  nav: { title: "Navigation", icon: WebAssetSvg },
  list: { title: "Messages", icon: InboxSvg },
  reader: { title: "Message", icon: MailSvg },
  contact: { title: "Contact", icon: PersonSvg },
  stats: { title: "This week", icon: BarChartSvg },
};

const PANE_IDS = Object.keys(PANES) as PaneId[];

const STARTING_PANES: PaneId[] = ["nav", "list", "reader", "contact"];

const FOLDERS: { id: FolderId; label: string; icon: SvgComponent }[] = [
  { id: "inbox", label: "Inbox", icon: InboxSvg },
  { id: "starred", label: "Starred", icon: StarSvg },
  { id: "sent", label: "Sent", icon: SendSvg },
  { id: "drafts", label: "Drafts", icon: DraftSvg },
  { id: "archive", label: "Archive", icon: ArchiveSvg },
];

const SIDEBAR: Preset = {
  id: "sidebar",
  label: "Sidebar",
  icon: ViewSidebarSvg,
  windows: STARTING_PANES,
  layout: {
    orientation: "horizontal",
    sizes: [17, 83],
    first: 0,
    second: {
      orientation: "horizontal",
      sizes: [36, 64],
      first: 1,
      second: { orientation: "horizontal", sizes: [66, 34], first: 2, second: 3 },
    },
  },
};

const TOP_BAR: Preset = {
  id: "top-bar",
  label: "Top bar",
  icon: WebAssetSvg,
  windows: ["nav", "list", "reader", "stats"],
  layout: {
    orientation: "vertical",
    sizes: [11, 89],
    first: 0,
    second: {
      orientation: "horizontal",
      sizes: [34, 66],
      first: 1,
      second: { orientation: "vertical", sizes: [68, 32], first: 2, second: 3 },
    },
  },
};

const FOCUS: Preset = {
  id: "focus",
  label: "Focus",
  icon: CenterFocusSvg,
  windows: ["nav", "reader"],
  layout: { orientation: "horizontal", sizes: [10, 90], first: 0, second: 1 },
};

const DASHBOARD: Preset = {
  id: "dashboard",
  label: "Dashboard",
  icon: SpaceDashboardSvg,
  windows: ["nav", "stats", "list", "contact"],
  layout: {
    orientation: "vertical",
    sizes: [11, 89],
    first: 0,
    second: {
      orientation: "horizontal",
      sizes: [56, 44],
      first: 1,
      second: { orientation: "vertical", sizes: [62, 38], first: 2, second: 3 },
    },
  },
};

/**
 * The same panes, in four arrangements. The navigation pane is a sidebar,
 * a top bar, or a rail, only from the shape of its tile.
 */
const PRESETS = [SIDEBAR, TOP_BAR, FOCUS, DASHBOARD];

const MESSAGES: Message[] = [
  {
    id: "m1",
    from: "Ada Okafor",
    email: "ada@example.com",
    hue: 280,
    subject: "The new layout ships on Friday",
    body: [
      "The panes are in, and every one of them fits its tile, from a phone-sized strip to a whole screen.",
      "Drag a title bar to move a pane. Drag the gap between two panes to resize them. Close what you do not need.",
      "If you lose a pane, open it again from the bar at the top.",
    ],
    time: "09:41",
    day: 4,
    folder: "inbox",
    tag: "Launch",
  },
  {
    id: "m2",
    from: "Bo Lindqvist",
    email: "bo@example.com",
    hue: 200,
    subject: "Numbers for the weekly review",
    body: [
      "Sign-ups are up 12% from last week, and the support queue is at its lowest since March.",
      "I put the chart in the This week pane, so that you can keep it next to the inbox.",
    ],
    time: "08:15",
    day: 4,
    folder: "inbox",
    tag: "Report",
  },
  {
    id: "m3",
    from: "Chen Wei",
    email: "chen@example.com",
    hue: 140,
    subject: "Lunch on Thursday?",
    body: ["The noodle place on the corner opened again. Noon?"],
    time: "Yesterday",
    day: 3,
    folder: "inbox",
  },
  {
    id: "m4",
    from: "Dana Ruiz",
    email: "dana@example.com",
    hue: 20,
    subject: "Design review notes",
    body: [
      "Three things from the review.",
      "The navigation must work as a rail, a sidebar, and a top bar.",
      "Lists show more columns when they have the room.",
      "Nothing is hidden only because the screen is small. It moves somewhere else.",
    ],
    time: "Tuesday",
    day: 1,
    folder: "inbox",
    tag: "Design",
  },
  {
    id: "m5",
    from: "Eli Moreau",
    email: "eli@example.com",
    hue: 330,
    subject: "Your invoice for December",
    body: ["Your invoice is ready. There is nothing to do. It is paid on the first."],
    time: "Monday",
    day: 0,
    folder: "inbox",
  },
  {
    id: "m6",
    from: "Ada Okafor",
    email: "ada@example.com",
    hue: 280,
    subject: "Re: Keyboard shortcuts",
    body: [
      "Hold Alt and use the keys where I, J, K, and L are on a QWERTY keyboard to move the focus between panes.",
      "Add Shift to move the pane itself.",
    ],
    time: "Monday",
    day: 0,
    folder: "inbox",
    tag: "Launch",
  },
  {
    id: "m7",
    from: "Bo Lindqvist",
    email: "bo@example.com",
    hue: 200,
    subject: "Slides for the all-hands",
    body: ["Here are the slides. The demo is on slide 4."],
    time: "Wednesday",
    day: 2,
    folder: "sent",
  },
  {
    id: "m8",
    from: "Chen Wei",
    email: "chen@example.com",
    hue: 140,
    subject: "Idea: panes that remember",
    body: ["What if the app kept each layout per task? Writing, reading, and reviewing."],
    time: "Wednesday",
    day: 2,
    folder: "drafts",
  },
];

const DAYS = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

const initialsOf = (name: string) =>
  name
    .split(" ")
    .map((part) => part[0])
    .join("");

const avatarStyle = (hue: number) => htmlSafe(`--avatar-hue: ${hue}`);

const barStyle = (count: number, most: number) =>
  htmlSafe(`--bar: ${most === 0 ? 0 : Math.round((count / most) * 100)}%`);

const snippetOf = (message: Message) => message.body[0];

const isPressed = (a: unknown, b: unknown) => (a === b ? "true" : "false");

interface Saved {
  windows?: unknown;
}

function load(): Saved {
  try {
    return (JSON.parse(localStorage.getItem(STORAGE_KEY) ?? "null") as Saved | null) ?? {};
  } catch {
    return {};
  }
}

function savedWindows(): PaneId[] | undefined {
  const { windows } = load();

  if (!Array.isArray(windows)) return;

  return windows.filter((id): id is PaneId => PANE_IDS.includes(id as PaneId));
}

const Avatar = <template>
  <span class="app-demo__avatar" style={{avatarStyle @hue}} aria-hidden="true">
    {{initialsOf @name}}
  </span>
</template> satisfies TOC<{ Args: { name: string; hue: number } }>;

/**
 * The first visit starts from a preset that fits the shape of the screen.
 */
function firstPreset(): Preset {
  return matchMedia("(max-aspect-ratio: 1 / 1)").matches ? TOP_BAR : SIDEBAR;
}

export default class AppLayoutDemo extends Component {
  windows = trackedArray<PaneId>(savedWindows() ?? this.start(firstPreset()));
  starred = trackedSet<string>(["m1"]);
  archived = trackedSet<string>();

  @tracked folder: FolderId = "inbox";
  @tracked selectedId: string | undefined = "m1";

  /**
   * A new layout needs a new container, which reads the layout from storage once.
   */
  @tracked generation = 0;

  get generations() {
    return [this.generation];
  }

  get closedPanes() {
    return PANE_IDS.filter((id) => !this.windows.includes(id));
  }

  get folderLabel() {
    return FOLDERS.find((folder) => folder.id === this.folder)?.label ?? "Messages";
  }

  messagesIn = (folder: FolderId) => {
    return MESSAGES.filter((message) => {
      const archived = this.archived.has(message.id);

      switch (folder) {
        case "starred":
          return this.starred.has(message.id);
        case "archive":
          return archived;
        case "inbox":
          return message.folder === "inbox" && !archived;
        default:
          return message.folder === folder && !archived;
      }
    });
  };

  countIn = (folder: FolderId) => this.messagesIn(folder).length;

  get messages() {
    return this.messagesIn(this.folder);
  }

  get selected() {
    return MESSAGES.find((message) => message.id === this.selectedId);
  }

  get week() {
    const counts = DAYS.map(() => 0);

    for (const message of MESSAGES) counts[message.day] = (counts[message.day] ?? 0) + 1;

    const most = counts.reduce((a, b) => Math.max(a, b), 0);

    return DAYS.map((day, index) => ({ day, count: counts[index] ?? 0, most }));
  }

  get stats() {
    return [
      { label: "In the inbox", value: this.countIn("inbox") },
      { label: "Starred", value: this.starred.size },
      { label: "Archived", value: this.archived.size },
      { label: "Drafts", value: this.countIn("drafts") },
    ];
  }

  get contactMessages() {
    const email = this.selected?.email;

    return MESSAGES.filter((message) => message.email === email);
  }

  titleOf = (pane: PaneId) => (pane === "list" ? this.folderLabel : PANES[pane].title);

  isStarred = (id: string) => this.starred.has(id);

  openFolder = (folder: FolderId) => {
    this.folder = folder;
  };

  select = (id: string) => {
    this.selectedId = id;

    /**
     * The message goes somewhere, even when its pane is closed.
     */
    if (!this.windows.includes("reader")) this.openPane("reader");
  };

  toggleStar = (id: string) => {
    if (this.starred.has(id)) this.starred.delete(id);
    else this.starred.add(id);
  };

  archive = (id: string) => {
    this.archived.add(id);

    const next = this.messages[0];

    this.selectedId = next?.id;
  };

  openPane = (pane: PaneId) => {
    this.windows.push(pane);
    this.store();
  };

  closePane = (pane: PaneId) => {
    this.windows.splice(this.windows.indexOf(pane), 1);
    this.store();
  };

  usePreset = (preset: Preset) => {
    this.windows.splice(0, this.windows.length);

    for (const pane of this.start(preset)) this.windows.push(pane);

    this.generation++;
    this.store();
  };

  /**
   * The container reads its layout from storage when it renders.
   * If storage is blocked, the panes still open, in the default splits.
   */
  start(preset: Preset): PaneId[] {
    try {
      localStorage.setItem(LAYOUT_KEY, JSON.stringify(preset.layout));
    } catch {
      /* The layout is only a start. */
    }

    return preset.windows.slice();
  }

  store() {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify({ windows: Array.from(this.windows) }));
    } catch {
      /* Private windows can block storage. The demo still works. */
    }
  }

  <template>
    <div class="app-demo">
      <div class="app-demo__bar">
        <div class="app-demo__group app-demo__presets" role="group" aria-label="Layouts">
          {{#each PRESETS as |preset|}}
            <Button @onClick={{fn this.usePreset preset}}>
              <:start><Icon @svg={{preset.icon}} /></:start>
              <:text>{{preset.label}}</:text>
            </Button>
          {{/each}}
        </div>

        {{#if this.closedPanes.length}}
          <div class="app-demo__group" role="group" aria-label="Closed panes">
            {{#each this.closedPanes as |pane|}}
              <Button @onClick={{fn this.openPane pane}}>
                <:start><Icon @svg={{lookupIcon pane}} /></:start>
                <:text>Open {{this.titleOf pane}}</:text>
              </Button>
            {{/each}}
          </div>
        {{/if}}
      </div>

      {{#each this.generations key="@identity"}}
        <WindowContainer
          @windows={{this.windows}}
          @storageKey={{LAYOUT_KEY}}
          @resizeLabel="Resize panes"
          class="app-demo__tiles"
          as |pane tile|
        >
          <Window
            @title={{this.titleOf pane}}
            @decorations={{if (eq pane "nav") false true}}
            @onClose={{fn this.closePane pane}}
            data-pane={{pane}}
            {{windowShortcuts tile}}
          >
            {{#if (eq pane "nav")}}
              <div class="app-demo__pane"><nav class="app-demo__nav" aria-label="Folders">
                  <span class="app-demo__brand">
                    <Icon @svg={{MailSvg}} />
                    <span class="app-demo__label">Postbox</span>
                  </span>
                  <ul>
                    {{#each FOLDERS as |folder|}}
                      <li>
                        <button
                          type="button"
                          aria-pressed={{isPressed folder.id this.folder}}
                          {{on "click" (fn this.openFolder folder.id)}}
                        >
                          <Icon @svg={{folder.icon}} />
                          <span class="app-demo__label">{{folder.label}}</span>
                          <span class="app-demo__count">{{this.countIn folder.id}}</span>
                        </button>
                      </li>
                    {{/each}}
                  </ul>
                </nav></div>
            {{else if (eq pane "list")}}
              <div class="app-demo__pane"><div class="app-demo__list">
                  {{#if this.messages.length}}
                    <ul aria-label={{this.folderLabel}}>
                      {{#each this.messages as |message|}}
                        <li>
                          <button
                            type="button"
                            aria-pressed={{isPressed message.id this.selectedId}}
                            {{on "click" (fn this.select message.id)}}
                          >
                            <Avatar @name={{message.from}} @hue={{message.hue}} />
                            <span class="app-demo__from">{{message.from}}</span>
                            <span class="app-demo__subject">{{message.subject}}</span>
                            <span class="app-demo__snippet">{{snippetOf message}}</span>
                            {{#if message.tag}}
                              <span class="app-demo__tag">{{message.tag}}</span>
                            {{/if}}
                            <span class="app-demo__time">{{message.time}}</span>
                          </button>
                        </li>
                      {{/each}}
                    </ul>
                  {{else}}
                    <p class="app-demo__empty">Nothing in {{this.folderLabel}}.</p>
                  {{/if}}
                </div></div>
            {{else if (eq pane "reader")}}
              <div class="app-demo__pane"><article class="app-demo__reader">
                  {{#if this.selected}}
                    <header>
                      <h3>{{this.selected.subject}}</h3>
                      <div class="app-demo__meta">
                        <Avatar @name={{this.selected.from}} @hue={{this.selected.hue}} />
                        <span>
                          <span class="app-demo__from">{{this.selected.from}}</span>
                          <span class="app-demo__time">{{this.selected.time}}</span>
                        </span>
                        <span class="app-demo__actions">
                          <Button
                            aria-pressed={{if (this.isStarred this.selected.id) "true" "false"}}
                            @onClick={{fn this.toggleStar this.selected.id}}
                          >
                            <:start>
                              <Icon
                                @svg={{if (this.isStarred this.selected.id) StarFillSvg StarSvg}}
                              />
                            </:start>
                            <:text>Star</:text>
                          </Button>
                          <Button @onClick={{fn this.archive this.selected.id}}>
                            <:start><Icon @svg={{ArchiveSvg}} /></:start>
                            <:text>Archive</:text>
                          </Button>
                        </span>
                      </div>
                    </header>
                    <div class="app-demo__body">
                      {{#each this.selected.body as |paragraph|}}
                        <p>{{paragraph}}</p>
                      {{/each}}
                    </div>
                  {{else}}
                    <p class="app-demo__empty">Pick a message.</p>
                  {{/if}}
                </article></div>
            {{else if (eq pane "contact")}}
              <div class="app-demo__pane"><section class="app-demo__contact" aria-label="Contact">
                  {{#if this.selected}}
                    <Avatar @name={{this.selected.from}} @hue={{this.selected.hue}} />
                    <div class="app-demo__card">
                      <p class="app-demo__from">{{this.selected.from}}</p>
                      <p class="app-demo__email">{{this.selected.email}}</p>
                      <p class="app-demo__history">
                        {{this.contactMessages.length}}
                        {{if (eq this.contactMessages.length 1) "message" "messages"}}
                      </p>
                      <ul class="app-demo__subjects">
                        {{#each this.contactMessages as |message|}}
                          <li>{{message.subject}}</li>
                        {{/each}}
                      </ul>
                    </div>
                  {{else}}
                    <p class="app-demo__empty">Pick a message to see who sent it.</p>
                  {{/if}}
                </section></div>
            {{else}}
              <div class="app-demo__pane"><section class="app-demo__stats" aria-label="This week">
                  <dl class="app-demo__tiles-grid">
                    {{#each this.stats as |stat|}}
                      <div>
                        <dt>{{stat.label}}</dt>
                        <dd>{{stat.value}}</dd>
                      </div>
                    {{/each}}
                  </dl>
                  <ol class="app-demo__chart" aria-label="Messages each day">
                    {{#each this.week as |bar|}}
                      <li style={{barStyle bar.count bar.most}}>
                        <span class="app-demo__bar-value">{{bar.count}}</span>
                        <span class="app-demo__bar-day">{{bar.day}}</span>
                      </li>
                    {{/each}}
                  </ol>
                </section></div>
            {{/if}}
          </Window>
        </WindowContainer>
      {{/each}}
    </div>
  </template>
}

function lookupIcon(pane: PaneId) {
  return PANES[pane].icon;
}
