<?php
/**
 * The main template file
 *
 * This is the most generic template file in a WordPress theme
 * and one of the two required files for a theme (the other being style.css).
 * It is used to display a page when nothing more specific matches a query.
 *
 * @package Alumaben
 */

// Fallback to front-page.php since it contains our main theme landing page.
if (file_exists(get_template_directory() . '/front-page.php')) {
    include get_template_directory() . '/front-page.php';
} else {
    // Basic fallback loop in case front-page.php is deleted.
    if (have_posts()) :
        while (have_posts()) : the_post();
            the_content();
        endwhile;
    endif;
}
