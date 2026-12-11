import "./app-layout.css";

import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { trackedArray, trackedSet } from "@ember/reactive/collections";
import { htmlSafe } from "@ember/template";

import { Button, Tile, TileTree, windowShortcuts } from "#src/index.ts";
import ArchiveSvg from "~icons/material-symbols/archive-outline";
import BarChartSvg from "~icons/material-symbols/bar-chart-outline";
import CenterFocusSvg from "~icons/material-symbols/center-focus-strong-outline";
import DraftSvg from "~icons/material-symbols/draft-outline";
import InboxSvg from "~icons/material-symbols/inbox-outline";
import MailSvg from "~icons/material-symbols/mail-outline";
import NoteAddSvg from "~icons/material-symbols/note-add-outline";
import PersonSvg from "~icons/material-symbols/person-outline";
import SendSvg from "~icons/material-symbols/send-outline";
import SpaceDashboardSvg from "~icons/material-symbols/space-dashboard-outline";
import StarFillSvg from "~icons/material-symbols/star";
import StarSvg from "~icons/material-symbols/star-outline";
import ViewSidebarSvg from "~icons/material-symbols/view-sidebar-outline";
import WebAssetSvg from "~icons/material-symbols/web-asset-outline";

import type { TOC } from "@ember/component/template-only";
import type { ComponentLike } from "@glint/template";

type IconComponent = ComponentLike<{ Element: SVGSVGElement }>;
type Kind = "nav" | "list" | "reader" | "contact" | "stats" | "draft";
type FolderId = "inbox" | "starred" | "sent" | "drafts" | "archive";
type DraftField = "to" | "subject" | "body";

/**
 * The format of the `@storageKey` of `TileTree`:
 * a number is the index of a window in `@tiles`.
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
  icon: IconComponent;
  windows: Kind[];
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

const KINDS: Record<Kind, { title: string; icon: IconComponent }> = {
  nav: { title: "Navigation", icon: WebAssetSvg },
  list: { title: "Messages", icon: InboxSvg },
  reader: { title: "Message", icon: MailSvg },
  contact: { title: "Contact", icon: PersonSvg },
  stats: { title: "This week", icon: BarChartSvg },
  draft: { title: "New draft", icon: NoteAddSvg },
};

const KIND_IDS = Object.keys(KINDS) as Kind[];

/**
 * The icons in the navigation. Each click opens one more window.
 */
const LAUNCHERS: Kind[] = ["list", "contact", "stats", "draft"];

const FOLDERS: { id: FolderId; label: string; icon: IconComponent }[] = [
  { id: "inbox", label: "Inbox", icon: InboxSvg },
  { id: "starred", label: "Starred", icon: StarSvg },
  { id: "sent", label: "Sent", icon: SendSvg },
  { id: "drafts", label: "Drafts", icon: DraftSvg },
  { id: "archive", label: "Archive", icon: ArchiveSvg },
];

const FOLDER_IDS = FOLDERS.map((folder) => folder.id);

let nextPaneId = 0;

/**
 * One window. Two windows of the same kind are two panes, each with its own filters, message, or draft.
 */
class Pane {
  id = ++nextPaneId;
  kind: Kind;
  folders = trackedSet<FolderId>();

  /**
   * A message window shows one message, and never changes to another one.
   */
  messageId: string | undefined;

  /**
   * A list opens its messages next to the last message that it opened.
   */
  lastReader: Pane | undefined;

  /**
   * Draft windows are numbered, so that each one has its own title.
   */
  number = 0;

  @tracked to = "";
  @tracked subject = "";
  @tracked body = "";

  constructor(kind: Kind, folders: FolderId[] = ["inbox"], messageId?: string) {
    this.kind = kind;
    this.messageId = messageId;

    if (kind === "list") for (const folder of folders) this.folders.add(folder);
  }
}

