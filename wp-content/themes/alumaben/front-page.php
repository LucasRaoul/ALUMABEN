<!DOCTYPE html>
<html <?php language_attributes(); ?>>
<head>
  <meta charset="<?php bloginfo('charset'); ?>">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><?php bloginfo('name'); ?></title>
  <?php wp_head(); ?>
</head>
<body <?php body_class(); ?>>
  <div class="container">
    <div class="logo-section">
      <svg class="logo" viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">
        <circle cx="50" cy="50" r="45" fill="none" stroke="currentColor" stroke-width="2"/>
        <text x="50" y="55" text-anchor="middle" font-size="40" font-weight="bold" fill="currentColor">A</text>
      </svg>
    </div>

    <div class="content">
      <h1 class="hidden-text">Bienvenue sur ALUMABEN</h1>
      <p class="hidden-text">Découvrez notre univers en révélant le texte</p>
      <p class="hidden-text">Changez les couleurs pour voir ce qui se cache</p>
    </div>

    <button id="change-color">Changer la couleur</button>
  </div>

  <script>
    const colors = ['#ffffff', '#1a1a2e', '#2d3561', '#0f3460', '#533483', '#1a5f5d', '#4a4e45'];
    let current = 0;

    document.getElementById('change-color').addEventListener('click', function () {
      current = (current + 1) % colors.length;
      document.body.style.backgroundColor = colors[current];
    });
  </script>
  <?php wp_footer(); ?>
</body>
</html>
