import "../variables.css";
import "../focus.css";
import "./styles.css";

import Component from "@glimmer/component";
import { cached, tracked } from "@glimmer/tracking";
import { uniqueId } from "@ember/helper";
import { trackedSet } from "@ember/reactive/collections";
import { renderSettled } from "@ember/renderer";
import { htmlSafe } from "@ember/template";
import { buildWaiter } from "@ember/test-waiters";

import ChevronRightSvg from "@material-symbols/svg-600/outlined/chevron_right.svg";
import CloseSvg from "@material-symbols/svg-600/outlined/close.svg";
import EditOutlineSvg from "@material-symbols/svg-600/outlined/edit.svg";
import NoteAddOutlineSvg from "@material-symbols/svg-600/outlined/note_add.svg";
import UploadSvg from "@material-symbols/svg-600/outlined/upload.svg";
import { modifier } from "ember-modifier";
import { getTabsterAttribute, MoverDirections } from "tabster";

import { Icon } from "../-private/icon.gts";
import { InlineConfirmButton } from "../inline-confirm-button.gts";
import { buildTree, toInfo } from "./entries.ts";

import type { FileTreeEntry, TreeNode } from "./entries.ts";
import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The `<nav>` around the tree.
   */
  Element: HTMLElement;
  Args: {
    /**
     * The files, as paths or as `FileTreeInfo` objects.
     * A `/` in a path makes a folder:
     * `src/app.js` shows the file `app.js` in the folder `src`.
     */
    files: readonly FileTreeEntry[];

    /**
     * The accessible name of the tree, and the text above it.
     * Default: "Files".
     */
    label?: string;

    /**
     * The path of the open file. It shows as the current file.
     */
    current?: string;

    /**
     * Called with the path of the file that the user clicked.
     */
    onOpen?: (path: string) => void;

    /**
     * Shows the "New file" button.
     *
     * Called with the name that the user typed.
     * Return a problem, such as "That name is taken", to keep the name field open
     * and show the problem. Return nothing when the file was added.
     */
    onAdd?: (path: string) => string | undefined;

    /**
     * Shows a rename button on each file. A double click on a file also renames it.
     *
     * Return a problem to keep the name field open and show the problem.
     */
    onRename?: (from: string, to: string) => string | undefined;

    /**
     * Shows a delete button on each file. The user confirms first.
     */
    onRemove?: (path: string) => unknown;

    /**
     * Shows the "Import files" button, and takes files dropped on the tree.
     *
     * Return a problem, such as "app.js is already in the project", to show it.
     */
    onImport?: (files: File[]) => string | undefined | Promise<string | undefined>;

    /**
     * The text in the name field when the user adds a file.
     * Default: an empty field.
     */
    newFileName?: string;
  };
  Blocks: {
    /**
     * Shows after the name of each file, for example a tag such as "entry".
     */
    badge: [path: string];

    /**
     * Shows below the tree, for example a hint about how to add files.
     */
    footer: [];
  };
}

/**
 * Tabster (set up by `setupTabster` from ember-primitives) moves the focus.
 * The list is one tab stop. Tab comes back to the row that had the focus last,
 * or to the current file.
 *
 * The grid direction moves Up and Down between rows,
 * and Left and Right between the buttons of one row.
 */
const ROWS = getTabsterAttribute(
  { mover: { direction: MoverDirections.Grid, memorizeCurrent: true } },
  true,
);

const DEFAULT_ROW = getTabsterAttribute({ focusable: { isDefault: true } }, true);

/**
 * The arrow keys move the caret in the name field, not the focus.
 */
const TYPING = getTabsterAttribute(
  {
    focusable: {
      ignoreKeydown: {
        ArrowUp: true,
        ArrowDown: true,
        ArrowLeft: true,
        ArrowRight: true,
        Home: true,
        End: true,
        PageUp: true,
        PageDown: true,
      },
    },
  },
  true,
);

