/**
 * A full URL stays as it is, so a link can go to an issue, a file, or GitHub Enterprise.
 * Anything else is an "org/repo" name on github.com.
 */
function githubUrl(repo) {
  if (/^https?:\/\//.test(repo)) return repo;
  return `https://github.com/${repo.replace(/^\/+|\/+$/g, "")}`;
}

export { githubUrl };
//# sourceMappingURL=github-url.js.map
