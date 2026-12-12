/* Website-only enhancement: keep MyST's own execution and disclosure controls. */
(() => {
  'use strict';
  if (window.__sharedNotebookEnhancement) return;
  window.__sharedNotebookEnhancement = true;
  const initialized = new WeakSet();
  let queued = false;
  const isAnalysisNotebook = () => /(?:^|\/)(?:eda|notebook-(?:temporal|geographic|category|stability))(?:\/|$)/.test(location.pathname);
  const scan = () => {
    queued = false;
    if (!isAnalysisNotebook()) return;
    // Only native disclosures and accessible expandable controls with the exact
    // Source label are eligible. Do not modify code, outputs, or execution buttons.
    const controls = document.querySelectorAll('summary, button[aria-expanded], [role="button"][aria-expanded], button[data-state], [role="button"][data-state]');
    controls.forEach(control => {
      const walker = document.createTreeWalker(control, NodeFilter.SHOW_TEXT);
      const labels = [];
      while (walker.nextNode()) {
        const node = walker.currentNode;
        if (node.textContent.trim() === 'Source') labels.push(node);
      }
      if (!labels.length && !initialized.has(control)) return;
      if (labels.length && control.textContent.trim() !== 'Source' && !initialized.has(control)) return;
      const details = control.tagName === 'SUMMARY' ? control.parentElement : null;
      const native = details && details.tagName === 'DETAILS';
      if (!native && !control.hasAttribute('aria-expanded') && !['open','closed'].includes(control.getAttribute('data-state'))) return;
      const first = !initialized.has(control);
      initialized.add(control);
      labels.forEach(node => { node.textContent = node.textContent.replace('Source', 'Code'); });
      if (control.getAttribute('aria-label') === 'Source') control.setAttribute('aria-label', 'Code');
      // Initialize once per mounted control; later manual collapse remains intact.
      if (first) {
        if (native && !details.open) control.click();
        else if (!native && (control.getAttribute('aria-expanded') === 'false' || control.getAttribute('data-state') === 'closed')) control.click();
      }
    });
  };
  const schedule = () => {
    if (!queued) { queued = true; requestAnimationFrame(scan); }
  };
  function start() {
    new MutationObserver(schedule).observe(document.body, {subtree: true, childList: true, characterData: true});
    window.addEventListener('popstate', schedule);
    schedule();
  }
  if (document.readyState === 'complete') start();
  else window.addEventListener('load', start, {once: true});
})();