const ROW_BUTTON = ".nvp__file-tree__file, .nvp__file-tree__folder";

/**
 * Tests wait for the focus to move after a rename, a new file, or a delete.
 */
const refocusing = buildWaiter("nvp.ui:file-tree-refocus");

const focusAndSelectName = modifier((input: HTMLInputElement) => {
  input.focus();

  const dot = input.value.lastIndexOf(".");
  const slash = input.value.lastIndexOf("/") + 1;

  input.setSelectionRange(slash, dot > slash ? dot : input.value.length);
});

interface NameFormSignature {
  Args: {
    label: string;
    initial?: string;
    save: (name: string) => string | undefined;
    /**
     * The field lost the focus. The focus stays where it went.
     */
    cancel: () => void;
    /**
     * The user pressed Escape. The focus goes back to what opened the field.
     */
    escape: () => void;
  };
}

class NameForm extends Component<NameFormSignature> {
  @tracked problem: string | undefined;

  /**
   * Read once. A change to `@files` while the field is open
   * would otherwise write over what the user typed.
   */
  initial = this.args.initial;

  handleSubmit = (event: SubmitEvent) => {
    event.preventDefault();

    const name = new FormData(event.currentTarget as HTMLFormElement).get("name");

    this.problem = this.args.save(typeof name === "string" ? name.trim() : "");
  };

  handleKey = (event: KeyboardEvent) => {
    if (event.key !== "Escape") return;

    event.stopPropagation();
    this.args.escape();
  };

