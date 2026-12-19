import "./styles.css"
import '../../variables-goOgJf2v.js';
import '../../focus-C7z7jBjO.js';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { uniqueId } from '@ember/helper';
import { trackedSet } from '@ember/reactive/collections';
import { htmlSafe } from '@ember/template';
import ChevronRightSvg from '@material-symbols/svg-600/outlined/chevron_right.svg';
import CloseSvg from '@material-symbols/svg-600/outlined/close.svg';
import EditOutlineSvg from '@material-symbols/svg-600/outlined/edit.svg';
import NoteAddOutlineSvg from '@material-symbols/svg-600/outlined/note_add.svg';
import UploadSvg from '@material-symbols/svg-600/outlined/upload.svg';
import { modifier } from 'ember-modifier';
import { getTabsterAttribute, MoverDirections } from 'tabster';
import { Icon } from '../-private/icon.js';
import { InlineConfirmButton } from '../inline-confirm-button.js';
import { toInfo, buildTree } from './entries.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';
import { g, i } from 'decorator-transforms/runtime';

;

/**
 * Tabster (set up by `setupTabster` from ember-primitives) moves the focus.
 * The list is one tab stop. Tab comes back to the row that had the focus last,
 * or to the current file.
 *
 * The grid direction moves Up and Down between rows,
 * and Left and Right between the buttons of one row.
 */
const ROWS = getTabsterAttribute({
  mover: {
    direction: MoverDirections.Grid,
    memorizeCurrent: true
  }
}, true);
const DEFAULT_ROW = getTabsterAttribute({
  focusable: {
    isDefault: true
  }
}, true);
/**
 * The arrow keys move the caret in the name field, not the focus.
 */
const TYPING = getTabsterAttribute({
  focusable: {
    ignoreKeydown: {
      ArrowUp: true,
      ArrowDown: true,
      ArrowLeft: true,
      ArrowRight: true,
      Home: true,
      End: true,
      PageUp: true,
      PageDown: true
    }
  }
}, true);
const focusAndSelectName = modifier(input => {
  input.focus();
  const dot = input.value.lastIndexOf(".");
  const slash = input.value.lastIndexOf("/") + 1;
  input.setSelectionRange(slash, dot > slash ? dot : input.value.length);
});
class NameForm extends Component {
  static {
    g(this.prototype, "problem", [tracked]);
  }
  #problem = (i(this, "problem"), void 0);
  handleSubmit = event => {
    event.preventDefault();
    const name = new FormData(event.currentTarget).get("name");
    this.problem = this.args.save(typeof name === "string" ? name.trim() : "");
  };
  handleKey = event => {
    if (event.key !== "Escape") return;
    event.stopPropagation();
    this.args.cancel();
  };
  static {
    setComponentTemplate(precompileTemplate("{{#let (uniqueId) as |problemId|}}\n  <form class=\"nvp__file-tree__form\" {{on \"submit\" this.handleSubmit}}>\n    <input name=\"name\" aria-label={{@label}} aria-invalid={{if this.problem \"true\"}} aria-describedby={{if this.problem problemId}} value={{@initial}} autocomplete=\"off\" spellcheck=\"false\" data-tabster={{TYPING}} {{focusAndSelectName}} {{on \"keydown\" this.handleKey}} {{on \"blur\" @cancel}} />\n    {{#if this.problem}}\n      <p id={{problemId}} class=\"nvp__file-tree__problem\" role=\"alert\">{{this.problem}}</p>\n    {{/if}}\n  </form>\n{{/let}}", {
      strictMode: true,
      scope: () => ({
        uniqueId,
        TYPING,
        focusAndSelectName
      })
    }), this);
  }
}
const depthStyle = depth => htmlSafe(`--file-tree-depth: ${depth}`);
const next = depth => depth + 1;
const FileRow = setComponentTemplate(precompileTemplate("<li class=\"nvp__file-tree__item\" style={{depthStyle @depth}}>\n  {{#if (@tree.isRenaming @path)}}\n    <NameForm @label=\"New name for {{@path}}\" @initial={{@path}} @save={{@tree.renameTo}} @cancel={{@tree.stopRenaming}} />\n  {{else}}\n    <button type=\"button\" class=\"nvp__file-tree__file\" aria-current={{if (@tree.isCurrent @path) \"true\"}} data-path={{@path}} data-parent={{@parent}} data-tabster={{if (@tree.isCurrent @path) DEFAULT_ROW}} {{on \"click\" (fn @tree.open @path)}} {{on \"dblclick\" (fn @tree.startRenaming @path @pinned)}} {{on \"keydown\" @tree.handleRowKey}}>\n      <span class=\"nvp__file-tree__name\">{{@name}}</span>\n      {{yield @path to=\"badge\"}}\n    </button>\n\n    {{#unless @pinned}}\n      {{#if @tree.args.onRename}}\n        <button type=\"button\" class=\"nvp__file-tree__action\" aria-label=\"Rename {{@path}}\" title=\"Rename {{@path}}\" {{on \"click\" (fn @tree.startRenaming @path false)}}><Icon @svg={{EditOutlineSvg}} /></button>\n      {{/if}}\n      {{#if @tree.args.onRemove}}\n        <InlineConfirmButton @label=\"Delete {{@path}}\" @confirmLabel=\"Delete\" @variant=\"bare\" @onConfirm={{fn @tree.remove @path}} class=\"nvp__file-tree__action\" title=\"Delete {{@path}}\"><Icon @svg={{CloseSvg}} /></InlineConfirmButton>\n      {{/if}}\n    {{/unless}}\n  {{/if}}\n</li>", {
  strictMode: true,
  scope: () => ({
    depthStyle,
    NameForm,
    DEFAULT_ROW,
    Icon,
    EditOutlineSvg,
    InlineConfirmButton,
    CloseSvg
  })
}), templateOnly());
/**
 * One folder level. A folder renders the next level inside it.
 */
