#!/usr/bin/env node

/**
 * Performance Audit Script
 * Analyzes the codebase for performance bottlenecks and provides optimization recommendations
 */

const fs = require('fs');
const path = require('path');

class PerformanceAuditor {
    constructor() {
        this.issues = [];
        this.recommendations = [];
        this.metrics = {};
    }

    async auditCodebase() {
        console.log('🔍 Starting performance audit...\n');

        // Check HTML file
        this.auditHTMLFile();
        
        // Check CSS files
        this.auditCSSFiles();
        
        // Check images
        this.auditImages();
        
        // Check bundle size
        this.auditBundleSize();
        
        // Generate report
        this.generateReport();
    }

    auditHTMLFile() {
        console.log('📄 Auditing HTML file...');
        
        try {
            const htmlContent = fs.readFileSync('index.html', 'utf8');
            
            // Check for critical issues
            if (htmlContent.includes('<script>') && !htmlContent.includes('defer') && !htmlContent.includes('async')) {
                this.issues.push({
                    type: 'Critical',
                    category: 'JavaScript Loading',
                    description: 'Scripts without defer/async attributes block rendering',
                    impact: 'High',
                    recommendation: 'Add defer or async attributes to non-critical scripts'
                });
            }

            if (!htmlContent.includes('viewport')) {
                this.issues.push({
                    type: 'Warning',
                    category: 'Mobile Optimization',
                    description: 'Missing viewport meta tag',
                    impact: 'Medium',
                    recommendation: 'Add viewport meta tag for mobile responsiveness'
                });
            }

            if (!htmlContent.includes('charset')) {
                this.issues.push({
                    type: 'Warning',
                    category: 'Encoding',
                    description: 'Missing charset declaration',
                    impact: 'Low',
                    recommendation: 'Add UTF-8 charset meta tag'
                });
            }

            // Check for inline styles
            const inlineStyleMatches = htmlContent.match(/<style[^>]*>[\s\S]*?<\/style>/g);
            if (inlineStyleMatches) {
                this.metrics.inlineCSSSize = inlineStyleMatches.reduce((total, style) => {
                    return total + style.replace(/<style[^>]*>|<\/style>/g, '').length;
                }, 0);
            }

            console.log('✅ HTML audit complete');
        } catch (error) {
            console.log('❌ Error reading HTML file:', error.message);
        }
    }

    auditCSSFiles() {
        console.log('🎨 Auditing CSS files...');
        
        try {
            const cssFiles = ['Style.css'];
            
            cssFiles.forEach(file => {
                if (fs.existsSync(file)) {
                    const stats = fs.statSync(file);
                    const content = fs.readFileSync(file, 'utf8');
                    
                    this.metrics[`${file}Size`] = stats.size;
                    this.metrics[`${file}Lines`] = content.split('\n').length;
                    
                    // Check for unused CSS
                    if (content.length > 0) {
                        const selectors = content.match(/[.#][a-zA-Z][a-zA-Z0-9_-]*/g) || [];
                        this.metrics[`${file}Selectors`] = selectors.length;
                    }
                }
            });
            
            console.log('✅ CSS audit complete');
        } catch (error) {
            console.log('❌ Error reading CSS files:', error.message);
        }
    }

    auditImages() {
        console.log('🖼️  Auditing images...');
        
        try {
            const imageFiles = ['profile_photo.jpg', 'wanyu blog.jpg'];
            
            imageFiles.forEach(file => {
                if (fs.existsSync(file)) {
                    const stats = fs.statSync(file);
                    const sizeInKB = Math.round(stats.size / 1024);
                    
                    this.metrics[`${file}Size`] = sizeInKB;
                    
                    // Check for oversized images
                    if (sizeInKB > 100) {
                        this.issues.push({
                            type: 'Warning',
                            category: 'Image Optimization',
                            description: `Image ${file} is ${sizeInKB}KB - consider optimization`,
                            impact: 'Medium',
                            recommendation: `Optimize ${file} to under 100KB for web delivery`
                        });
                    }
                    
                    if (sizeInKB > 500) {
                        this.issues.push({
                            type: 'Critical',
                            category: 'Image Optimization',
                            description: `Image ${file} is ${sizeInKB}KB - severely oversized`,
                            impact: 'High',
                            recommendation: `Immediately optimize ${file} - consider WebP format`
                        });
                    }
                }
            });
            
            console.log('✅ Image audit complete');
        } catch (error) {
            console.log('❌ Error reading image files:', error.message);
        }
    }

    auditBundleSize() {
        console.log('📦 Auditing bundle size...');
        
        try {
            let totalSize = 0;
            const files = ['index.html', 'Style.css', 'profile_photo.jpg', 'wanyu blog.jpg'];
            
            files.forEach(file => {
                if (fs.existsSync(file)) {
                    const stats = fs.statSync(file);
                    totalSize += stats.size;
                }
            });
            
            this.metrics.totalBundleSize = Math.round(totalSize / 1024); // KB
            
            if (this.metrics.totalBundleSize > 500) {
                this.issues.push({
                    type: 'Warning',
                    category: 'Bundle Size',
                    description: `Total bundle size is ${this.metrics.totalBundleSize}KB`,
                    impact: 'Medium',
                    recommendation: 'Consider code splitting and lazy loading for better performance'
                });
            }
            
            console.log('✅ Bundle size audit complete');
        } catch (error) {
            console.log('❌ Error calculating bundle size:', error.message);
        }
    }

    generateReport() {
        console.log('\n📊 PERFORMANCE AUDIT REPORT');
        console.log('=' .repeat(50));
        
        // Metrics
        console.log('\n📈 METRICS:');
        Object.entries(this.metrics).forEach(([key, value]) => {
            if (key.includes('Size')) {
                console.log(`  ${key}: ${value}KB`);
            } else {
                console.log(`  ${key}: ${value}`);
            }
        });
        
        // Issues
        if (this.issues.length > 0) {
            console.log('\n⚠️  ISSUES FOUND:');
            this.issues.forEach((issue, index) => {
                console.log(`\n  ${index + 1}. [${issue.type}] ${issue.category}`);
                console.log(`     Description: ${issue.description}`);
                console.log(`     Impact: ${issue.impact}`);
                console.log(`     Recommendation: ${issue.recommendation}`);
            });
        } else {
            console.log('\n✅ No performance issues found!');
        }
        
        // Recommendations
        console.log('\n💡 GENERAL OPTIMIZATION RECOMMENDATIONS:');
        console.log('  1. Use WebP images with JPEG fallbacks');
        console.log('  2. Implement lazy loading for images below the fold');
        console.log('  3. Minify CSS and HTML in production');
        console.log('  4. Enable GZIP compression on your server');
        console.log('  5. Use a CDN for static assets');
        console.log('  6. Implement critical CSS inlining');
        console.log('  7. Add resource hints (preload, prefetch)');
        
        console.log('\n🚀 Performance audit complete!');
    }
}

// Run the audit
const auditor = new PerformanceAuditor();
auditor.auditCodebase().catch(console.error);