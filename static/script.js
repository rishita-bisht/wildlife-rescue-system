// Adds a search box above every table and hides the rows that don't match.
document.querySelectorAll('.scroll').forEach(function (box) {
  const search = document.createElement('input');
  search.type = 'search';
  search.className = 'search';
  search.placeholder = 'Search this table';
  search.setAttribute('aria-label', 'Search this table');
  box.before(search);

  const message = document.createElement('p');
  message.textContent = 'No matching records.';
  message.hidden = true;
  box.after(message);

  // Skip the heading row and the "No records yet" row
  const rows = Array.from(box.querySelectorAll('tr')).slice(1)
    .filter(function (row) { return row.cells.length > 1; });

  search.addEventListener('input', function () {
    const term = search.value.trim().toLowerCase();
    let shown = 0;
    rows.forEach(function (row) {
      // The last column holds Edit and Delete, so leave it out
      const text = Array.from(row.cells).slice(0, -1)
        .map(function (cell) { return cell.textContent.trim(); })
        .join(' | ').toLowerCase();
      row.hidden = !text.includes(term);
      if (!row.hidden) shown++;
    });
    message.hidden = shown > 0 || rows.length === 0;
  });
});
