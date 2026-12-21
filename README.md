<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
<title>Jobsite ToolVault — Jobsite Tool Inventory</title>
<meta name="theme-color" content="#0f172a" />
<style>
  :root {
    --bg: #0f172a;
    --surface: #1e293b;
    --surface-2: #334155;
    --text: #f8fafc;
    --muted: #94a3b8;
    --accent: #f59e0b;
    --accent-hover: #d97706;
    --ok: #10b981;
    --warn: #ef4444;
    --border: #475569;
    --radius: 12px;
  }
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
    background: var(--bg);
    color: var(--text);
    line-height: 1.5;
    padding-bottom: 84px;
  }
  header {
    position: sticky;
    top: 0;
    z-index: 20;
    background: rgba(15, 23, 42, 0.92);
    backdrop-filter: blur(10px);
    border-bottom: 1px solid var(--surface-2);
    padding: 14px 16px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 10px;
  }
  .brand {
    display: flex;
    align-items: center;
    gap: 10px;
  }
  .brand-badge {
    width: 34px;
    height: 34px;
    border-radius: 9px;
    background: var(--accent);
    color: #0f172a;
    font-weight: 800;
    display: grid;
    place-items: center;
    font-size: 15px;
  }
  .brand h1 { font-size: 18px; font-weight: 700; letter-spacing: -0.02em; }
  .brand small { display: block; font-size: 11px; color: var(--muted); }
  .header-actions { display: flex; gap: 8px; }
  button, .btn {
    background: var(--surface-2);
    color: var(--text);
    border: 1px solid var(--border);
    border-radius: 9px;
    padding: 8px 12px;
    font-size: 13px;
    font-weight: 600;
    cursor: pointer;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 6px;
    transition: background 0.15s, transform 0.08s;
  }
  button:active { transform: scale(0.98); }
  button.primary {
    background: var(--accent);
    color: #0f172a;
    border-color: var(--accent);
  }
  button.primary:hover { background: var(--accent-hover); }
  button.danger {
    background: rgba(239, 68, 68, 0.15);
    color: #fca5a5;
    border-color: rgba(239, 68, 68, 0.4);
  }
  main { max-width: 820px; margin: 0 auto; padding: 16px; }
  .stats {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 10px;
    margin-bottom: 16px;
  }
  .stat-card {
    background: var(--surface);
    border: 1px solid var(--surface-2);
    border-radius: var(--radius);
    padding: 12px;
  }
  .stat-card .num { font-size: 22px; font-weight: 800; color: var(--accent); }
  .stat-card .lbl { font-size: 12px; color: var(--muted); }
  .toolbar {
    display: flex;
    flex-wrap: wrap;
    gap: 8px;
    margin-bottom: 16px;
  }
  .toolbar input, .toolbar select {
    background: var(--surface);
    color: var(--text);
    border: 1px solid var(--surface-2);
    border-radius: 9px;
    padding: 9px 12px;
    font-size: 14px;
  }
  .toolbar input { flex: 1 1 200px; }
  .card {
    background: var(--surface);
    border: 1px solid var(--surface-2);
    border-radius: var(--radius);
    padding: 16px;
    margin-bottom: 16px;
  }
  .card h2 { font-size: 16px; margin-bottom: 12px; }
  .form-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
    gap: 12px;
  }
  .field { display: flex; flex-direction: column; gap: 5px; }
  .field label { font-size: 12px; color: var(--muted); font-weight: 600; }
  .field input, .field select, .field textarea {
    background: var(--bg);
    color: var(--text);
    border: 1px solid var(--border);
    border-radius: 8px;
    padding: 9px 11px;
    font-size: 14px;
    font-family: inherit;
  }
  .field textarea { min-height: 68px; resize: vertical; }
  .row-actions {
    display: flex;
    flex-wrap: wrap;
    gap: 8px;
    margin-top: 12px;
    align-items: center;
  }
  .photo-preview {
    margin-top: 8px;
    max-width: 240px;
    max-height: 160px;
    border-radius: 8px;
    object-fit: cover;
    border: 1px solid var(--border);
    display: none;
  }
  .tool-list { display: grid; gap: 12px; }
  .tool-item {
    background: var(--surface);
    border: 1px solid var(--surface-2);
    border-radius: var(--radius);
    padding: 14px;
    display: grid;
    grid-template-columns: 84px 1fr;
    gap: 14px;
    align-items: start;
  }
  .tool-thumb {
    width: 84px;
    height: 84px;
    border-radius: 8px;
    background: var(--bg);
    border: 1px solid var(--surface-2);
    object-fit: cover;
    display: grid;
    place-items: center;
    color: var(--muted);
    font-size: 11px;
    text-align: center;
  }
  .tool-title { font-size: 16px; font-weight: 700; }
  .pill {
    display: inline-block;
    font-size: 11px;
    font-weight: 700;
    padding: 2px 8px;
    border-radius: 999px;
    margin-left: 6px;
    text-transform: uppercase;
  }
  .pill.active { background: rgba(16, 185, 129, 0.18); color: #6ee7b7; }
  .pill.missing { background: rgba(239, 68, 68, 0.18); color: #fca5a5; }
  .pill.service { background: rgba(245, 158, 11, 0.2); color: #fcd34d; }
  .meta { font-size: 12px; color: var(--muted); margin-top: 4px; }
  .meta code {
    background: var(--bg);
    padding: 1px 6px;
    border-radius: 5px;
    color: #e2e8f0;
  }
  .modal-backdrop {
    position: fixed;
    inset: 0;
    background: rgba(2, 6, 23, 0.75);
    display: none;
    align-items: center;
    justify-content: center;
    padding: 16px;
    z-index: 50;
  }
  .modal-backdrop.open { display: flex; }
  .modal {
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: var(--radius);
    max-width: 460px;
    width: 100%;
    padding: 20px;
  }
  .empty {
    text-align: center;
    padding: 36px 16px;
    color: var(--muted);
    background: var(--surface);
    border: 1px dashed var(--surface-2);
    border-radius: var(--radius);
  }
  .status-msg { font-size: 12px; color: var(--muted); }
  @media (max-width: 520px) {
    .tool-item { grid-template-columns: 1fr; }
    .tool-thumb { width: 100%; height: 150px; }
  }
</style>
</head>
<body>
<header>
  <div class="brand">
    <div class="brand-badge">JT</div>
    <div>
      <h1>Jobsite ToolVault</h1>
      <small>Jobsite Tool Inventory PWA</small>
    </div>
  </div>
  <div class="header-actions">
    <button id="exportBtn" title="Export CSV">Export CSV</button>
    <button id="settingsBtn" title="Settings">Settings</button>
  </div>
</header>

<main>
  <section class="stats" aria-label="Inventory summary">
    <div class="stat-card">
      <div class="num" id="statTotal">0</div>
      <div class="lbl">Total Tools</div>
    </div>
    <div class="stat-card">
      <div class="num" id="statActive">0</div>
      <div class="lbl">On Site / Active</div>
    </div>
    <div class="stat-card">
      <div class="num" id="statFlagged">0</div>
      <div class="lbl">Missing / Service</div>
    </div>
  </section>

  <section class="card" aria-label="Add or log tool">
    <h2 id="formHeading">Log Tool</h2>
    <form id="toolForm">
      <input type="hidden" id="editId" />
      <div class="form-grid">
        <div class="field">
          <label for="toolName">Tool Name / Model *</label>
          <input id="toolName" type="text" placeholder="e.g., Bosch GCM12SD Miter Saw" required />
        </div>
        <div class="field">
          <label for="toolCategory">Category</label>
          <select id="toolCategory">
            <option value="Power Tools">Power Tools</option>
            <option value="Cordless / Battery">Cordless / Battery</option>
            <option value="Hand Tools & Framing">Hand Tools &amp; Framing</option>
            <option value="Concrete & Masonry">Concrete &amp; Masonry</option>
            <option value="Lasers & Measuring">Lasers &amp; Measuring</option>
            <option value="Other">Other</option>
          </select>
        </div>
        <div class="field">
          <label for="toolStatus">Status</label>
          <select id="toolStatus">
            <option value="active">Active / On Site</option>
            <option value="service">In Service</option>
            <option value="missing">Missing / Stolen</option>
          </select>
        </div>
        <div class="field">
          <label for="toolSerial">Serial Number</label>
          <div style="display:flex; gap:6px;">
            <input id="toolSerial" type="text" placeholder="Scan photo or type serial" style="flex:1;" />
            <button type="button" id="scanSerialBtn" title="Scan serial number from photo using Gemini">AI Scan</button>
          </div>
          <span class="status-msg" id="scanStatus"></span>
        </div>
        <div class="field">
          <label for="toolLocation">Jobsite / GPS Location</label>
          <div style="display:flex; gap:6px;">
            <input id="toolLocation" type="text" placeholder="Site name or lat, lon" style="flex:1;" />
            <button type="button" id="gpsBtn" title="Capture current GPS coordinates">GPS</button>
          </div>
          <span class="status-msg" id="gpsStatus"></span>
        </div>
        <div class="field">
          <label for="toolPhoto">Tool Photo</label>
          <input id="toolPhoto" type="file" accept="image/*" capture="environment" />
          <img id="photoPreview" class="photo-preview" alt="Tool preview" />
        </div>
      </div>
      <div class="field" style="margin-top:12px;">
        <label for="toolNotes">Notes</label>
        <textarea id="toolNotes" placeholder="Battery pack, jobsite bay, condition, or receipt notes..."></textarea>
      </div>
      <div class="row-actions">
        <button type="submit" class="primary" id="saveToolBtn">Save Tool</button>
        <button type="button" id="cancelEditBtn" style="display:none;">Cancel Edit</button>
        <button type="button" id="clearFormBtn">Clear</button>
      </div>
    </form>
  </section>

  <section class="toolbar" aria-label="Filter tools">
    <input id="searchInput" type="search" placeholder="Search name, serial, location, notes..." />
    <select id="filterStatus">
      <option value="all">All Statuses</option>
      <option value="active">Active / On Site</option>
      <option value="service">In Service</option>
      <option value="missing">Missing / Stolen</option>
    </select>
    <select id="filterCategory">
      <option value="all">All Categories</option>
      <option value="Power Tools">Power Tools</option>
      <option value="Cordless / Battery">Cordless / Battery</option>
      <option value="Hand Tools & Framing">Hand Tools &amp; Framing</option>
      <option value="Concrete & Masonry">Concrete &amp; Masonry</option>
      <option value="Lasers & Measuring">Lasers &amp; Measuring</option>
      <option value="Other">Other</option>
    </select>
  </section>

  <section id="toolList" class="tool-list" aria-live="polite"></section>
</main>

<div class="modal-backdrop" id="settingsModal" role="dialog" aria-modal="true" aria-labelledby="settingsTitle">
  <div class="modal">
    <h2 id="settingsTitle" style="margin-bottom:10px;">Jobsite ToolVault Settings</h2>
    <div class="field">
      <label for="apiKeyInput">Gemini API Key (for AI Serial Scan)</label>
      <input id="apiKeyInput" type="password" placeholder="AIza..." autocomplete="off" />
      <small style="color:var(--muted); margin-top:4px;">Stored locally in your browser (<code>localStorage</code>). Leave blank to enter serials manually.</small>
    </div>
    <div class="row-actions" style="justify-content:flex-end; margin-top:18px;">
      <button type="button" id="closeSettingsBtn">Close</button>
      <button type="button" class="primary" id="saveSettingsBtn">Save Settings</button>
    </div>
  </div>
</div>

<script>
(() => {
  const STORAGE_KEY = 'sitevault_tools_v1';
  const API_KEY_STORAGE = 'sitevault_gemini_key_v1';

  const els = {
    toolForm: document.getElementById('toolForm'),
    editId: document.getElementById('editId'),
    formHeading: document.getElementById('formHeading'),
    saveToolBtn: document.getElementById('saveToolBtn'),
    cancelEditBtn: document.getElementById('cancelEditBtn'),
    clearFormBtn: document.getElementById('clearFormBtn'),
    toolName: document.getElementById('toolName'),
    toolCategory: document.getElementById('toolCategory'),
    toolStatus: document.getElementById('toolStatus'),
    toolSerial: document.getElementById('toolSerial'),
    toolLocation: document.getElementById('toolLocation'),
    toolPhoto: document.getElementById('toolPhoto'),
    photoPreview: document.getElementById('photoPreview'),
    toolNotes: document.getElementById('toolNotes'),
    gpsBtn: document.getElementById('gpsBtn'),
    gpsStatus: document.getElementById('gpsStatus'),
    scanSerialBtn: document.getElementById('scanSerialBtn'),
    scanStatus: document.getElementById('scanStatus'),
    searchInput: document.getElementById('searchInput'),
    filterStatus: document.getElementById('filterStatus'),
    filterCategory: document.getElementById('filterCategory'),
    toolList: document.getElementById('toolList'),
    statTotal: document.getElementById('statTotal'),
    statActive: document.getElementById('statActive'),
    statFlagged: document.getElementById('statFlagged'),
    exportBtn: document.getElementById('exportBtn'),
    settingsBtn: document.getElementById('settingsBtn'),
    settingsModal: document.getElementById('settingsModal'),
    apiKeyInput: document.getElementById('apiKeyInput'),
    closeSettingsBtn: document.getElementById('closeSettingsBtn'),
    saveSettingsBtn: document.getElementById('saveSettingsBtn')
  };

  let tools = loadTools();
  let currentPhotoDataUrl = '';

  function loadTools() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      return raw ? JSON.parse(raw) : [];
    } catch {
      return [];
    }
  }

  function saveTools() {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(tools));
    render();
  }

  function escapeHtml(str) {
    return String(str || '').replace(/[&<>"']/g, m => ({
      '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
    }[m]));
  }

  function resizeImageToDataUrl(file, maxDim = 900, quality = 0.78) {
    return new Promise((resolve, reject) => {
      const reader = new FileReader();
      reader.onload = () => {
        const img = new Image();
        img.onload = () => {
          let { width, height } = img;
          if (width > maxDim || height > maxDim) {
            if (width > height) {
              height = Math.round((height * maxDim) / width);
              width = maxDim;
            } else {
              width = Math.round((width * maxDim) / height);
              height = maxDim;
            }
          }
          const canvas = document.createElement('canvas');
          canvas.width = width;
          canvas.height = height;
          const ctx = canvas.getContext('2d');
          ctx.drawImage(img, 0, 0, width, height);
          resolve(canvas.toDataURL('image/jpeg', quality));
        };
        img.onerror = reject;
        img.src = reader.result;
      };
      reader.onerror = reject;
      reader.readAsDataURL(file);
    });
  }

  els.toolPhoto.addEventListener('change', async (e) => {
    const file = e.target.files && e.target.files[0];
    if (!file) return;
    try {
      currentPhotoDataUrl = await resizeImageToDataUrl(file);
      els.photoPreview.src = currentPhotoDataUrl;
      els.photoPreview.style.display = 'block';
    } catch {
      els.scanStatus.textContent = 'Could not read image.';
    }
  });

  els.gpsBtn.addEventListener('click', () => {
    if (!navigator.geolocation) {
      els.gpsStatus.textContent = 'Geolocation not supported on this device.';
      return;
    }
    els.gpsStatus.textContent = 'Getting GPS...';
    navigator.geolocation.getCurrentPosition(
      (pos) => {
        const lat = pos.coords.latitude.toFixed(6);
        const lon = pos.coords.longitude.toFixed(6);
        const acc = Math.round(pos.coords.accuracy);
        els.toolLocation.value = `${lat}, ${lon}`;
        els.gpsStatus.textContent = `Locked (±${acc}m)`;
      },
      (err) => {
        els.gpsStatus.textContent = `GPS error: ${err.message}`;
      },
      { enableHighAccuracy: true, timeout: 10000 }
    );
  });

  els.scanSerialBtn.addEventListener('click', async () => {
    const apiKey = (localStorage.getItem(API_KEY_STORAGE) || '').trim();
    if (!apiKey) {
      els.scanStatus.textContent = 'Add a Gemini API key in Settings to use AI Scan.';
      return;
    }
    if (!currentPhotoDataUrl) {
      els.scanStatus.textContent = 'Select or capture a photo of the serial plate first.';
      return;
    }
    els.scanStatus.textContent = 'Scanning serial number...';
    els.scanSerialBtn.disabled = true;
    try {
      const base64 = currentPhotoDataUrl.split(',')[1];
      const resp = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent?key=${encodeURIComponent(apiKey)}`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            contents: [{
              parts: [
                { text: 'Extract only the primary tool or equipment serial number shown in this image. Reply with just the serial number string, or NONE if no serial number is visible.' },
                { inlineData: { mimeType: 'image/jpeg', data: base64 } }
              ]
            }]
          })
        }
      );
      if (!resp.ok) throw new Error(`HTTP ${resp.status}`);
      const data = await resp.json();
      const text = (data.candidates?.[0]?.content?.parts?.[0]?.text || '').trim();
      if (!text || text.toUpperCase() === 'NONE') {
        els.scanStatus.textContent = 'No serial detected; enter manually.';
      } else {
        els.toolSerial.value = text.replace(/^["']|["']$/g, '');
        els.scanStatus.textContent = 'Serial scanned.';
      }
    } catch (err) {
      els.scanStatus.textContent = `Scan failed (${err.message}). Enter manually.`;
    } finally {
      els.scanSerialBtn.disabled = false;
    }
  });

  function resetForm() {
    els.toolForm.reset();
    els.editId.value = '';
    els.formHeading.textContent = 'Log Tool';
    els.saveToolBtn.textContent = 'Save Tool';
    els.cancelEditBtn.style.display = 'none';
    currentPhotoDataUrl = '';
    els.photoPreview.src = '';
    els.photoPreview.style.display = 'none';
    els.gpsStatus.textContent = '';
    els.scanStatus.textContent = '';
  }

  els.clearFormBtn.addEventListener('click', resetForm);
  els.cancelEditBtn.addEventListener('click', resetForm);

  els.toolForm.addEventListener('submit', (e) => {
    e.preventDefault();
    const name = els.toolName.value.trim();
    if (!name) return;

    const existingId = els.editId.value;
    const existingItem = existingId ? tools.find(t => t.id === existingId) : null;

    const record = {
      id: existingId || ('tool_' + Date.now() + '_' + Math.random().toString(36).slice(2, 7)),
      name,
      category: els.toolCategory.value,
      status: els.toolStatus.value,
      serial: els.toolSerial.value.trim(),
      location: els.toolLocation.value.trim(),
      notes: els.toolNotes.value.trim(),
      photo: currentPhotoDataUrl || (existingItem ? existingItem.photo : ''),
      updatedAt: new Date().toISOString()
    };

    if (existingItem) {
      tools = tools.map(t => (t.id === existingId ? record : t));
    } else {
      tools.unshift(record);
    }
    saveTools();
    resetForm();
  });

  function render() {
    const q = els.searchInput.value.trim().toLowerCase();
    const statusFilter = els.filterStatus.value;
    const catFilter = els.filterCategory.value;

    const total = tools.length;
    const active = tools.filter(t => t.status === 'active').length;
    const flagged = tools.filter(t => t.status === 'missing' || t.status === 'service').length;

    els.statTotal.textContent = total;
    els.statActive.textContent = active;
    els.statFlagged.textContent = flagged;

    const filtered = tools.filter(t => {
      if (statusFilter !== 'all' && t.status !== statusFilter) return false;
      if (catFilter !== 'all' && t.category !== catFilter) return false;
      if (!q) return true;
      return [t.name, t.category, t.serial, t.location, t.notes]
        .some(v => (v || '').toLowerCase().includes(q));
    });

    if (!filtered.length) {
      els.toolList.innerHTML = '<div class="empty">No matching tools logged yet. Use the form above to add your first tool.</div>';
      return;
    }

    els.toolList.innerHTML = filtered.map(t => {
      const statusLabel = t.status === 'active' ? 'On Site' : (t.status === 'service' ? 'In Service' : 'Missing');
      const thumb = t.photo
        ? `<img class="tool-thumb" src="${t.photo}" alt="${escapeHtml(t.name)}" />`
        : `<div class="tool-thumb">No Photo</div>`;
      const when = t.updatedAt ? new Date(t.updatedAt).toLocaleString() : '';
      return `
        <article class="tool-item" data-id="${escapeHtml(t.id)}">
          ${thumb}
          <div>
            <div class="tool-title">
              ${escapeHtml(t.name)}
              <span class="pill ${escapeHtml(t.status)}">${statusLabel}</span>
            </div>
            <div class="meta">
              ${escapeHtml(t.category)}
              ${t.serial ? `&bull; S/N: <code>${escapeHtml(t.serial)}</code>` : ''}
              ${t.location ? `&bull; Loc: <code>${escapeHtml(t.location)}</code>` : ''}
            </div>
            ${t.notes ? `<div class="meta">${escapeHtml(t.notes)}</div>` : ''}
            <div class="meta">Updated: ${escapeHtml(when)}</div>
            <div class="row-actions">
              <button type="button" class="edit-btn">Edit</button>
              <button type="button" class="danger del-btn">Delete</button>
            </div>
          </div>
        </article>
      `;
    }).join('');
  }

  els.toolList.addEventListener('click', (e) => {
    const card = e.target.closest('.tool-item');
    if (!card) return;
    const id = card.getAttribute('data-id');
    const item = tools.find(t => t.id === id);
    if (!item) return;

    if (e.target.classList.contains('del-btn')) {
      tools = tools.filter(t => t.id !== id);
      saveTools();
    } else if (e.target.classList.contains('edit-btn')) {
      els.editId.value = item.id;
      els.formHeading.textContent = 'Edit Tool';
      els.saveToolBtn.textContent = 'Update Tool';
      els.cancelEditBtn.style.display = 'inline-flex';
      els.toolName.value = item.name;
      els.toolCategory.value = item.category || 'Other';
      els.toolStatus.value = item.status || 'active';
      els.toolSerial.value = item.serial || '';
      els.toolLocation.value = item.location || '';
      els.toolNotes.value = item.notes || '';
      currentPhotoDataUrl = item.photo || '';
      if (currentPhotoDataUrl) {
        els.photoPreview.src = currentPhotoDataUrl;
        els.photoPreview.style.display = 'block';
      } else {
        els.photoPreview.style.display = 'none';
      }
      window.scrollTo({ top: 0, behavior: 'smooth' });
    }
  });

  [els.searchInput, els.filterStatus, els.filterCategory].forEach(el => {
    el.addEventListener('input', render);
    el.addEventListener('change', render);
  });

  els.exportBtn.addEventListener('click', () => {
    const headers = ['ID', 'Name', 'Category', 'Status', 'Serial', 'Location', 'Notes', 'UpdatedAt'];
    const csvEscape = v => `"${String(v ?? '').replace(/"/g, '""')}"`;
    const lines = [
      headers.map(csvEscape).join(','),
      ...tools.map(t => [t.id, t.name, t.category, t.status, t.serial, t.location, t.notes, t.updatedAt].map(csvEscape).join(','))
    ];
    const blob = new Blob([lines.join('
')], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `jobsite-toolvault-inventory-${new Date().toISOString().slice(0, 10)}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  });

  els.settingsBtn.addEventListener('click', () => {
    els.apiKeyInput.value = localStorage.getItem(API_KEY_STORAGE) || '';
    els.settingsModal.classList.add('open');
  });
  els.closeSettingsBtn.addEventListener('click', () => els.settingsModal.classList.remove('open'));
  els.saveSettingsBtn.addEventListener('click', () => {
    localStorage.setItem(API_KEY_STORAGE, els.apiKeyInput.value.trim());
    els.settingsModal.classList.remove('open');
  });
  els.settingsModal.addEventListener('click', (e) => {
    if (e.target === els.settingsModal) els.settingsModal.classList.remove('open');
  });

  // Dynamic PWA manifest & minimal service worker registration
  try {
    const manifest = {
      name: 'Jobsite ToolVault',
      short_name: 'ToolVault',
      start_url: '.',
      display: 'standalone',
      background_color: '#0f172a',
      theme_color: '#0f172a',
      icons: [{
        src: 'data:image/svg+xml,' + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128"><rect width="128" height="128" rx="24" fill="#f59e0b"/><text x="64" y="84" font-size="60" font-weight="bold" text-anchor="middle" fill="#0f172a" font-family="sans-serif">JT</text></svg>'),
        sizes: '128x128',
        type: 'image/svg+xml'
      }]
    };
    const mBlob = new Blob([JSON.stringify(manifest)], { type: 'application/json' });
    const link = document.createElement('link');
    link.rel = 'manifest';
    link.href = URL.createObjectURL(mBlob);
    document.head.appendChild(link);

    if ('serviceWorker' in navigator && location.protocol.startsWith('http')) {
      const swCode = `
        const CACHE = 'sitevault-cache-v1';
        self.addEventListener('install', e => {
          e.waitUntil(caches.open(CACHE).then(c => c.addAll(['./'])));
          self.skipWaiting();
        });
        self.addEventListener('fetch', e => {
          if (e.request.method !== 'GET') return;
          e.respondWith(caches.match(e.request).then(r => r || fetch(e.request)));
        });
      `;
      const swBlob = new Blob([swCode], { type: 'application/javascript' });
      navigator.serviceWorker.register(URL.createObjectURL(swBlob)).catch(() => {});
    }
  } catch {}

  render();
})();
</script>
</body>
</html>
