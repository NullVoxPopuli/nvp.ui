# Icons

nvp.ui uses [Material Symbols](https://fonts.google.com/icons), from the [`@material-symbols/svg-600`](https://www.npmjs.com/package/@material-symbols/svg-600) package.
Use the same icons in your app, so that your icons look like the icons in the components.
To set up the import of `.svg` files, see [Set up](/Docs/1-get-started/intro#icons).

```bash
pnpm add @material-symbols/svg-600
```

Each `.svg` import is a component:

```gjs
import Close from "@material-symbols/svg-600/outlined/close.svg";

<template>
  <button type="button" aria-label="Close">
    <Close width="1em" height="1em" fill="currentColor" aria-hidden="true" />
  </button>
</template>
```

The files have no size and no color, so give each icon these attributes:

- `width="1em" height="1em"` makes the icon as big as the text.
- `fill="currentColor"` gives the icon the text color.
- `aria-hidden="true"` hides the icon from screen readers. The button or the text next to the icon gives the meaning.

## Which file

Each icon has three styles: `outlined`, `rounded`, and `sharp`.
nvp.ui uses `outlined`.
A name that ends in `-fill` is the filled version of the icon.
Use it for an icon that is mostly a solid shape at small sizes, such as `person-fill` and `light_mode-fill`.

Weight 600 at the 48px design size has the same stroke width as weight 400 at 24px.
So the icons stay clear at text size.

Find more icons at [fonts.google.com/icons](https://fonts.google.com/icons). The file name is the icon name.

## Recommendations

These are the icons that nvp.ui and this site use, and good matches for other common actions.
Click a file name to copy it.

```gjs live no-shadow
import Add from "@material-symbols/svg-600/outlined/add.svg";
import AccountTree from "@material-symbols/svg-600/outlined/account_tree.svg";
import ArrowBack from "@material-symbols/svg-600/outlined/arrow_back.svg";
import ArrowDownward from "@material-symbols/svg-600/outlined/arrow_downward.svg";
import ArrowDropDown from "@material-symbols/svg-600/outlined/arrow_drop_down.svg";
import ArrowForward from "@material-symbols/svg-600/outlined/arrow_forward.svg";
import ArrowUpward from "@material-symbols/svg-600/outlined/arrow_upward.svg";
import Check from "@material-symbols/svg-600/outlined/check.svg";
import CheckCircle from "@material-symbols/svg-600/outlined/check_circle.svg";
import ChevronLeft from "@material-symbols/svg-600/outlined/chevron_left.svg";
import ChevronRight from "@material-symbols/svg-600/outlined/chevron_right.svg";
import Close from "@material-symbols/svg-600/outlined/close.svg";
import Code from "@material-symbols/svg-600/outlined/code.svg";
import CodeOff from "@material-symbols/svg-600/outlined/code_off.svg";
import ContentCopy from "@material-symbols/svg-600/outlined/content_copy.svg";
import CropSquare from "@material-symbols/svg-600/outlined/crop_square.svg";
import CropSquareSharp from "@material-symbols/svg-600/sharp/crop_square.svg";
import DarkMode from "@material-symbols/svg-600/outlined/dark_mode-fill.svg";
import Delete from "@material-symbols/svg-600/outlined/delete.svg";
import DeployedCode from "@material-symbols/svg-600/outlined/deployed_code.svg";
import Download from "@material-symbols/svg-600/outlined/download.svg";
import DragIndicator from "@material-symbols/svg-600/outlined/drag_indicator.svg";
import Edit from "@material-symbols/svg-600/outlined/edit.svg";
import ErrorIcon from "@material-symbols/svg-600/outlined/error.svg";
import Folder from "@material-symbols/svg-600/outlined/folder.svg";
import FolderOpen from "@material-symbols/svg-600/outlined/folder_open.svg";
import Fullscreen from "@material-symbols/svg-600/outlined/fullscreen.svg";
import FullscreenExit from "@material-symbols/svg-600/outlined/fullscreen_exit.svg";
import Info from "@material-symbols/svg-600/outlined/info.svg";
import KeyboardArrowDown from "@material-symbols/svg-600/outlined/keyboard_arrow_down.svg";
import KeyboardDoubleArrowLeft from "@material-symbols/svg-600/outlined/keyboard_double_arrow_left.svg";
import KeyboardDoubleArrowRight from "@material-symbols/svg-600/outlined/keyboard_double_arrow_right.svg";
import LightMode from "@material-symbols/svg-600/outlined/light_mode-fill.svg";
import Menu from "@material-symbols/svg-600/outlined/menu.svg";
import MoreVert from "@material-symbols/svg-600/outlined/more_vert.svg";
import NoteAdd from "@material-symbols/svg-600/outlined/note_add.svg";
import OpenInNew from "@material-symbols/svg-600/outlined/open_in_new.svg";
import Package2 from "@material-symbols/svg-600/outlined/package_2.svg";
import Pause from "@material-symbols/svg-600/outlined/pause.svg";
import Person from "@material-symbols/svg-600/outlined/person-fill.svg";
import PlayArrow from "@material-symbols/svg-600/outlined/play_arrow.svg";
import Redo from "@material-symbols/svg-600/outlined/redo.svg";
import Refresh from "@material-symbols/svg-600/outlined/refresh.svg";
import Remove from "@material-symbols/svg-600/outlined/remove.svg";
import Search from "@material-symbols/svg-600/outlined/search.svg";
import Settings from "@material-symbols/svg-600/outlined/settings.svg";
import Share from "@material-symbols/svg-600/outlined/share.svg";
import SkipNext from "@material-symbols/svg-600/outlined/skip_next.svg";
import Undo from "@material-symbols/svg-600/outlined/undo.svg";
import UnfoldMore from "@material-symbols/svg-600/outlined/unfold_more.svg";
import Upload from "@material-symbols/svg-600/outlined/upload.svg";
import ViewColumn from "@material-symbols/svg-600/outlined/view_column.svg";
import VolumeOff from "@material-symbols/svg-600/outlined/volume_off-fill.svg";
import VolumeUp from "@material-symbols/svg-600/outlined/volume_up-fill.svg";
import Warning from "@material-symbols/svg-600/outlined/warning.svg";
import WandStars from "@material-symbols/svg-600/outlined/wand_stars.svg";

const icon = (svg, file) => ({ svg, file });

const USES = [
  {
    use: "Close or dismiss: dialogs, toasts, tabs, search",
    icons: [icon(Close, "outlined/close")],
  },
  {
    use: "Open and close: folders, menus, disclosures",
    icons: [
      icon(ChevronRight, "outlined/chevron_right"),
      icon(ArrowDropDown, "outlined/arrow_drop_down"),
      icon(KeyboardArrowDown, "outlined/keyboard_arrow_down"),
    ],
  },
  {
    use: "Go back and forward",
    icons: [
      icon(ChevronLeft, "outlined/chevron_left"),
      icon(ArrowBack, "outlined/arrow_back"),
      icon(ArrowForward, "outlined/arrow_forward"),
    ],
  },
  {
    use: "Show and hide a side panel",
    icons: [
      icon(KeyboardDoubleArrowLeft, "outlined/keyboard_double_arrow_left"),
      icon(KeyboardDoubleArrowRight, "outlined/keyboard_double_arrow_right"),
      icon(ViewColumn, "outlined/view_column"),
    ],
  },
  {
    use: "More actions",
    icons: [icon(Menu, "outlined/menu"), icon(MoreVert, "outlined/more_vert")],
  },
  {
    use: "Add, edit, and delete",
    icons: [
      icon(Add, "outlined/add"),
      icon(Edit, "outlined/edit"),
      icon(Delete, "outlined/delete"),
      icon(NoteAdd, "outlined/note_add"),
    ],
  },
  {
    use: "Selected or done",
    icons: [icon(Check, "outlined/check"), icon(CheckCircle, "outlined/check_circle")],
  },
  {
    use: "Sort a column",
    icons: [
      icon(UnfoldMore, "outlined/unfold_more"),
      icon(ArrowUpward, "outlined/arrow_upward"),
      icon(ArrowDownward, "outlined/arrow_downward"),
    ],
  },
  {
    use: "Undo and redo",
    icons: [icon(Undo, "outlined/undo"), icon(Redo, "outlined/redo")],
  },
  {
    use: "Search",
    icons: [icon(Search, "outlined/search")],
  },
  {
    use: "Links that open a new tab",
    icons: [icon(OpenInNew, "outlined/open_in_new")],
  },
  {
    use: "Copy, share, download, and upload",
    icons: [
      icon(ContentCopy, "outlined/content_copy"),
      icon(Share, "outlined/share"),
      icon(Download, "outlined/download"),
      icon(Upload, "outlined/upload"),
    ],
  },
  {
    use: "Files and folders",
    icons: [
      icon(Folder, "outlined/folder"),
      icon(FolderOpen, "outlined/folder_open"),
      icon(AccountTree, "outlined/account_tree"),
    ],
  },
  {
    use: "Packages and dependencies",
    icons: [icon(Package2, "outlined/package_2"), icon(DeployedCode, "outlined/deployed_code")],
  },
  {
    use: "Code",
    icons: [icon(Code, "outlined/code"), icon(CodeOff, "outlined/code_off")],
  },
  {
    use: "Media",
    icons: [
      icon(PlayArrow, "outlined/play_arrow"),
      icon(Pause, "outlined/pause"),
      icon(SkipNext, "outlined/skip_next"),
      icon(VolumeUp, "outlined/volume_up-fill"),
      icon(VolumeOff, "outlined/volume_off-fill"),
    ],
  },
  {
    use: "Window controls",
    icons: [
      icon(Remove, "outlined/remove"),
      icon(CropSquare, "outlined/crop_square"),
      icon(CropSquareSharp, "sharp/crop_square"),
      icon(Fullscreen, "outlined/fullscreen"),
      icon(FullscreenExit, "outlined/fullscreen_exit"),
      icon(Refresh, "outlined/refresh"),
    ],
  },
  {
    use: "Light and dark theme",
    icons: [icon(LightMode, "outlined/light_mode-fill"), icon(DarkMode, "outlined/dark_mode-fill")],
  },
  {
    use: "Status",
    icons: [
      icon(Info, "outlined/info"),
      icon(Warning, "outlined/warning"),
      icon(ErrorIcon, "outlined/error"),
    ],
  },
  {
    use: "Other",
    icons: [
      icon(Person, "outlined/person-fill"),
      icon(Settings, "outlined/settings"),
      icon(DragIndicator, "outlined/drag_indicator"),
      icon(WandStars, "outlined/wand_stars"),
    ],
  },
];

const copy = (file) => navigator.clipboard?.writeText(`@material-symbols/svg-600/${file}.svg`);

<template>
  {{#each USES as |group|}}
    <h3 class="docs-icons__use">{{group.use}}</h3>
    <ul class="docs-icons">
      {{#each group.icons as |i|}}
        <li>
          <i.svg width="1em" height="1em" fill="currentColor" aria-hidden="true" />
          <button type="button" class="docs-icons__file" {{on "click" (fn copy i.file)}}>
            <code>{{i.file}}</code>
          </button>
        </li>
      {{/each}}
    </ul>
  {{/each}}
</template>
```

## Motion

Some icons in nvp.ui components move to show a change of state:

- `arrow_drop_down` in MenuButton points up while the menu is open.
- `chevron_right` in FileTree turns down while the folder is open.
- `light_mode` and `dark_mode` in ThemeToggle turn in when the ball moves away.
- `open_in_new` in ExternalLink moves toward its corner on hover and focus.

If the user asks for reduced motion (`prefers-reduced-motion`), the icons change with no motion.

## Brand icons

Material Symbols has no brand logos, such as GitHub.
Use the SVG file from the brand, and import it the same way.

## Credit

Material Symbols are by Google, under the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0).
The Sparkles star is drawn for nvp.ui, under the nvp.ui MIT license.