  <template>
    {{#let (uniqueId) as |problemId|}}
      <form class="nvp__file-tree__form" {{on "submit" this.handleSubmit}}>
        <input
          name="name"
          aria-label={{@label}}
          aria-invalid={{if this.problem "true"}}
          aria-describedby={{if this.problem problemId}}
          value={{this.initial}}
          autocomplete="off"
          spellcheck="false"
          data-tabster={{TYPING}}
          {{focusAndSelectName}}
          {{on "keydown" this.handleKey}}
          {{on "blur" @cancel}}
        />
        {{#if this.problem}}
          <p id={{problemId}} class="nvp__file-tree__problem" role="alert">{{this.problem}}</p>
        {{/if}}
      </form>
    {{/let}}
  </template>
}

const depthStyle = (depth: number) => htmlSafe(`--file-tree-depth: ${depth}`);

const next = (depth: number) => depth + 1;

interface FileRowSignature {
  Args: {
    tree: FileTree;
    path: string;
    name: string;
    depth: number;
    parent?: string;
    pinned?: boolean;
  };
  Blocks: {
    badge: [path: string];
  };
}

const FileRow: TOC<FileRowSignature> = <template>
  <li class="nvp__file-tree__item" style={{depthStyle @depth}}>
    {{#if (@tree.isRenaming @path)}}
      <NameForm
        @label="New name for {{@path}}"
        @initial={{@path}}
        @save={{@tree.renameTo}}
        @cancel={{@tree.stopRenaming}}
        @escape={{@tree.escapeRenaming}}
      />
    {{else}}
      <button
        type="button"
        class="nvp__file-tree__file"
        aria-current={{if (@tree.isCurrent @path) "true"}}
        data-path={{@path}}
        data-parent={{@parent}}
        data-tabster={{if (@tree.isCurrent @path) DEFAULT_ROW}}
        {{on "click" (fn @tree.open @path)}}
        {{on "dblclick" (fn @tree.startRenaming @path @pinned)}}
        {{on "keydown" @tree.handleRowKey}}
      >
        <span class="nvp__file-tree__name">{{@name}}</span>
        {{yield @path to="badge"}}
      </button>

      {{#unless @pinned}}
        {{#if @tree.args.onRename}}
          <button
            type="button"
            class="nvp__file-tree__action"
            aria-label="Rename {{@path}}"
            title="Rename {{@path}}"
            {{on "click" (fn @tree.startRenaming @path false)}}
          ><Icon @svg={{EditOutlineSvg}} /></button>
        {{/if}}
        {{#if @tree.args.onRemove}}
          <InlineConfirmButton
            @label="Delete {{@path}}"
            @confirmLabel="Delete"
            @variant="bare"
            @onConfirm={{fn @tree.remove @path}}
            class="nvp__file-tree__action"
            title="Delete {{@path}}"
          ><Icon @svg={{CloseSvg}} /></InlineConfirmButton>
        {{/if}}
      {{/unless}}
    {{/if}}
  </li>
</template>;

interface LevelSignature {
  Args: {
    tree: FileTree;
    nodes: TreeNode[];
    depth: number;
    parent?: string;
  };
  Blocks: {
    badge: [path: string];
  };
}

/**
 * One folder level. A folder renders the next level in a list inside its item,
 * so screen readers announce the depth of each row.
 * Native nested lists, as the APG suggests for a navigation tree:
 * a `treeitem` could not hold the rename and delete buttons of a row.
 *
 * `buildTree` makes new nodes on every change to `@files`,
 * so the rows are keyed by path. Otherwise every row renders again,
 * and an open name field or delete confirm step closes.
 */
const Level: TOC<LevelSignature> = <template>
  {{#each @nodes key="path" as |node|}}
    {{#if (eq node.kind "folder")}}
      <li class="nvp__file-tree__folder-item">
        <div class="nvp__file-tree__item" style={{depthStyle @depth}}>
          <button
            type="button"
            class="nvp__file-tree__folder"
            aria-expanded={{if (@tree.isCollapsed node.path) "false" "true"}}
            data-path={{node.path}}
            data-parent={{@parent}}
            {{on "click" (fn @tree.toggle node.path)}}
            {{on "keydown" @tree.handleRowKey}}
          >
            <span class="nvp__file-tree__chevron"><Icon @svg={{ChevronRightSvg}} /></span>
            <span class="nvp__file-tree__name">{{node.name}}</span>
          </button>
        </div>
        {{#unless (@tree.isCollapsed node.path)}}
          <ul class="nvp__file-tree__group">
            <Level
              @tree={{@tree}}
              @nodes={{node.children}}
              @depth={{next @depth}}
              @parent={{node.path}}
            >
              <:badge as |path|>{{yield path to="badge"}}</:badge>
            </Level>
          </ul>
        {{/unless}}
      </li>
    {{else}}
      <FileRow
        @tree={{@tree}}
        @path={{node.path}}
        @name={{node.name}}
        @depth={{@depth}}
        @parent={{@parent}}
      >
        <:badge as |path|>{{yield path to="badge"}}</:badge>
      </FileRow>
    {{/if}}
  {{/each}}
</template>;

/**
 * A list of the files of a project, with folders.
 * Each `@on…` argument adds the action that goes with it.
 */
export class FileTree extends Component<Signature> {
  @tracked isAdding = false;
  @tracked renaming: string | undefined;
  @tracked importProblem: string | undefined;
  @tracked isDropTarget = false;

  collapsed = trackedSet<string>();

  nav: HTMLElement | undefined;

  registerNav = modifier((element: HTMLElement) => {
    this.nav = element;
  });

  /**
   * The render removes the focused name field or row, and the focus falls to the page.
   * After the render, the focus goes to the element that `find` returns,
   * unless the user already moved the focus somewhere else.
   */
  focusAfterRender(wait: unknown, find: () => HTMLElement | null | undefined) {
    const token = refocusing.beginAsync();

    void Promise.resolve(wait)
      .then(() => renderSettled())
      .then(
        () => {
          const target = find();
          const active = document.activeElement;

          if (target?.isConnected && (!active || active === document.body)) target.focus();
        },
        () => {},
      )
      .finally(() => refocusing.endAsync(token));
  }

  rowButton(path: string) {
    return this.nav?.querySelector<HTMLElement>(
      `.nvp__file-tree__file[data-path="${CSS.escape(path)}"]`,
    );
  }

  get label() {
    return this.args.label ?? "Files";
  }

  @cached
  get files() {
    return this.args.files.map(toInfo);
  }

  get pinned() {
    return this.files.filter((file) => file.pinned).map((file) => file.path);
  }

  get tree() {
    return buildTree(this.files.filter((file) => !file.pinned).map((file) => file.path));
  }

  isCurrent = (path: string) => this.args.current === path;

  isRenaming = (path: string) => this.renaming === path;

  isCollapsed = (path: string) => this.collapsed.has(path);

  toggle = (path: string) => {
    if (this.collapsed.has(path)) {
      this.collapsed.delete(path);
    } else {
      this.collapsed.add(path);
    }
  };

  /**
   * Left and Right on a row follow the APG tree view:
   * Right opens a folder and Left closes it.
   * Left on a file or on a closed folder goes to the folder above it.
   * Tabster finds no button to the side of these rows, so it does not move the focus.
   */
  handleRowKey = (event: KeyboardEvent) => {
    if (event.key !== "ArrowLeft" && event.key !== "ArrowRight") return;

    const row = event.currentTarget as HTMLElement;
    const path = row.dataset["path"];
    const isFolder = row.matches(".nvp__file-tree__folder");

    if (path === undefined) return;

    if (event.key === "ArrowRight") {
      if (isFolder && this.collapsed.has(path)) {
        event.preventDefault();
        this.collapsed.delete(path);
      }

      return;
    }

    event.preventDefault();

    if (isFolder && !this.collapsed.has(path)) {
      this.collapsed.add(path);

      return;
    }

    const parent = row.dataset["parent"];

    if (parent === undefined) return;

    row
      .closest(".nvp__file-tree__list")
      ?.querySelector<HTMLElement>(`.nvp__file-tree__folder[data-path="${CSS.escape(parent)}"]`)
      ?.focus();
  };

  open = (path: string) => {
    this.args.onOpen?.(path);
  };

  startAdding = () => {
    this.renaming = undefined;
    this.isAdding = true;
  };

  /**
   * The name field fires blur when it leaves the page after a save,
   * so this does not write when the field is already closed.
   */
  stopAdding = () => {
    if (this.isAdding) this.isAdding = false;
  };

  escapeAdding = () => {
    this.stopAdding();
    this.focusAfterRender(undefined, () =>
      this.nav?.querySelector<HTMLElement>("[data-file-tree-add]"),
    );
  };

  add = (name: string) => {
    const problem = this.args.onAdd?.(name);

    if (!problem) {
      this.isAdding = false;
      this.focusAfterRender(undefined, () => this.rowButton(name));
    }

    return problem;
  };

  startRenaming = (path: string, pinned?: boolean) => {
    if (pinned || !this.args.onRename) return;

    this.isAdding = false;
    this.renaming = path;
  };

  stopRenaming = () => {
    if (this.renaming !== undefined) this.renaming = undefined;
  };

  escapeRenaming = () => {
    const path = this.renaming;

    this.stopRenaming();

    if (path !== undefined) this.focusAfterRender(undefined, () => this.rowButton(path));
  };

  renameTo = (to: string) => {
    const from = this.renaming;

    if (from === undefined) return;

    if (to === from) {
      this.renaming = undefined;
      this.focusAfterRender(undefined, () => this.rowButton(from));

      return;
    }

    const problem = this.args.onRename?.(from, to);

    if (!problem) {
      this.renaming = undefined;
      this.focusAfterRender(undefined, () => this.rowButton(to));
    }

    return problem;
  };

  /**
   * The focus goes to the next row, or else to the row before.
   * They are found before the delete, while the row is still on the page.
   */
  remove = (path: string) => {
    const rows = Array.from(this.nav?.querySelectorAll<HTMLElement>(ROW_BUTTON) ?? []);
    const index = rows.indexOf(this.rowButton(path) as HTMLElement);
    const after = index === -1 ? undefined : (rows[index + 1] ?? rows[index - 1]);
    const result = this.args.onRemove?.(path);

    this.focusAfterRender(result, () => after);

    return result;
  };

  importFiles = async (files: File[]) => {
    if (!this.args.onImport || files.length === 0) return;

    this.importProblem = (await this.args.onImport(files)) || undefined;
  };

  handleImport = async (event: Event) => {
    const input = event.currentTarget as HTMLInputElement;

    await this.importFiles(Array.from(input.files ?? []));
    input.value = "";
  };

  handleDragOver = (event: DragEvent) => {
    if (!this.args.onImport) return;
    if (!event.dataTransfer?.types.includes("Files")) return;

    event.preventDefault();
    this.isDropTarget = true;
  };

  handleDragLeave = (event: DragEvent) => {
    const nav = event.currentTarget as HTMLElement;

    if (nav.contains(event.relatedTarget as Node | null)) return;

    this.isDropTarget = false;
  };

  handleDrop = async (event: DragEvent) => {
    if (!this.args.onImport) return;

    event.preventDefault();
    this.isDropTarget = false;
    await this.importFiles(Array.from(event.dataTransfer?.files ?? []));
  };

  <template>
    <nav
      class="nvp__file-tree"
      aria-label={{this.label}}
      data-drop-target={{if this.isDropTarget "true"}}
      {{this.registerNav}}
      {{on "dragover" this.handleDragOver}}
      {{on "dragleave" this.handleDragLeave}}
      {{on "drop" this.handleDrop}}
      ...attributes
    >
      <header class="nvp__file-tree__header">
        <span class="nvp__file-tree__label">{{this.label}}</span>
        <span class="nvp__file-tree__actions">
          {{#if @onAdd}}
            <button
              type="button"
              class="nvp__file-tree__action"
              aria-label="New file"
              title="New file"
              data-file-tree-add
              {{on "click" this.startAdding}}
            ><Icon @svg={{NoteAddOutlineSvg}} /></button>
          {{/if}}
          {{#if @onImport}}
            <label class="nvp__file-tree__action" title="Import files">
              <Icon @svg={{UploadSvg}} />
              <span class="nvp__file-tree__hidden">Import files</span>
              <input
                type="file"
                multiple
                class="nvp__file-tree__hidden"
                data-file-tree-import
                {{on "change" this.handleImport}}
              />
            </label>
          {{/if}}
        </span>
      </header>

      <ul class="nvp__file-tree__list" data-tabster={{ROWS}}>
        {{#each this.pinned as |path|}}
          <FileRow @tree={{this}} @path={{path}} @name={{path}} @depth={{0}} @pinned={{true}}>
            <:badge as |p|>{{yield p to="badge"}}</:badge>
          </FileRow>
        {{/each}}

        <Level @tree={{this}} @nodes={{this.tree}} @depth={{0}}>
          <:badge as |p|>{{yield p to="badge"}}</:badge>
        </Level>

        {{#if this.isAdding}}
          <li class="nvp__file-tree__item" style={{depthStyle 0}}>
            <NameForm
              @label="New file name"
              @initial={{@newFileName}}
              @save={{this.add}}
              @cancel={{this.stopAdding}}
              @escape={{this.escapeAdding}}
            />
          </li>
        {{/if}}
      </ul>

      {{#if this.importProblem}}
        <p class="nvp__file-tree__problem" role="alert">{{this.importProblem}}</p>
      {{/if}}

      {{#if (has-block "footer")}}
        <footer class="nvp__file-tree__footer">{{yield to="footer"}}</footer>
      {{/if}}
    </nav>
  </template>
}
