<?php
// ============================================================
// PALETTE — set $bg_mode to one of the preset names below
// to change the default background color of the site.
//
// Available presets:
//   'dark'       — near-black         #0f0f0f
//   'light'      — off-white          #f5f6f8
//   'navy'       — deep navy blue     #0d1b2a
//   'forest'     — dark forest green  #1a2e1a
//   'slate'      — cool dark grey     #1e2330
//   'cream'      — warm off-white     #fdf6ec
//   'blush'      — soft dusty rose    #f2e4e1
//   'midnight'   — deep blue-black    #0a0a1a
// ============================================================
$bg_mode = 2;
// ============================================================

$palettes = [
    1     => '#0f0f0f',
    2     => '#f5f6f8',
    3     => '#0d1b2a',
    4     => '#1a2e1a',
    5     => '#1e2330',
    6     => '#fdf6ec',
    7     => '#f2e4e1',
    8     => '#0a0a1a',
];

$bg_color   = $palettes[$bg_mode] ?? $palettes['dark'];
$logo_color = '#7a9fc2';
?>
<!DOCTYPE html>
<html <?php language_attributes(); ?>>
<head>
  <meta charset="<?php bloginfo('charset'); ?>">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><?php bloginfo('name'); ?></title>
  <style>
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
    html, body {
      background-color: <?php echo $bg_color; ?> !important;
    }
    body {
      min-height: 100vh;
      display: flex;
      align-items: center;
      justify-content: center;
      font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
      padding: 40px 24px;
    }
    .page-wrapper {
      display: flex;
      flex-direction: column;
      align-items: center;
      text-align: center;
    }
    .company-name {
      font-size: 18px;
      font-weight: 700;
      letter-spacing: 0.35em;
      text-transform: uppercase;
      margin-top: 20px;
    }

    /* Logo hover area */
    .logo-wrap {
      position: relative;
      display: inline-block;
      cursor: default;
    }

    /* Names popup */
    .names-popup {
      position: absolute;
      top: 50%;
      left: 50%;
      transform: translate(-50%, -50%);
      display: flex;
      flex-direction: row;
      gap: 28px;
      opacity: 0;
      pointer-events: none;
      transition: opacity 0.25s ease;
    }
    .logo-wrap:hover .names-popup { opacity: 1; }
    .logo-wrap:hover #logo-svg { opacity: 0.15; }

    #logo-svg {
      display: block;
      transition: opacity 0.25s ease;
    }

    .names-popup span {
      font-size: 26px;
      font-weight: 500;
      letter-spacing: 0.05em;
    }

    /* Color picker button */
    #bg-picker-wrap {
      position: fixed;
      bottom: 24px;
      right: 24px;
      display: flex;
      align-items: center;
      gap: 10px;
      background: rgba(255,255,255,0.08);
      border: 1px solid rgba(255,255,255,0.15);
      border-radius: 50px;
      padding: 8px 14px 8px 10px;
      backdrop-filter: blur(6px);
      cursor: pointer;
    }
    #bg-picker-wrap:hover { background: rgba(255,255,255,0.14); }
    #bg-color-input {
      width: 28px;
      height: 28px;
      border: none;
      border-radius: 50%;
      padding: 0;
      cursor: pointer;
      background: none;
      outline: none;
    }
    #bg-color-input::-webkit-color-swatch-wrapper { padding: 0; }
    #bg-color-input::-webkit-color-swatch { border: none; border-radius: 50%; }
    #bg-color-input::-moz-color-swatch { border: none; border-radius: 50%; }
    #bg-picker-label {
      font-size: 12px;
      color: rgba(255,255,255,0.5);
      letter-spacing: 0.05em;
      user-select: none;
    }
  </style>
  <?php wp_head(); ?>
</head>
<body <?php body_class(); ?>>

  <div class="page-wrapper">
    <div class="logo-wrap">
      <svg id="logo-svg" viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg" width="180" height="180">
        <circle id="logo-circle" cx="50" cy="50" r="45" fill="none" style="stroke:<?php echo $logo_color; ?>;" stroke-width="3"/>
        <text id="logo-letter" x="50" y="62" text-anchor="middle" font-size="46" font-weight="700" style="fill:<?php echo $logo_color; ?>;" font-family="Georgia, serif">A</text>
      </svg>
      <div class="names-popup">
        <span>Amy</span><span>Lucas</span><span>Marie</span><span>Benjouk</span>
      </div>
    </div>

    <span class="company-name" id="company-name">ALUMABEN</span>
    <span class="company-name" id="company-name">WOLA YA QUELQU'UN A COTÉ ?!!!</span>
    <p>vive le cesi</p>
  </div>

  <!-- Background color picker -->
  <div id="bg-picker-wrap" onclick="document.getElementById('bg-color-input').click()">
    <input type="color" id="bg-color-input" value="<?php echo $bg_color; ?>">
    <span id="bg-picker-label">Background</span>
  </div>

  <script>
    function luminance(hex) {
      const r = parseInt(hex.slice(1,3), 16) / 255;
      const g = parseInt(hex.slice(3,5), 16) / 255;
      const b = parseInt(hex.slice(5,7), 16) / 255;
      const toLinear = c => c <= 0.03928 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4);
      return 0.2126 * toLinear(r) + 0.7152 * toLinear(g) + 0.0722 * toLinear(b);
    }

    function applyColors(hex) {
      const isDark = luminance(hex) < 0.4;

      document.documentElement.style.setProperty('background-color', hex, 'important');
      document.body.style.setProperty('background-color', hex, 'important');

      const primary = isDark ? '#e8e8e8' : '#1a1a1a';
      const logo    = isDark ? '#7a9fc2' : '#1a3a5c';

      document.getElementById('company-name').style.setProperty('color', primary, 'important');
      document.getElementById('logo-circle').style.stroke = logo;
      document.getElementById('logo-letter').style.fill = logo;
      document.querySelectorAll('.names-popup span').forEach(el => {
        el.style.setProperty('color', primary, 'important');
      });
    }

    const input = document.getElementById('bg-color-input');
    input.addEventListener('input', function() { applyColors(this.value); });
    applyColors('<?php echo $bg_color; ?>');
  </script>

  <?php wp_footer(); ?>
</body>
</html>