const Level = setComponentTemplate(precompileTemplate("{{#each @nodes as |node|}}\n  {{#if (eq node.kind \"folder\")}}\n    <li class=\"nvp__file-tree__item nvp__file-tree__folder-item\" style={{depthStyle @depth}}>\n      <button type=\"button\" class=\"nvp__file-tree__folder\" aria-expanded={{if (@tree.isCollapsed node.path) \"false\" \"true\"}} data-path={{node.path}} data-parent={{@parent}} {{on \"click\" (fn @tree.toggle node.path)}} {{on \"keydown\" @tree.handleRowKey}}>\n        <span class=\"nvp__file-tree__chevron\"><Icon @svg={{ChevronRightSvg}} /></span>\n        <span class=\"nvp__file-tree__name\">{{node.name}}</span>\n      </button>\n    </li>\n    {{#unless (@tree.isCollapsed node.path)}}\n      <Level @tree={{@tree}} @nodes={{node.children}} @depth={{next @depth}} @parent={{node.path}}>\n        <:badge as |path|>{{yield path to=\"badge\"}}</:badge>\n      </Level>\n    {{/unless}}\n  {{else}}\n    <FileRow @tree={{@tree}} @path={{node.path}} @name={{node.name}} @depth={{@depth}} @parent={{@parent}}>\n      <:badge as |path|>{{yield path to=\"badge\"}}</:badge>\n    </FileRow>\n  {{/if}}\n{{/each}}", {
  strictMode: true,
  scope: () => ({
    depthStyle,
    Icon,
    ChevronRightSvg,
    Level,
    next,
    FileRow
  })
}), templateOnly());
/**
 * A list of the files of a project, with folders.
 * Each `@on…` argument adds the action that goes with it.
 */
