<?php
/*
Plugin Name: Satujurnal Custom Comment API
Description: Custom REST API endpoint for posting comments from Flutter app
Version: 1.0
Author: Satujurnal Dev
*/

add_action('rest_api_init', function () {
    register_rest_route('satujurnal/v1', '/comment', array(
        'methods' => 'POST',
        'callback' => 'satujurnal_post_comment',
        'permission_callback' => '__return_true',
    ));
});

function satujurnal_post_comment($request) {
    $params = $request->get_json_params();
    $secret = isset($params['secret']) ? $params['secret'] : '';
    if ($secret !== 'SATUJURNAL_SECRET_KEY') {
        return new WP_Error('forbidden', 'Invalid secret key', array('status' => 403));
    }
    $post_id = isset($params['post_id']) ? intval($params['post_id']) : 0;
    $author_name = isset($params['author_name']) ? sanitize_text_field($params['author_name']) : '';
    $author_email = isset($params['author_email']) ? sanitize_email($params['author_email']) : '';
    $content = isset($params['content']) ? wp_strip_all_tags($params['content']) : '';
    $parent = isset($params['parent']) ? intval($params['parent']) : 0;
    if (!$post_id || !$author_name || !$author_email || !$content) {
        return new WP_Error('missing_fields', 'Required fields missing', array('status' => 400));
    }
    $commentdata = array(
        'comment_post_ID' => $post_id,
        'comment_author' => $author_name,
        'comment_author_email' => $author_email,
        'comment_content' => $content,
        'comment_parent' => $parent,
        'comment_approved' => 1, // langsung publish tanpa moderasi
    );
    $comment_id = wp_new_comment($commentdata);
    if ($comment_id) {
        return array('success' => true, 'comment_id' => $comment_id);
    } else {
        return new WP_Error('failed', 'Failed to post comment', array('status' => 500));
    }
}
