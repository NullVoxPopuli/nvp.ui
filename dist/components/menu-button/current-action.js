/**
 * An unknown or missing id falls back to the first action,
 * so a stale value from the URL or from storage still shows a usable button.
 */
function currentAction(actions, selected) {
  return actions?.find(action => action.id === selected) ?? actions?.[0];
}

export { currentAction };
//# sourceMappingURL=current-action.js.map
