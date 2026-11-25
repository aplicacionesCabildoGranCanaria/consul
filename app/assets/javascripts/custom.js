// Add calls to your custom JavaScript code using this file.
//
// We recommend creating your custom JavaScript code under the
// `app/assets/javascripts/custom/` folder and calling it from here.
//
// See the `docs/en/customization/javascript.md` file for more information.

var initialize_modules = function() {
  "use strict";

  // Add calls to your custom code here; this will be called when
  // loading a page.
};

var destroy_non_idempotent_modules = function() {
  "use strict";

  // Add calls to your custom code here when your JavaScript code added
  // in `initialize_modules` is not idempotent.
};

$(document).on("turbolinks:load", initialize_modules);
$(document).on("turbolinks:before-cache", destroy_non_idempotent_modules);

$(document).on("open.zf.reveal", "#modal-video", function () {
  const iframe = $(this).find("iframe.tutorial");

  if (!iframe.attr("src")) {
    iframe.attr("src", iframe.attr("data-src"));
  }
});

$(document).on("closed.zf.reveal", "#modal-video", function () {
  $(this).find("iframe.tutorial").removeAttr("src");
});

$(document).on("click", ".facebook-video-trigger", function () {
  const button = $(this);

  const iframe = $("<iframe>", {
    class: "facebook-video-frame",
    src: button.attr("data-src"),
    title: button.attr("data-title"),
    allow: "autoplay; encrypted-media; picture-in-picture"
  }).attr({
    allowfullscreen: "allowfullscreen",
    tabindex: "0"
  });

  button.replaceWith(iframe);
  iframe.trigger("focus");
});