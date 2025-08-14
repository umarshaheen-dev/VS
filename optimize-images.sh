#!/bin/bash

# Image Optimization Script for Web Performance
# This script optimizes images for better web delivery

echo "🚀 Starting image optimization..."

# Check if ImageMagick is installed
if ! command -v convert &> /dev/null; then
    echo "❌ ImageMagick not found. Installing..."
    sudo apt-get update
    sudo apt-get install -y imagemagick
fi

# Create optimized images directory
mkdir -p optimized-images

# Optimize profile photo (convert to WebP and resize)
echo "📸 Optimizing profile_photo.jpg..."
convert profile_photo.jpg -resize 300x300^ -gravity center -extent 300x300 -quality 85 optimized-images/profile_photo_optimized.jpg
convert profile_photo.jpg -resize 300x300^ -gravity center -extent 300x300 -quality 85 optimized-images/profile_photo.webp

# Optimize large blog image (convert to WebP and create multiple sizes)
echo "🖼️  Optimizing wanyu blog.jpg..."
convert "wanyu blog.jpg" -resize 800x600^ -gravity center -extent 800x600 -quality 80 optimized-images/blog_optimized.jpg
convert "wanyu blog.jpg" -resize 800x600^ -gravity center -extent 800x600 -quality 80 optimized-images/blog.webp

# Create thumbnail version
convert "wanyu blog.jpg" -resize 300x200^ -gravity center -extent 300x200 -quality 85 optimized-images/blog_thumbnail.jpg

echo "✅ Image optimization complete!"
echo "📁 Optimized images saved in 'optimized-images/' directory"
echo ""
echo "📊 File size comparison:"
echo "Original profile_photo.jpg: $(du -h profile_photo.jpg | cut -f1)"
echo "Optimized profile_photo.jpg: $(du -h optimized-images/profile_photo_optimized.jpg | cut -f1)"
echo "WebP profile_photo.webp: $(du -h optimized-images/profile_photo.webp | cut -f1)"
echo ""
echo "Original blog.jpg: $(du -h 'wanyu blog.jpg' | cut -f1)"
echo "Optimized blog.jpg: $(du -h optimized-images/blog_optimized.jpg | cut -f1)"
echo "WebP blog.webp: $(du -h optimized-images/blog.webp | cut -f1)"
echo ""
echo "💡 Tip: Use WebP images with JPEG fallbacks for best performance!"