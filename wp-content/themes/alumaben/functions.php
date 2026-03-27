<?php
add_action('wp_enqueue_scripts', function () {
    wp_enqueue_style('alumaben-style', get_stylesheet_uri());
});

// Configure la page d'accueil automatiquement
add_action('wp_loaded', function () {
    $front_page = get_option('page_on_front');

    // Si aucune page d'accueil n'est définie, crée-la
    if (!$front_page) {
        $page_id = wp_insert_post([
            'post_title'    => 'Accueil',
            'post_content'  => '',
            'post_status'   => 'publish',
            'post_type'     => 'page',
        ]);

        if ($page_id && !is_wp_error($page_id)) {
            update_option('page_on_front', $page_id);
            update_option('show_on_front', 'page');
        }
    }
});
