// static/script.js
// Small browser-side touches only. Flask and MySQL still validate everything.

document.addEventListener("submit", function (event) {
  const form = event.target;
  const action = form.getAttribute("action") || "";

  // Ask before deleting a rescue report (/reports/<id>/delete)
  if (action.endsWith("/delete") && !window.confirm("Delete this report?")) {
    event.preventDefault();
    return;
  }

  // Stop a double click from saving the same record twice
  const button = form.querySelector("button[type='submit']");
  if (button) {
    button.disabled = true;
  }
});

// Re-enable buttons if the user comes back with the browser's Back button
window.addEventListener("pageshow", function () {
  document.querySelectorAll("button[type='submit']").forEach(function (button) {
    button.disabled = false;
  });
});
