proxy_intercept_errors on;
error_page 404 /404.html;
error_page 502 /502.html;
error_page 503 /503.html;
location ~ ^/(404|502|503)\.html$ {
    root /usr/share/nginx/errors;
    internal;
}