const SIDEBAR: Preset = {
  id: "sidebar",
  label: "Sidebar",
  icon: ViewSidebarSvg,
  windows: ["nav", "list", "reader", "contact"],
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
 * The same windows, in four arrangements. The navigation is a sidebar,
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
      "The icons in the navigation open more windows, as many as you like.",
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

interface SavedPane {
  kind: Kind;
  folders: FolderId[];
  messageId: string | undefined;
}

function isKind(value: unknown): value is Kind {
  return KIND_IDS.includes(value as Kind);
}

function isFolder(value: unknown): value is FolderId {
  return FOLDER_IDS.includes(value as FolderId);
}

function savedPanes(): SavedPane[] | undefined {
  let saved: { windows?: unknown } | null;

  try {
    saved = JSON.parse(localStorage.getItem(STORAGE_KEY) ?? "null") as { windows?: unknown } | null;
  } catch {
    return;
  }

  if (!Array.isArray(saved?.windows)) return;

  const panes: SavedPane[] = [];

  for (const entry of saved.windows as unknown[]) {
    const { kind, folders, messageId } = (entry ?? {}) as {
      kind?: unknown;
      folders?: unknown;
      messageId?: unknown;
    };

    if (!isKind(kind)) continue;

    panes.push({
      kind,
      folders: Array.isArray(folders) ? folders.filter(isFolder) : ["inbox"],
      messageId: typeof messageId === "string" ? messageId : undefined,
    });
  }

  /**
   * Nothing to show is no layout, so the demo starts from a preset.
   */
  return panes.length ? panes : undefined;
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
  #drafts = 0;

  /**
   * A press in the navigation makes it the window with the focus, and a new window splits that one.
   * So a new window goes next to the last other window that had the focus.
   */
  #lastPane: Pane | undefined;

  windows = trackedArray<Pane>(this.restore() ?? this.start(firstPreset()));
  messages = trackedArray<Message>(MESSAGES.slice());
  starred = trackedSet<string>(["m1"]);
  archived = trackedSet<string>();

  /**
   * The message of the message window that had the focus last. The contact window shows its sender.
   */
  @tracked selectedId: string | undefined = "m1";

  /**
   * A new layout needs a new container, which reads the layout from storage once.
   */
  @tracked generation = 0;

  get generations() {
    return [this.generation];
  }

  get hasNav() {
    return this.windows.some((pane) => pane.kind === "nav");
  }

  matches = (message: Message, folder: FolderId) => {
    const archived = this.archived.has(message.id);

    switch (folder) {
      case "starred":
        return this.starred.has(message.id);
      case "archive":
        return archived;
      default:
        return message.folder === folder && !archived;
    }
  };

  countIn = (folder: FolderId) =>
    this.messages.filter((message) => this.matches(message, folder)).length;

  /**
   * The filters of a list add up: Inbox and Starred shows the messages in either one.
   * A list with no filters shows all the mail.
   */
  messagesFor = (pane: Pane) => {
    if (pane.folders.size === 0) return Array.from(this.messages);

    return this.messages.filter((message) => {
      for (const folder of pane.folders) if (this.matches(message, folder)) return true;

      return false;
    });
  };

  isFiltered = (pane: Pane, folder: FolderId) => (pane.folders.has(folder) ? "true" : "false");

  get selected() {
    return this.messages.find((message) => message.id === this.selectedId);
  }

  get week() {
    const counts = DAYS.map(() => 0);

    for (const message of this.messages) counts[message.day] = (counts[message.day] ?? 0) + 1;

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

    return this.messages.filter((message) => message.email === email);
  }

  messageOf = (pane: Pane) => this.messages.find((message) => message.id === pane.messageId);

  isOpen = (id: string) =>
    this.windows.some((pane) => pane.kind === "reader" && pane.messageId === id) ? "" : undefined;

  titleOf = (pane: Pane) => {
    switch (pane.kind) {
      case "list": {
        const labels = FOLDERS.filter((folder) => pane.folders.has(folder.id)).map(
          (folder) => folder.label,
        );

        return labels.length ? labels.join(", ") : "All mail";
      }
      case "draft":
        return `Draft ${pane.number}`;
      case "reader":
        return this.messageOf(pane)?.subject ?? KINDS.reader.title;
      default:
        return KINDS[pane.kind].title;
    }
  };

  isStarred = (id: string) => this.starred.has(id);

  toggleFilter = (pane: Pane, folder: FolderId) => {
    if (pane.folders.has(folder)) pane.folders.delete(folder);
    else pane.folders.add(folder);

    this.store();
  };

  /**
   * Each message opens in its own window. A message that is open already gets the focus.
   */
  openMessage = (list: Pane, id: string) => {
    this.selectedId = id;

    const open = this.windows.find((pane) => pane.kind === "reader" && pane.messageId === id);

    if (open) {
      this.#focus(open);

      return;
    }

    const reader = this.paneFor("reader", undefined, id);
    const nextTo =
      list.lastReader && this.windows.includes(list.lastReader) ? list.lastReader : list;

    list.lastReader = reader;
    this.#add(reader, nextTo);
  };

  toggleStar = (id: string) => {
    if (this.starred.has(id)) this.starred.delete(id);
    else this.starred.add(id);
  };

  archive = (pane: Pane, id: string) => {
    this.archived.add(id);
    this.close(pane);
  };

  edit = (pane: Pane, field: DraftField, event: Event) => {
    pane[field] = (event.target as HTMLInputElement | HTMLTextAreaElement).value;
  };

  saveDraft = (pane: Pane) => {
    const id = `d${pane.number}-${Date.now()}`;

    this.messages.push({
      id,
      from: "You",
      email: pane.to || "you@example.com",
      hue: 250,
      subject: pane.subject || "(No subject)",
      body: pane.body ? pane.body.split(/\n+/) : [],
      time: "Now",
      day: (new Date().getDay() + 6) % 7,
      folder: "drafts",
    });

    this.close(pane);
  };

  /**
   * Each call is a new window, even when one of the same kind is open.
   */
  open = (kind: Kind) => {
    this.#add(this.paneFor(kind));
  };

  /**
   * The container splits the window with the focus, so the focus goes to the window to split.
   */
  #add(pane: Pane, nextTo?: Pane) {
    const last =
      this.#lastPane && this.windows.includes(this.#lastPane) ? this.#lastPane : undefined;
    const target = nextTo ?? last ?? this.windows.find((open) => open.kind !== "nav");

    if (target) this.#focus(target);

    this.windows.push(pane);
    this.store();
  }

  #focus(pane: Pane) {
    document
      .querySelector<HTMLElement>(`.app-demo [data-pane-id="${pane.id}"] .nvp__window__close`)
      ?.focus({ preventScroll: true });
  }

  noteFocus = (pane: Pane) => {
    if (pane.kind === "nav") return;

    this.#lastPane = pane;

    if (pane.kind === "reader" && pane.messageId) this.selectedId = pane.messageId;
  };

  close = (pane: Pane) => {
    this.windows.splice(this.windows.indexOf(pane), 1);
    this.store();
  };

  usePreset = (preset: Preset) => {
    this.windows.splice(0, this.windows.length);

    for (const pane of this.start(preset)) this.windows.push(pane);

    this.generation++;
    this.store();
  };

  paneFor(kind: Kind, folders?: FolderId[], messageId?: string) {
    const pane = new Pane(kind, folders, messageId);

    if (kind === "draft") pane.number = ++this.#drafts;

    return pane;
  }

  restore() {
    return savedPanes()?.map(({ kind, folders, messageId }) =>
      this.paneFor(kind, folders, messageId),
    );
  }

  /**
   * The container reads its layout from storage when it renders.
   * If storage is blocked, the windows still open, in the default splits.
   */
  start(preset: Preset): Pane[] {
    try {
      localStorage.setItem(LAYOUT_KEY, JSON.stringify(preset.layout));
    } catch {
      /* The layout is only a start. */
    }

    const panes = preset.windows.map((kind) =>
      this.paneFor(kind, undefined, kind === "reader" ? "m1" : undefined),
    );
    const list = panes.find((pane) => pane.kind === "list");

    if (list) list.lastReader = panes.find((pane) => pane.kind === "reader");

    return panes;
  }

  store() {
    const windows = this.windows.map((pane) => ({
      kind: pane.kind,
      folders: Array.from(pane.folders),
      messageId: pane.messageId,
    }));

    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify({ windows }));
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
              <:start><preset.icon aria-hidden="true" /></:start>
              <:text>{{preset.label}}</:text>
            </Button>
          {{/each}}
        </div>

        {{#unless this.hasNav}}
          <Button @onClick={{fn this.open "nav"}}>
            <:start><WebAssetSvg aria-hidden="true" /></:start>
            <:text>Open Navigation</:text>
          </Button>
        {{/unless}}
      </div>

      {{#each this.generations key="@identity"}}
        <TileTree
          @tiles={{this.windows}}
          @storageKey={{LAYOUT_KEY}}
          @resizeLabel="Resize windows"
          class="app-demo__tiles"
          as |pane tile|
        >
          <Tile
            @title={{this.titleOf pane}}
            @decorations={{if (eq pane.kind "nav") false true}}
            @onClose={{fn this.close pane}}
            data-pane={{pane.kind}}
            data-pane-id={{pane.id}}
            {{windowShortcuts tile}}
            {{on "focusin" (fn this.noteFocus pane)}}
          >
            {{#if (eq pane.kind "nav")}}
              <div class="app-demo__pane"><nav class="app-demo__nav" aria-label="Open a window">
                  <span class="app-demo__brand">
                    <MailSvg aria-hidden="true" />
                    <span class="app-demo__label">Postbox</span>
                  </span>
                  <ul>
                    {{#each LAUNCHERS as |kind|}}
                      <li>
                        <button type="button" {{on "click" (fn this.open kind)}}>
                          {{#let (iconOf kind) as |KindIcon|}}
                            <KindIcon aria-hidden="true" />
                          {{/let}}
                          <span class="app-demo__label">{{titleOfKind kind}}</span>
                        </button>
                      </li>
                    {{/each}}
                  </ul>
                </nav></div>
            {{else if (eq pane.kind "list")}}
              <div class="app-demo__pane"><div class="app-demo__list">
                  <div class="app-demo__filters" role="group" aria-label="Filters">
                    {{#each FOLDERS as |folder|}}
                      <button
                        type="button"
                        aria-pressed={{this.isFiltered pane folder.id}}
                        {{on "click" (fn this.toggleFilter pane folder.id)}}
                      >
                        <folder.icon aria-hidden="true" />
                        <span class="app-demo__label">{{folder.label}}</span>
                        <span class="app-demo__count">{{this.countIn folder.id}}</span>
                      </button>
                    {{/each}}
                  </div>
                  {{#let (this.messagesFor pane) as |messages|}}
                    {{#if messages.length}}
                      <ul aria-label={{this.titleOf pane}}>
                        {{#each messages as |message|}}
                          <li>
                            <button
                              type="button"
                              data-open={{this.isOpen message.id}}
                              {{on "click" (fn this.openMessage pane message.id)}}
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
                      <p class="app-demo__empty">Nothing in {{this.titleOf pane}}.</p>
                    {{/if}}
                  {{/let}}
                </div></div>
            {{else if (eq pane.kind "reader")}}
              <div class="app-demo__pane"><article class="app-demo__reader">
                  {{#let (this.messageOf pane) as |message|}}
                    {{#if message}}
                      <header>
                        <h3>{{message.subject}}</h3>
                        <div class="app-demo__meta">
                          <Avatar @name={{message.from}} @hue={{message.hue}} />
                          <span>
                            <span class="app-demo__from">{{message.from}}</span>
                            <span class="app-demo__time">{{message.time}}</span>
                          </span>
                          <span class="app-demo__actions">
                            <Button
                              aria-pressed={{if (this.isStarred message.id) "true" "false"}}
                              @onClick={{fn this.toggleStar message.id}}
                            >
                              <:start>
                                {{#if (this.isStarred message.id)}}
                                  <StarFillSvg aria-hidden="true" />
                                {{else}}
                                  <StarSvg aria-hidden="true" />
                                {{/if}}
                              </:start>
                              <:text>Star</:text>
                            </Button>
                            <Button @onClick={{fn this.archive pane message.id}}>
                              <:start><ArchiveSvg aria-hidden="true" /></:start>
                              <:text>Archive</:text>
                            </Button>
                          </span>
                        </div>
                      </header>
                      <div class="app-demo__body">
                        {{#each message.body as |paragraph|}}
                          <p>{{paragraph}}</p>
                        {{/each}}
                      </div>
                    {{else}}
                      <p class="app-demo__empty">This message is gone.</p>
                    {{/if}}
                  {{/let}}
                </article></div>
            {{else if (eq pane.kind "contact")}}
              <div class="app-demo__pane"><section class="app-demo__contact">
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
            {{else if (eq pane.kind "draft")}}
              <div class="app-demo__pane"><div class="app-demo__draft">
                  <label>
                    <span>To</span>
                    <input type="email" value={{pane.to}} {{on "input" (fn this.edit pane "to")}} />
                  </label>
                  <label>
                    <span>Subject</span>
                    <input value={{pane.subject}} {{on "input" (fn this.edit pane "subject")}} />
                  </label>
                  <label class="app-demo__draft-body">
                    <span>Message</span>
                    <textarea
                      value={{pane.body}}
                      {{on "input" (fn this.edit pane "body")}}
                    ></textarea>
                  </label>
                  <div class="app-demo__draft-actions">
                    <Button @onClick={{fn this.saveDraft pane}}>
                      <:start><DraftSvg aria-hidden="true" /></:start>
                      <:text>Save to Drafts</:text>
                    </Button>
                  </div>
                </div></div>
            {{else}}
              <div class="app-demo__pane"><section class="app-demo__stats">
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
          </Tile>
        </TileTree>
      {{/each}}
    </div>
  </template>
}

function iconOf(kind: Kind) {
  return KINDS[kind].icon;
}

function titleOfKind(kind: Kind) {
  return KINDS[kind].title;
}
