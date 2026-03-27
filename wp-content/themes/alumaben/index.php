<!DOCTYPE html>
<html <?php language_attributes(); ?>>
<head>
  <meta charset="<?php bloginfo('charset'); ?>">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><?php bloginfo('name'); ?></title>
  <?php wp_head(); ?>
</head>
<body <?php body_class(); ?>>
  <button id="change-bg">Changer le background</button>

  <script>
    const colors = ['#ffffff', '#f0e6ff', '#e6f0ff', '#e6fff0', '#fff5e6', '#ffe6e6', '#e6fffa', '#1a1a2e'];
    let current = 0;

    document.getElementById('change-bg').addEventListener('click', function () {
      current = (current + 1) % colors.length;
      document.body.style.backgroundColor = colors[current];
    });
  </script>
  <?php wp_footer(); ?>
</body>
</html>
