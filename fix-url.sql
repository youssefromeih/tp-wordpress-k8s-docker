UPDATE wp_options 
SET option_value = 'http://127.0.0.1:54577'
WHERE option_name IN ('siteurl','home');