class FileTree extends Component {
  static {
    g(this.prototype, "isAdding", [tracked], function () {
      return false;
    });
  }
  #isAdding = (i(this, "isAdding"), void 0);
  static {
    g(this.prototype, "renaming", [tracked]);
  }
  #renaming = (i(this, "renaming"), void 0);
  static {
    g(this.prototype, "importProblem", [tracked]);
  }
  #importProblem = (i(this, "importProblem"), void 0);
  static {
    g(this.prototype, "isDropTarget", [tracked], function () {
      return false;
    });
  }
  #isDropTarget = (i(this, "isDropTarget"), void 0);
  collapsed = trackedSet();
  get label() {
    return this.args.label ?? "Files";
  }
  get files() {
    return this.args.files.map(toInfo);
  }
  get pinned() {
    return this.files.filter(file => file.pinned).map(file => file.path);
  }
  get tree() {
    return buildTree(this.files.filter(file => !file.pinned).map(file => file.path));
  }
  isCurrent = path => this.args.current === path;
  isRenaming = path => this.renaming === path;
  isCollapsed = path => this.collapsed.has(path);
  toggle = path => {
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
  handleRowKey = event => {
    if (event.key !== "ArrowLeft" && event.key !== "ArrowRight") return;
    const row = event.currentTarget;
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
    row.closest(".nvp__file-tree__list")?.querySelector(`.nvp__file-tree__folder[data-path="${CSS.escape(parent)}"]`)?.focus();
  };
  open = path => {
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
  add = name => {
    const problem = this.args.onAdd?.(name);
    if (!problem) this.isAdding = false;
    return problem;
  };
  startRenaming = (path, pinned) => {
    if (pinned || !this.args.onRename) return;
    this.isAdding = false;
    this.renaming = path;
  };
  stopRenaming = () => {
    if (this.renaming !== undefined) this.renaming = undefined;
  };
  renameTo = to => {
    const from = this.renaming;
    if (from === undefined) return;
    if (to === from) {
      this.renaming = undefined;
      return;
    }
    const problem = this.args.onRename?.(from, to);
    if (!problem) this.renaming = undefined;
    return problem;
  };
  remove = path => this.args.onRemove?.(path);
  importFiles = async files => {
    if (!this.args.onImport || files.length === 0) return;
    this.importProblem = (await this.args.onImport(files)) || undefined;
  };
  handleImport = async event => {
    const input = event.currentTarget;
    await this.importFiles(Array.from(input.files ?? []));
    input.value = "";
  };
  handleDragOver = event => {
    if (!this.args.onImport) return;
    if (!event.dataTransfer?.types.includes("Files")) return;
    event.preventDefault();
    this.isDropTarget = true;
  };
  handleDragLeave = event => {
    const nav = event.currentTarget;
    if (nav.contains(event.relatedTarget)) return;
    this.isDropTarget = false;
  };
  handleDrop = async event => {
    if (!this.args.onImport) return;
    event.preventDefault();
    this.isDropTarget = false;
    await this.importFiles(Array.from(event.dataTransfer?.files ?? []));
  };
  static {
    setComponentTemplate(precompileTemplate("<nav class=\"nvp__file-tree\" aria-label={{this.label}} data-drop-target={{if this.isDropTarget \"true\"}} {{on \"dragover\" this.handleDragOver}} {{on \"dragleave\" this.handleDragLeave}} {{on \"drop\" this.handleDrop}} ...attributes>\n  <header class=\"nvp__file-tree__header\">\n    <span class=\"nvp__file-tree__label\">{{this.label}}</span>\n    <span class=\"nvp__file-tree__actions\">\n      {{#if @onAdd}}\n        <button type=\"button\" class=\"nvp__file-tree__action\" aria-label=\"New file\" title=\"New file\" data-file-tree-add {{on \"click\" this.startAdding}}><Icon @svg={{NoteAddOutlineSvg}} /></button>\n      {{/if}}\n      {{#if @onImport}}\n        <label class=\"nvp__file-tree__action\" title=\"Import files\">\n          <Icon @svg={{UploadSvg}} />\n          <span class=\"nvp__file-tree__hidden\">Import files</span>\n          <input type=\"file\" multiple class=\"nvp__file-tree__hidden\" data-file-tree-import {{on \"change\" this.handleImport}} />\n        </label>\n      {{/if}}\n    </span>\n  </header>\n\n  <ul class=\"nvp__file-tree__list\" data-tabster={{ROWS}}>\n    {{#each this.pinned as |path|}}\n      <FileRow @tree={{this}} @path={{path}} @name={{path}} @depth={{0}} @pinned={{true}}>\n        <:badge as |p|>{{yield p to=\"badge\"}}</:badge>\n      </FileRow>\n    {{/each}}\n\n    <Level @tree={{this}} @nodes={{this.tree}} @depth={{0}}>\n      <:badge as |p|>{{yield p to=\"badge\"}}</:badge>\n    </Level>\n\n    {{#if this.isAdding}}\n      <li class=\"nvp__file-tree__item\" style={{depthStyle 0}}>\n        <NameForm @label=\"New file name\" @initial={{@newFileName}} @save={{this.add}} @cancel={{this.stopAdding}} />\n      </li>\n    {{/if}}\n  </ul>\n\n  {{#if this.importProblem}}\n    <p class=\"nvp__file-tree__problem\" role=\"alert\">{{this.importProblem}}</p>\n  {{/if}}\n\n  {{#if (has-block \"footer\")}}\n    <footer class=\"nvp__file-tree__footer\">{{yield to=\"footer\"}}</footer>\n  {{/if}}\n</nav>", {
      strictMode: true,
      scope: () => ({
        Icon,
        NoteAddOutlineSvg,
        UploadSvg,
        ROWS,
        FileRow,
        Level,
        depthStyle,
        NameForm
      })
    }), this);
  }
}

export { FileTree };
//# sourceMappingURL=component.js.map
