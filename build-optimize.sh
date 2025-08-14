#!/bin/bash

# Build Optimization Script
# Optimizes the codebase for production deployment

echo "🏗️  Starting build optimization..."

# Create build directory
mkdir -p build

# Install minification tools if not present
if ! command -v html-minifier &> /dev/null; then
    echo "📦 Installing HTML minifier..."
    npm install -g html-minifier
fi

if ! command -v cleancss &> /dev/null; then
    echo "📦 Installing CSS minifier..."
    npm install -g clean-css-cli
fi

# Minify HTML
echo "📄 Minifying HTML..."
html-minifier --collapse-whitespace --remove-comments --remove-optional-tags --remove-redundant-attributes --remove-script-type-attributes --remove-tag-whitespace --use-short-doctype --minify-css true --minify-js true index.html -o build/index.html

# Minify CSS
echo "🎨 Minifying CSS..."
cleancss -o build/Style.css Style.css

# Copy and optimize images
echo "🖼️  Optimizing images..."
cp profile_photo.jpg build/
cp "wanyu blog.jpg" build/

# Create optimized image versions if ImageMagick is available
if command -v convert &> /dev/null; then
    echo "📸 Creating optimized image versions..."
    
    # Optimize profile photo
    convert profile_photo.jpg -resize 300x300^ -gravity center -extent 300x300 -quality 85 build/profile_photo_optimized.jpg
    
    # Optimize blog image
    convert "wanyu blog.jpg" -resize 800x600^ -gravity center -extent 800x600 -quality 80 build/blog_optimized.jpg
    
    # Create WebP versions
    convert profile_photo.jpg -resize 300x300^ -gravity center -extent 300x300 -quality 85 build/profile_photo.webp
    convert "wanyu blog.jpg" -resize 800x600^ -gravity center -extent 800x600 -quality 80 build/blog.webp
fi

# Create .htaccess for Apache optimization
echo "⚡ Creating .htaccess for server optimization..."
cat > build/.htaccess << 'EOF'
# Enable GZIP compression
<IfModule mod_deflate.c>
    AddOutputFilterByType DEFLATE text/plain
    AddOutputFilterByType DEFLATE text/html
    AddOutputFilterByType DEFLATE text/xml
    AddOutputFilterByType DEFLATE text/css
    AddOutputFilterByType DEFLATE application/xml
    AddOutputFilterByType DEFLATE application/xhtml+xml
    AddOutputFilterByType DEFLATE application/rss+xml
    AddOutputFilterByType DEFLATE application/javascript
    AddOutputFilterByType DEFLATE application/x-javascript
</IfModule>

# Set browser caching
<IfModule mod_expires.c>
    ExpiresActive on
    ExpiresByType text/css "access plus 1 year"
    ExpiresByType application/javascript "access plus 1 year"
    ExpiresByType image/png "access plus 1 year"
    ExpiresByType image/jpg "access plus 1 year"
    ExpiresByType image/jpeg "access plus 1 year"
    ExpiresByType image/webp "access plus 1 year"
    ExpiresByType image/gif "access plus 1 year"
</IfModule>

# Security headers
<IfModule mod_headers.c>
    Header always set X-Content-Type-Options nosniff
    Header always set X-Frame-Options DENY
    Header always set X-XSS-Protection "1; mode=block"
    Header always set Referrer-Policy "strict-origin-when-cross-origin"
</IfModule>
EOF

# Create nginx.conf for Nginx optimization
echo "🐘 Creating nginx.conf for Nginx optimization..."
cat > build/nginx.conf << 'EOF'
server {
    listen 80;
    server_name your-domain.com;
    root /var/www/html;
    index index.html;

    # GZIP compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/xml text/javascript application/javascript application/xml+rss application/json;

    # Browser caching
    location ~* \.(css|js|png|jpg|jpeg|gif|webp|ico|svg)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    # Security headers
    add_header X-Content-Type-Options nosniff;
    add_header X-Frame-Options DENY;
    add_header X-XSS-Protection "1; mode=block";
    add_header Referrer-Policy "strict-origin-when-cross-origin";

    location / {
        try_files $uri $uri/ /index.html;
    }
}
EOF

# Calculate size savings
echo "📊 Calculating optimization results..."
original_size=$(du -sb . | cut -f1)
build_size=$(du -sb build | cut -f1)
savings=$((original_size - build_size))
savings_percent=$((savings * 100 / original_size))

echo ""
echo "✅ Build optimization complete!"
echo "📁 Build files saved in 'build/' directory"
echo ""
echo "📈 OPTIMIZATION RESULTS:"
echo "  Original size: $((original_size / 1024))KB"
echo "  Build size: $((build_size / 1024))KB"
echo "  Size reduction: $((savings / 1024))KB ($savings_percent%)"
echo ""
echo "🚀 Your optimized website is ready for deployment!"
echo "💡 Deploy the contents of the 'build/' directory to your web server"