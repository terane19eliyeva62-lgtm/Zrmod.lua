<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover">
  <title>Delta Executor · TSB Premium Hub</title>
  <style>
    /* ----- RESET & GLOBAL ----- */
    * {
      margin: 0;
      padding: 0;
      box-sizing: border-box;
      font-family: 'Inter', system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif;
      user-select: none;
      -webkit-tap-highlight-color: transparent;
    }

    body {
      background: #0b0d15;
      display: flex;
      justify-content: center;
      align-items: center;
      min-height: 100vh;
      overflow: hidden;
      position: relative;
    }

    /* ----- ANIMATED RGB BORDER / GLOW KEYFRAMES ----- */
    @keyframes rgbRotate {
      0% { background-position: 0% 50%; }
      50% { background-position: 100% 50%; }
      100% { background-position: 0% 50%; }
    }

    @keyframes rgbGlow {
      0% { box-shadow: 0 0 12px #ff0040, 0 0 30px #ff0040, 0 0 50px #ff0040; }
      25% { box-shadow: 0 0 12px #00ff88, 0 0 30px #00ff88, 0 0 50px #00ff88; }
      50% { box-shadow: 0 0 12px #00a6ff, 0 0 30px #00a6ff, 0 0 50px #00a6ff; }
      75% { box-shadow: 0 0 12px #c800ff, 0 0 30px #c800ff, 0 0 50px #c800ff; }
      100% { box-shadow: 0 0 12px #ff0040, 0 0 30px #ff0040, 0 0 50px #ff0040; }
    }

    /* ----- PREMIUM GLASS / BACKDROP ----- */
    .glass-panel {
      background: rgba(10, 12, 18, 0.82);
      backdrop-filter: blur(22px) saturate(180%);
      -webkit-backdrop-filter: blur(22px) saturate(180%);
      border: 1px solid rgba(255, 255, 255, 0.08);
      box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.8), inset 0 0 0 1px rgba(255, 255, 255, 0.03);
    }

    /* ----- FLOATING RGB ACTION BUTTON (FAB) ----- */
    .fab {
      position: fixed;
      bottom: 28px;
      right: 28px;
      width: 64px;
      height: 64px;
      border-radius: 50%;
      background: #000;
      border: none;
      cursor: pointer;
      z-index: 1000;
      display: flex;
      align-items: center;
      justify-content: center;
      box-shadow: 0 0 18px #ff0040, 0 0 35px #ff0040, 0 0 60px #ff0040;
      animation: rgbGlow 3s infinite alternate, rgbRotate 4s infinite;
      transition: transform 0.25s cubic-bezier(0.2, 0.9, 0.3, 1.2), box-shadow 0.3s;
      background-image: radial-gradient(circle at 30% 30%, #1a1a2e, #000);
    }

    .fab::before {
      content: '';
      position: absolute;
      inset: -3px;
      border-radius: 50%;
      background: conic-gradient(from 0deg, #ff0040, #ffb300, #00ff88, #00a6ff, #c800ff, #ff0040);
      z-index: -1;
      filter: blur(12px);
      opacity: 0.85;
      animation: rgbRotate 5s infinite linear;
    }

    .fab::after {
      content: '';
      position: absolute;
      inset: 0;
      border-radius: 50%;
      border: 2px solid rgba(255, 255, 255, 0.3);
      pointer-events: none;
    }

    .fab:active {
      transform: scale(0.92);
    }

    .fab svg {
      width: 32px;
      height: 32px;
      fill: #fff;
      filter: drop-shadow(0 0 6px white);
    }

    /* ----- LOADING SCREEN ----- */
    .loading-screen {
      position: fixed;
      inset: 0;
      background: #0b0d15;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      z-index: 5000;
      transition: opacity 0.6s ease, visibility 0.6s;
    }

    .loading-screen.hidden {
      opacity: 0;
      visibility: hidden;
      pointer-events: none;
    }

    .loading-logo {
      font-size: 2.4rem;
      font-weight: 900;
      letter-spacing: 6px;
      background: linear-gradient(90deg, #ff0040, #ffb300, #00ff88, #00a6ff, #c800ff);
      background-size: 300% 100%;
      -webkit-background-clip: text;
      background-clip: text;
      -webkit-text-fill-color: transparent;
      animation: rgbRotate 2s infinite linear;
      margin-bottom: 40px;
      text-shadow: 0 0 40px rgba(200, 0, 255, 0.5);
    }

    .progress-bar-container {
      width: 280px;
      height: 8px;
      background: rgba(255, 255, 255, 0.08);
      border-radius: 99px;
      overflow: hidden;
      box-shadow: 0 0 20px rgba(0, 166, 255, 0.4);
    }

    .progress-bar-fill {
      width: 0%;
      height: 100%;
      border-radius: 99px;
      background: linear-gradient(90deg, #ff0040, #ffb300, #00ff88, #00a6ff, #c800ff);
      background-size: 300% 100%;
      animation: rgbRotate 1.5s infinite linear;
      transition: width 0.3s ease;
    }

    .loading-text {
      margin-top: 18px;
      color: #a0a8c0;
      font-size: 0.85rem;
      font-weight: 500;
      letter-spacing: 1px;
    }

    /* ----- MAIN MENU PANEL (DRAGGABLE) ----- */
    .menu-panel {
      position: fixed;
      top: 50%;
      left: 50%;
      transform: translate(-50%, -50%) scale(0.92);
      width: min(94vw, 450px);
      max-height: 88vh;
      border-radius: 38px;
      padding: 20px 16px 18px;
      display: flex;
      flex-direction: column;
      z-index: 500;
      transition: transform 0.35s cubic-bezier(0.2, 0.9, 0.3, 1.1), opacity 0.3s ease;
      opacity: 0;
      pointer-events: none;
      overflow: hidden;
      animation: rgbGlow 6s infinite alternate;
      box-shadow: 0 0 20px #ff0040, 0 0 50px #ff0040, 0 0 90px #ff0040;
      /* better: animate border with pseudo */
      border: 1px solid rgba(255, 255, 255, 0.1);
    }

    .menu-panel.open {
      transform: translate(-50%, -50%) scale(1);
      opacity: 1;
      pointer-events: auto;
    }

    /* animated RGB border via pseudo */
    .menu-panel::before {
      content: '';
      position: absolute;
      inset: -2px;
      border-radius: 40px;
      padding: 2px;
      background: conic-gradient(from var(--angle, 0deg), #ff0040, #ffb300, #00ff88, #00a6ff, #c800ff, #ff0040);
      -webkit-mask: linear-gradient(#fff 0 0) content-box, linear-gradient(#fff 0 0);
      mask: linear-gradient(#fff 0 0) content-box, linear-gradient(#fff 0 0);
      -webkit-mask-composite: xor;
      mask-composite: exclude;
      pointer-events: none;
      animation: rotateBorder 4s linear infinite;
      filter: drop-shadow(0 0 12px #ff0040) drop-shadow(0 0 24px #00a6ff);
    }

    @property --angle {
      syntax: '<angle>';
      initial-value: 0deg;
      inherits: false;
    }

    @keyframes rotateBorder {
      to { --angle: 360deg; }
    }

    /* subtle inner glow */
    .menu-panel::after {
      content: '';
      position: absolute;
      inset: 0;
      border-radius: 36px;
      box-shadow: inset 0 0 50px rgba(255, 255, 255, 0.03);
      pointer-events: none;
    }

    /* ----- HEADER (drag handle, minimize/close) ----- */
    .menu-header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 0 6px 10px 16px;
      cursor: grab;
      user-select: none;
    }

    .menu-header:active {
      cursor: grabbing;
    }

    .menu-title {
      font-size: 1.1rem;
      font-weight: 800;
      letter-spacing: 2px;
      background: linear-gradient(90deg, #ff0040, #ffb300, #00ff88, #00a6ff, #c800ff);
      background-size: 300% 100%;
      -webkit-background-clip: text;
      background-clip: text;
      -webkit-text-fill-color: transparent;
      animation: rgbRotate 3s infinite linear;
      text-shadow: 0 0 30px rgba(255, 255, 255, 0.2);
    }

    .header-actions {
      display: flex;
      gap: 12px;
    }

    .icon-btn {
      width: 36px;
      height: 36px;
      border-radius: 50%;
      background: rgba(255, 255, 255, 0.06);
      border: 1px solid rgba(255, 255, 255, 0.1);
      display: flex;
      align-items: center;
      justify-content: center;
      cursor: pointer;
      transition: all 0.2s;
      color: #fff;
      font-size: 1.2rem;
    }

    .icon-btn:hover {
      background: rgba(255, 255, 255, 0.14);
      transform: scale(1.06);
    }

    .icon-btn:active {
      transform: scale(0.92);
    }

    /* ----- TABS ----- */
    .tabs {
      display: flex;
      gap: 6px;
      overflow-x: auto;
      padding: 4px 2px 14px;
      scrollbar-width: none;
      -ms-overflow-style: none;
      flex-wrap: nowrap;
    }

    .tabs::-webkit-scrollbar {
      display: none;
    }

    .tab-btn {
      flex: 0 0 auto;
      padding: 10px 14px;
      border-radius: 28px;
      background: rgba(255, 255, 255, 0.04);
      border: 1px solid rgba(255, 255, 255, 0.08);
      color: #b0b8d0;
      font-weight: 600;
      font-size: 0.8rem;
      display: flex;
      align-items: center;
      gap: 6px;
      transition: all 0.25s ease;
      cursor: pointer;
      letter-spacing: 0.3px;
      white-space: nowrap;
      backdrop-filter: blur(8px);
      box-shadow: 0 0 0 0 transparent;
    }

    .tab-btn .tab-icon {
      font-size: 1rem;
      filter: drop-shadow(0 0 4px currentColor);
    }

    .tab-btn.active {
      color: #fff;
      background: rgba(255, 255, 255, 0.12);
      border-color: rgba(255, 255, 255, 0.3);
      box-shadow: 0 0 14px #ff0040, 0 0 28px #ff0040, 0 0 40px rgba(200, 0, 255, 0.4);
      animation: tabGlow 2s infinite alternate;
    }

    @keyframes tabGlow {
      0% { box-shadow: 0 0 12px #ff0040, 0 0 24px #ff0040; }
      50% { box-shadow: 0 0 18px #00a6ff, 0 0 36px #00a6ff; }
      100% { box-shadow: 0 0 12px #c800ff, 0 0 24px #c800ff; }
    }

    /* ----- CONTENT (tab pages) ----- */
    .tab-content {
      flex: 1;
      overflow-y: auto;
      padding: 6px 2px 10px;
      scrollbar-width: thin;
      scrollbar-color: #444 #1a1a2a;
    }

    .tab-content::-webkit-scrollbar {
      width: 4px;
    }

    .tab-content::-webkit-scrollbar-track {
      background: transparent;
    }

    .tab-content::-webkit-scrollbar-thumb {
      background: #444a5a;
      border-radius: 10px;
    }

    .tab-page {
      display: none;
      flex-direction: column;
      gap: 12px;
    }

    .tab-page.active {
      display: flex;
    }

    /* ----- FEATURE ROW / SQUARE BUTTONS ----- */
    .feature-item {
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 12px 12px 12px 16px;
      background: rgba(255, 255, 255, 0.03);
      border-radius: 22px;
      border: 1px solid rgba(255, 255, 255, 0.06);
      backdrop-filter: blur(8px);
      transition: all 0.2s;
      position: relative;
      box-shadow: 0 4px 12px rgba(0, 0, 0, 0.5);
    }

    .feature-item:hover {
      background: rgba(255, 255, 255, 0.06);
      border-color: rgba(255, 255, 255, 0.15);
    }

    .feature-left {
      display: flex;
      align-items: center;
      gap: 14px;
    }

    .feature-icon {
      width: 44px;
      height: 44px;
      border-radius: 16px;
      background: rgba(255, 255, 255, 0.06);
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 1.6rem;
      box-shadow: 0 0 18px rgba(0, 166, 255, 0.3);
      transition: box-shadow 0.3s;
    }

    .feature-item:hover .feature-icon {
      box-shadow: 0 0 24px #c800ff, 0 0 40px #ff0040;
    }

    .feature-label {
      font-weight: 600;
      font-size: 0.95rem;
      color: #eef2ff;
      letter-spacing: 0.3px;
    }

    .feature-sub {
      font-size: 0.7rem;
      color: #8f98b0;
      margin-top: 2px;
    }

    /* ----- TOGGLE SWITCH (ON/OFF with animation) ----- */
    .toggle-switch {
      position: relative;
      width: 52px;
      height: 28px;
      flex-shrink: 0;
      background: #1e2230;
      border-radius: 40px;
      border: 1px solid rgba(255, 255, 255, 0.12);
      cursor: pointer;
      transition: background 0.3s ease, box-shadow 0.3s;
      box-shadow: inset 0 2px 6px rgba(0, 0, 0, 0.6);
    }

    .toggle-switch::after {
      content: '';
      position: absolute;
      top: 3px;
      left: 3px;
      width: 20px;
      height: 20px;
      border-radius: 50%;
      background: #fff;
      transition: transform 0.3s cubic-bezier(0.34, 1.56, 0.64, 1), background 0.2s;
      box-shadow: 0 0 12px rgba(0, 166, 255, 0.8);
    }

    .toggle-switch.on {
      background: #00a6ff;
      box-shadow: 0 0 18px #00a6ff, 0 0 34px #00a6ff;
    }

    .toggle-switch.on::after {
      transform: translateX(24px);
      background: #fff;
      box-shadow: 0 0 18px #ffb300, 0 0 30px #ff0040;
    }

    /* for square style button (visual look) we use same toggle but add extra class */
    .square-toggle .toggle-switch {
      width: 60px;
      height: 32px;
    }

    .square-toggle .toggle-switch::after {
      width: 24px;
      height: 24px;
    }

    .square-toggle .toggle-switch.on::after {
      transform: translateX(28px);
    }

    /* ----- MINIMIZED STATE ----- */
    .menu-panel.minimized {
      transform: translate(-50%, -50%) scale(0.7);
      opacity: 0.4;
      pointer-events: none;
    }

    /* ----- UTILITY ----- */
    .badge {
      background: #ff0040;
      border-radius: 99px;
      padding: 2px 8px;
      font-size: 0.65rem;
      font-weight: 700;
      margin-left: 6px;
      color: white;
      box-shadow: 0 0 12px #ff0040;
    }

    /* responsive touch */
    @media (max-width: 480px) {
      .menu-panel {
        width: 96vw;
        padding: 16px 10px 12px;
        border-radius: 32px;
      }
      .feature-icon {
        width: 38px;
        height: 38px;
        font-size: 1.3rem;
      }
      .feature-label {
        font-size: 0.85rem;
      }
      .tab-btn {
        padding: 8px 12px;
        font-size: 0.7rem;
      }
    }
  </style>
</head>
<body>

  <!-- LOADING SCREEN -->
  <div class="loading-screen" id="loadingScreen">
    <div class="loading-logo">TSB PREMIUM</div>
    <div class="progress-bar-container">
      <div class="progress-bar-fill" id="progressFill" style="width: 0%;"></div>
    </div>
    <div class="loading-text" id="loadingText">Initializing Delta Engine...</div>
  </div>

  <!-- FLOATING RGB BUTTON -->
  <button class="fab" id="fabButton" aria-label="Open Menu">
    <svg viewBox="0 0 24 24" width="32" height="32">
      <path d="M12 2L2 7v10l10 5 10-5V7l-10-5zm0 2.3l7 3.5v7.4l-7 3.5-7-3.5V7.8l7-3.5zM12 7.5l-5 2.5v5l5 2.5 5-2.5v-5l-5-2.5z"/>
    </svg>
  </button>

  <!-- MAIN MENU PANEL (initially hidden, draggable) -->
  <div class="menu-panel glass-panel" id="menuPanel">
    <!-- HEADER -->
    <div class="menu-header" id="dragHandle">
      <div class="menu-title">DELTA · TSB</div>
      <div class="header-actions">
        <div class="icon-btn" id="minimizeBtn" title="Minimize">—</div>
        <div class="icon-btn" id="closeBtn" title="Close">✕</div>
      </div>
    </div>

    <!-- TABS -->
    <div class="tabs" id="tabsContainer">
      <div class="tab-btn active" data-tab="combat"><span class="tab-icon">⚔️</span> Combat</div>
      <div class="tab-btn" data-tab="autoskills"><span class="tab-icon">✨</span> Auto Skills</div>
      <div class="tab-btn" data-tab="combos"><span class="tab-icon">🔗</span> Combos</div>
      <div class="tab-btn" data-tab="target"><span class="tab-icon">🎯</span> Target</div>
      <div class="tab-btn" data-tab="visuals"><span class="tab-icon">🎨</span> Visuals</div>
      <div class="tab-btn" data-tab="settings"><span class="tab-icon">⚙️</span> Settings</div>
    </div>

    <!-- CONTENT -->
    <div class="tab-content" id="tabContent">
      <!-- COMBAT -->
      <div class="tab-page active" id="tab-combat">
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">⚡</div>
            <div><div class="feature-label">Auto Attack</div><div class="feature-sub">Smart target locking</div></div>
          </div>
          <div class="toggle-switch on" data-toggle="autoAttack"></div>
        </div>
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">🛡️</div>
            <div><div class="feature-label">Kill Aura</div><div class="feature-sub">Radius 12m</div></div>
          </div>
          <div class="toggle-switch" data-toggle="killAura"></div>
        </div>
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">💥</div>
            <div><div class="feature-label">Crit Boost</div><div class="feature-sub">+32% damage</div></div>
          </div>
          <div class="toggle-switch on" data-toggle="critBoost"></div>
        </div>
      </div>

      <!-- AUTO SKILLS -->
      <div class="tab-page" id="tab-autoskills">
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">🌀</div>
            <div><div class="feature-label">Auto Skill 1</div><div class="feature-sub">Fireball</div></div>
          </div>
          <div class="toggle-switch on" data-toggle="autoSkill1"></div>
        </div>
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">❄️</div>
            <div><div class="feature-label">Auto Skill 2</div><div class="feature-sub">Frost Nova</div></div>
          </div>
          <div class="toggle-switch on" data-toggle="autoSkill2"></div>
        </div>
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">⚡</div>
            <div><div class="feature-label">Auto Ultimate</div><div class="feature-sub">On cooldown</div></div>
          </div>
          <div class="toggle-switch" data-toggle="autoUlt"></div>
        </div>
      </div>

      <!-- COMBOS -->
      <div class="tab-page" id="tab-combos">
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">🔗</div>
            <div><div class="feature-label">Combo #1</div><div class="feature-sub">Dash · Slash · Burst</div></div>
          </div>
          <div class="toggle-switch on" data-toggle="combo1"></div>
        </div>
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">🌀</div>
            <div><div class="feature-label">Combo #2</div><div class="feature-sub">Whirlwind · Stun</div></div>
          </div>
          <div class="toggle-switch" data-toggle="combo2"></div>
        </div>
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">💢</div>
            <div><div class="feature-label">Infinite Combo</div><div class="feature-sub">Loop mode</div></div>
          </div>
          <div class="toggle-switch" data-toggle="infiniteCombo"></div>
        </div>
      </div>

      <!-- TARGET SETTINGS -->
      <div class="tab-page" id="tab-target">
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">🎯</div>
            <div><div class="feature-label">Low HP Priority</div><div class="feature-sub">Focus weak enemies</div></div>
          </div>
          <div class="toggle-switch on" data-toggle="lowHp"></div>
        </div>
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">👑</div>
            <div><div class="feature-label">Boss Priority</div><div class="feature-sub">Always target boss</div></div>
          </div>
          <div class="toggle-switch" data-toggle="bossPriority"></div>
        </div>
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">👥</div>
            <div><div class="feature-label">Ignore Allies</div><div class="feature-sub">Don't hit teammates</div></div>
          </div>
          <div class="toggle-switch on" data-toggle="ignoreAllies"></div>
        </div>
      </div>

      <!-- VISUALS -->
      <div class="tab-page" id="tab-visuals">
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">🌈</div>
            <div><div class="feature-label">RGB ESP</div><div class="feature-sub">Glow outlines</div></div>
          </div>
          <div class="toggle-switch on" data-toggle="rgbEsp"></div>
        </div>
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">📦</div>
            <div><div class="feature-label">Bounding Box</div><div class="feature-sub">Show hitboxes</div></div>
          </div>
          <div class="toggle-switch" data-toggle="boundingBox"></div>
        </div>
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">💀</div>
            <div><div class="feature-label">Skeleton</div><div class="feature-sub">Bone display</div></div>
          </div>
          <div class="toggle-switch" data-toggle="skeleton"></div>
        </div>
      </div>

      <!-- SETTINGS -->
      <div class="tab-page" id="tab-settings">
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">🔊</div>
            <div><div class="feature-label">Sound Effects</div><div class="feature-sub">UI clicks</div></div>
          </div>
          <div class="toggle-switch on" data-toggle="soundFx"></div>
        </div>
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">🌙</div>
            <div><div class="feature-label">Dark Mode</div><div class="feature-sub">Always on</div></div>
          </div>
          <div class="toggle-switch on" data-toggle="darkMode"></div>
        </div>
        <div class="feature-item">
          <div class="feature-left">
            <div class="feature-icon">📌</div>
            <div><div class="feature-label">Remember Position</div><div class="feature-sub">Keep last location</div></div>
          </div>
          <div class="toggle-switch on" data-toggle="rememberPos"></div>
        </div>
      </div>
    </div>
  </div>

  <script>
    (function() {
      // ---------- LOADING SCREEN ----------
      const loadingScreen = document.getElementById('loadingScreen');
      const progressFill = document.getElementById('progressFill');
      const loadingText = document.getElementById('loadingText');
      let progress = 0;
      const progressInterval = setInterval(() => {
        progress += Math.random() * 14 + 6;
        if (progress >= 100) {
          progress = 100;
          clearInterval(progressInterval);
          progressFill.style.width = '100%';
          loadingText.innerText = 'Ready · TSB Hack Key: Zrompik';
          setTimeout(() => {
            loadingScreen.classList.add('hidden');
          }, 500);
        } else {
          progressFill.style.width = progress + '%';
        }
      }, 200);

      // ---------- FLOATING BUTTON & PANEL ----------
      const fab = document.getElementById('fabButton');
      const panel = document.getElementById('menuPanel');
      const dragHandle = document.getElementById('dragHandle');
      const minimizeBtn = document.getElementById('minimizeBtn');
      const closeBtn = document.getElementById('closeBtn');

      let panelOpen = false;

      fab.addEventListener('click', (e) => {
        e.stopPropagation();
        if (panelOpen) {
          closePanel();
        } else {
          openPanel();
        }
      });

      function openPanel() {
        panel.classList.add('open');
        panel.classList.remove('minimized');
        panelOpen = true;
      }

      function closePanel() {
        panel.classList.remove('open', 'minimized');
        panelOpen = false;
      }

      minimizeBtn.addEventListener('click', (e) => {
        e.stopPropagation();
        panel.classList.toggle('minimized');
        if (panel.classList.contains('minimized')) {
          panelOpen = false;
        } else {
          panelOpen = true;
        }
      });

      closeBtn.addEventListener('click', (e) => {
        e.stopPropagation();
        closePanel();
      });

      // ---------- DRAGGING (touch + mouse) ----------
      let isDragging = false;
      let startX, startY, panelStartX = 0, panelStartY = 0;
      let panelRect = panel.getBoundingClientRect();

      // set initial position relative to viewport
      function setPanelPosition(left, top) {
        // keep within viewport
        const maxLeft = window.innerWidth - panel.offsetWidth;
        const maxTop = window.innerHeight - panel.offsetHeight;
        left = Math.max(0, Math.min(left, maxLeft));
        top = Math.max(0, Math.min(top, maxTop));
        panel.style.left = left + 'px';
        panel.style.top = top + 'px';
        panel.style.transform = 'none'; // override centering
        panel.style.position = 'fixed';
        // remove translate from css by setting left/top? we need to handle transform.
        // easier: use left/top and override transform.
        // we have transform: translate(-50%,-50%) initially. to make dragging clean, we set transform: none.
        // but panel already has transform in .menu-panel. we will override via style.
      }

      // Because css has transform: translate(-50%,-50%), we need to convert.
      // Better: when user starts drag, compute current left/top relative to viewport.
      function initDragPosition() {
        const rect = panel.getBoundingClientRect();
        panel.style.transform = 'none';
        panel.style.left = rect.left + 'px';
        panel.style.top = rect.top + 'px';
        panel.style.position = 'fixed';
        panelRect = panel.getBoundingClientRect();
      }

      // Drag start
      function dragStart(e) {
        if (!panelOpen && !panel.classList.contains('minimized')) return;
        // only if target is header or header elements
        if (e.target.closest('.header-actions') || e.target.closest('.icon-btn')) return;
        if (!e.target.closest('#dragHandle')) return;

        e.preventDefault();
        isDragging = true;

        const clientX = e.type.includes('touch') ? e.touches[0].clientX : e.clientX;
        const clientY = e.type.includes('touch') ? e.touches[0].clientY : e.clientY;

        const rect = panel.getBoundingClientRect();
        panel.style.transform = 'none';
        panel.style.left = rect.left + 'px';
        panel.style.top = rect.top + 'px';
        panel.style.position = 'fixed';

        startX = clientX;
        startY = clientY;
        panelStartX = rect.left;
        panelStartY = rect.top;

        document.addEventListener('mousemove', dragMove);
        document.addEventListener('touchmove', dragMove, { passive: false });
        document.addEventListener('mouseup', dragEnd);
        document.addEventListener('touchend', dragEnd);
      }

      function dragMove(e) {
        if (!isDragging) return;
        e.preventDefault();
        const clientX = e.type.includes('touch') ? e.touches[0].clientX : e.clientX;
        const clientY = e.type.includes('touch') ? e.touches[0].clientY : e.clientY;
        const dx = clientX - startX;
        const dy = clientY - startY;
        let newLeft = panelStartX + dx;
        let newTop = panelStartY + dy;

        const maxLeft = window.innerWidth - panel.offsetWidth;
        const maxTop = window.innerHeight - panel.offsetHeight;
        newLeft = Math.max(0, Math.min(newLeft, maxLeft));
        newTop = Math.max(0, Math.min(newTop, maxTop));

        panel.style.left = newLeft + 'px';
        panel.style.top = newTop + 'px';
      }

      function dragEnd(e) {
        if (!isDragging) return;
        isDragging = false;
        document.removeEventListener('mousemove', dragMove);
        document.removeEventListener('touchmove', dragMove);
        document.removeEventListener('mouseup', dragEnd);
        document.removeEventListener('touchend', dragEnd);

        // Save position if remember toggle ON
        const rememberToggle = document.querySelector('[data-toggle="rememberPos"]');
        const remember = rememberToggle ? rememberToggle.classList.contains('on') : true;
        if (remember) {
          const rect = panel.getBoundingClientRect();
          localStorage.setItem('tsbMenuLeft', rect.left);
          localStorage.setItem('tsbMenuTop', rect.top);
        }
      }

      dragHandle.addEventListener('mousedown', dragStart);
      dragHandle.addEventListener('touchstart', dragStart, { passive: false });

      // load saved position
      function loadSavedPosition() {
        const savedLeft = localStorage.getItem('tsbMenuLeft');
        const savedTop = localStorage.getItem('tsbMenuTop');
        if (savedLeft && savedTop) {
          panel.style.transform = 'none';
          panel.style.left = savedLeft + 'px';
          panel.style.top = savedTop + 'px';
          panel.style.position = 'fixed';
        }
      }
      loadSavedPosition();

      // ---------- TABS ----------
      const tabBtns = document.querySelectorAll('.tab-btn');
      const tabPages = document.querySelectorAll('.tab-page');

      tabBtns.forEach(btn => {
        btn.addEventListener('click', () => {
          const tabId = btn.dataset.tab;
          tabBtns.forEach(b => b.classList.remove('active'));
          btn.classList.add('active');
          tabPages.forEach(page => page.classList.remove('active'));
          document.getElementById('tab-' + tabId)?.classList.add('active');
        });
      });

      // ---------- TOGGLE SWITCHES ----------
      const toggles = document.querySelectorAll('.toggle-switch');
      toggles.forEach(t => {
        t.addEventListener('click', (e) => {
          e.stopPropagation();
          t.classList.toggle('on');
        });
      });

      // ---------- FORCE PANEL DRAG NOT TO CONFLICT WITH TABS -------------
      // Buttons inside header should not trigger drag
      // already handled by dragStart check

      // ---------- CLOSE ON OUTSIDE? optional, but keeps menu open --------
      // Actually keep panel open while tapping FAB toggles.

      // ---------- PREVENT TOUCH SCROLL WHEN DRAGGING --------
      // already handled by preventDefault

      // ---------- ENSURE FAB TOGGLES ----------
      // already done

      // ---------- REMEMBER POSITION WHEN PANEL MOVES VIA DRAG --------
      // already on dragEnd

      // ---------- ALSO SAVE ON CLOSE? good practice --------
      window.addEventListener('beforeunload', () => {
        const rect = panel.getBoundingClientRect();
        if (rect.left && rect.top) {
          localStorage.setItem('tsbMenuLeft', rect.left);
          localStorage.setItem('tsbMenuTop', rect.top);
        }
      });

      // ensure panel is in view even if saved position offscreen
      setTimeout(() => {
        const rect = panel.getBoundingClientRect();
        if (rect.left < 0 || rect.top < 0 || rect.left > window.innerWidth || rect.top > window.innerHeight) {
          panel.style.left = '50%';
          panel.style.top = '50%';
          panel.style.transform = 'translate(-50%, -50%)';
          panel.style.position = 'fixed';
        } else if (localStorage.getItem('tsbMenuLeft')) {
          // keep saved
        } else {
          // default centered
          panel.style.transform = 'translate(-50%, -50%)';
          panel.style.left = '50%';
          panel.style.top = '50%';
          panel.style.position = 'fixed';
        }
      }, 100);

    })();
  </script>
</body>
</html>
