import "./variables.css";
import "./focus.css";
import "./-private/kbd-hints.css";
import "./menu.css";

import ArrowDropDownSvg from "@material-symbols/svg-600/outlined/arrow_drop_down.svg";
import { modifier } from "ember-modifier";
import { Menu as PrimitiveMenu } from "ember-primitives/components/menu";

import { Icon } from "./-private/icon.gts";
import { Key } from "./keys.gts";

import type { TOC } from "@ember/component/template-only";
import type { ComponentLike, ModifierLike } from "@glint/template";
import type {
  ContentSignature as PrimitiveContentSignature,
  Signature as PrimitiveMenuSignature,
} from "ember-primitives/components/menu";

type PrimitiveBlock = PrimitiveMenuSignature["Blocks"]["default"][0];
type PrimitiveItems = PrimitiveContentSignature["Blocks"]["default"][0];

/**
 * The items that `<menu.Content>` yields.
 */
export interface MenuItems {
  Item: ComponentLike<{
    Element: HTMLButtonElement;
    Args: {
      onSelect?: (event: Event) => void;
      /**
       * The item stays focusable and in the arrow-key order, with `aria-disabled`.
       * `@onSelect` is not called, and a click does not close the menu.
       */
      disabled?: boolean;
    };
    Blocks: { default: [] };
  }>;
  LinkItem: ComponentLike<{
    /**
     * A `<button>` when `@disabled` is `true`.
     */
    Element: HTMLAnchorElement | HTMLButtonElement;
    Args: {
      href: string;
      /**
       * The item is a focusable button with `aria-disabled`, and no link.
       */
      disabled?: boolean;
    };
    Blocks: { default: [] };
  }>;
  Separator: ComponentLike<{ Element: HTMLDivElement }>;
}

export interface Signature {
  Element: null;
  Args: {
    /**
     * Color variant for the trigger button.
     *
     * `bare` removes the button chrome entirely (background, border,
     * shadow) so the trigger can align with surrounding content —
     * e.g. as a sidebar's account switcher.
     */
    variant?: "primary" | "secondary" | "danger" | "default" | "bare";
    /**
     * Placement of the menu content relative to the trigger.
     * Uses floating-ui placement values.
     *
     * Defaults to "bottom-start" (aligned with the left edge of the trigger).
     */
    placement?: PrimitiveMenuSignature["Args"]["placement"];
  };
  Blocks: {
    default: [
      {
        Trigger: ComponentLike<{ Element: HTMLButtonElement; Blocks: { default: [] } }>;
        /**
         * Makes any button the trigger, for example a `<Button>`
         * that is one part of a larger control.
         *
         * The button gets no menu trigger styles,
         * so it keeps its own look.
         */
        trigger: ModifierLike<{ Element: HTMLElement }>;
        Content: ComponentLike<{
          Element: HTMLDivElement;
          Blocks: {
            default: [MenuItems];
          };
        }>;
      },
    ];
  };
}

export const Menu: TOC<Signature> = <template>
  <PrimitiveMenu
    @placement={{if @placement @placement "bottom-start"}}
    @offsetOptions={{6}}
    as |menu|
  >
    {{yield
      (hash
        Trigger=(component StyledTrigger Trigger=menu.Trigger variant=@variant)
        trigger=menu.trigger
        Content=(component StyledContent Content=menu.Content isOpen=menu.isOpen)
      )
    }}
  </PrimitiveMenu>
</template>;

interface StyledTriggerSignature {
  Element: HTMLButtonElement;
  Args: {
    Trigger: PrimitiveBlock["Trigger"];
    variant?: Signature["Args"]["variant"];
  };
  Blocks: { default: [] };
}

const StyledTrigger: TOC<StyledTriggerSignature> = <template>
  <@Trigger class="nvp__menu__trigger" data-variant={{@variant}} ...attributes>
    {{yield}}
    <Icon @svg={{ArrowDropDownSvg}} class="nvp__menu__caret" />
  </@Trigger>
</template>;

const showPopover = modifier((element: HTMLElement) => {
  element.showPopover();
});

interface StyledContentSignature {
  Element: HTMLDivElement;
  Args: {
    Content: PrimitiveBlock["Content"];
    isOpen: boolean;
  };
  Blocks: { default: [MenuItems] };
}

const StyledContent: TOC<StyledContentSignature> = <template>
  <@Content class="nvp__menu__content surface elevation-xl" ...attributes as |items|>
    {{yield
      (hash
        Item=(component StyledItem Item=items.Item)
        LinkItem=(component StyledLinkItem LinkItem=items.LinkItem)
        Separator=(component StyledSeparator Separator=items.Separator)
      )
    }}
  </@Content>
  {{#if @isOpen}}
    {{! The menu content is in the top layer, and the hints anchor to it.
        An anchor is usable only when it is earlier in the top layer,
        so the hints join the top layer after the content. }}
    <div
      popover="manual"
      class="nvp__kbd-hints nvp__menu__kbd-hints surface elevation-lg"
      {{showPopover}}
    >
      press
      <Key>esc</Key>
      to close
    </div>
  {{/if}}
</template>;

interface StyledItemSignature {
  Element: HTMLButtonElement;
  Args: {
    Item: PrimitiveItems["Item"];
    onSelect?: (event: Event) => void;
    disabled?: boolean;
  };
  Blocks: { default: [] };
}

const StyledItem: TOC<StyledItemSignature> = <template>
  <@Item class="nvp__menu__item" @onSelect={{@onSelect}} @disabled={{@disabled}} ...attributes>
    {{yield}}
  </@Item>
</template>;

interface StyledLinkItemSignature {
  Element: HTMLAnchorElement | HTMLButtonElement;
  Args: {
    LinkItem: PrimitiveItems["LinkItem"];
    href: string;
    disabled?: boolean;
  };
  Blocks: { default: [] };
}

const StyledLinkItem: TOC<StyledLinkItemSignature> = <template>
  <@LinkItem class="nvp__menu__link-item" @href={{@href}} @disabled={{@disabled}} ...attributes>
    {{yield}}
  </@LinkItem>
</template>;

interface StyledSeparatorSignature {
  Element: HTMLDivElement;
  Args: {
    Separator: PrimitiveItems["Separator"];
  };
}

const StyledSeparator: TOC<StyledSeparatorSignature> = <template>
  <@Separator class="nvp__menu__separator" ...attributes />
</template>;
