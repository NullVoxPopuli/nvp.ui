/**
 * An unknown or missing id falls back to the first action that is not disabled,
 * so a stale value from the URL or from storage still shows a usable button.
 * When every action is disabled, the first one still gives the button its label.
 */
function currentAction(actions, selected) {
  return actions?.find(action => action.id === selected) ?? actions?.find(action => !action.disabled) ?? actions?.[0];
}

export { currentAction };
//# sourceMappingURL=current-action.js.map
