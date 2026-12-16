"use strict";

if (typeof module !== "undefined") {
  module.exports = {
    test_page: "tests/index.html?hidepassed",
    cwd: "dist-tests/",
    disable_watching: true,
    launch_in_ci: ["Chrome"],
    launch_in_dev: ["Chrome"],
    browser_start_timeout: 120,
    launchers: {
      WebKit: {
        exe: "node",
        args: [require("node:path").join(__dirname, "webkit.mjs")],
        protocol: "browser",
      },
    },
    browser_args: {
      Chrome: {
        ci: [
          // --no-sandbox is needed when running Chrome inside a container
          process.env.CI ? "--no-sandbox" : null,
          "--headless=new",
          "--disable-dev-shm-usage",
          /** The Space tests compile real WebGL shaders, and CI has no GPU. */
          "--enable-unsafe-swiftshader",
          "--mute-audio",
          "--remote-debugging-port=0",
          "--window-size=1440,900",
        ].filter(Boolean),
      },
    },
  };
}
