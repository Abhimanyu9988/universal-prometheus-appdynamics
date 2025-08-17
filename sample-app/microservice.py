#!/usr/bin/env python3
"""
Sample E-commerce Microservice with Prometheus Metrics
Demonstrates comprehensive metrics for AppDynamics integration

This application simulates a realistic e-commerce microservice with:
- Order processing endpoints
- User management
- Database operations  
- Cache interactions
- Business metrics (revenue, conversions, etc.)
- Infrastructure metrics (connections, memory, etc.)
"""

import time
import random
import threading
import json
from datetime import datetime, timedelta
from flask import Flask, request, jsonify
from prometheus_client import (
    Counter, Gauge, Histogram, Summary, Info, Enum,
    generate_latest, CONTENT_TYPE_LATEST, CollectorRegistry
)

# Create Flask app
app = Flask(__name__)

# Create custom registry to avoid conflicts
registry = CollectorRegistry()

# ============================================================================
# BUSINESS METRICS
# ============================================================================

# Order Processing Metrics
orders_total = Counter(
    'orders_processed_total',
    'Total orders processed by the system',
    ['product_category', 'region', 'payment_method'],
    registry=registry
)

order_value = Histogram(
    'order_value_dollars',
    'Order value in USD',
    ['product_category', 'customer_tier'],
    buckets=(10, 50, 100, 250, 500, 1000, 2500, 5000),
    registry=registry
)

order_processing_time = Histogram(
    'order_processing_duration_seconds',
    'Time spent processing orders',
    ['product_category', 'complexity'],
    buckets=(0.1, 0.5, 1.0, 2.5, 5.0, 10.0, 30.0),
    registry=registry
)

revenue_total = Counter(
    'revenue_total_dollars',
    'Total revenue generated',
    ['product_category', 'region'],
    registry=registry
)

# User Activity Metrics
active_users = Gauge(
    'active_users_current',
    'Current number of active users',
    ['user_type', 'subscription_tier'],
    registry=registry
)

user_sessions = Counter(
    'user_sessions_total',
    'Total user sessions',
    ['device_type', 'browser'],
    registry=registry
)

cart_abandonment = Counter(
    'cart_abandonment_total',
    'Total cart abandonments',
    ['abandonment_stage', 'user_type'],
    registry=registry
)

# Conversion Metrics
conversion_rate = Gauge(
    'conversion_rate_percentage',
    'Current conversion rate percentage',
    ['traffic_source', 'product_category'],
    registry=registry
)

# ============================================================================
# INFRASTRUCTURE METRICS
# ============================================================================

# Database Metrics
database_connections = Gauge(
    'database_connections_active',
    'Active database connections',
    ['database_name', 'connection_type'],
    registry=registry
)

database_query_duration = Histogram(
    'database_query_duration_seconds',
    'Database query execution time',
    ['database_name', 'query_type'],
    buckets=(0.001, 0.005, 0.01, 0.05, 0.1, 0.5, 1.0, 5.0),
    registry=registry
)

database_errors = Counter(
    'database_errors_total',
    'Database errors encountered',
    ['database_name', 'error_type'],
    registry=registry
)

# Cache Metrics
cache_hits = Counter(
    'cache_hits_total',
    'Total cache hits',
    ['cache_type', 'cache_key_pattern'],
    registry=registry
)

cache_misses = Counter(
    'cache_misses_total',
    'Total cache misses',
    ['cache_type', 'cache_key_pattern'],
    registry=registry
)

cache_evictions = Counter(
    'cache_evictions_total',
    'Total cache evictions',
    ['cache_type', 'eviction_reason'],
    registry=registry
)

# Application Health Metrics
application_health_score = Gauge(
    'application_health_score',
    'Overall application health score (0-100)',
    registry=registry
)

memory_usage_bytes = Gauge(
    'memory_usage_bytes',
    'Memory usage in bytes',
    ['memory_type'],
    registry=registry
)

cpu_usage_percentage = Gauge(
    'cpu_usage_percentage',
    'CPU usage percentage',
    ['cpu_type'],
    registry=registry
)

# API Metrics
api_requests_total = Counter(
    'api_requests_total',
    'Total API requests',
    ['method', 'endpoint', 'status_code'],
    registry=registry
)

api_request_duration = Histogram(
    'api_request_duration_seconds',
    'API request duration',
    ['method', 'endpoint'],
    buckets=(0.01, 0.05, 0.1, 0.25, 0.5, 1.0, 2.5, 5.0, 10.0),
    registry=registry
)

# ============================================================================
# SAMPLE DATA GENERATORS
# ============================================================================

# Sample data for realistic metrics
PRODUCT_CATEGORIES = ['electronics', 'clothing', 'books', 'home_garden', 'sports', 'toys']
REGIONS = ['us_east', 'us_west', 'europe', 'asia_pacific', 'canada', 'latam']
PAYMENT_METHODS = ['credit_card', 'debit_card', 'paypal', 'apple_pay', 'google_pay', 'bank_transfer']
CUSTOMER_TIERS = ['bronze', 'silver', 'gold', 'platinum']
USER_TYPES = ['guest', 'registered', 'premium', 'enterprise']
SUBSCRIPTION_TIERS = ['free', 'basic', 'pro', 'enterprise']
DEVICE_TYPES = ['desktop', 'mobile', 'tablet']
BROWSERS = ['chrome', 'firefox', 'safari', 'edge', 'opera']
TRAFFIC_SOURCES = ['organic', 'paid_search', 'social', 'email', 'direct', 'referral']
DATABASES = ['user_db', 'order_db', 'inventory_db', 'analytics_db']
CACHE_TYPES = ['redis', 'memcached', 'application_cache']

# ============================================================================
# API ENDPOINTS
# ============================================================================

@app.route('/health')
def health():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'timestamp': datetime.utcnow().isoformat(),
        'version': '1.0.0',
        'uptime_seconds': time.time() - app.start_time
    })

@app.route('/api/orders', methods=['POST'])
def create_order():
    """Create a new order and update metrics"""
    start_time = time.time()
    
    try:
        # Simulate order processing
        product_category = random.choice(PRODUCT_CATEGORIES)
        region = random.choice(REGIONS)
        payment_method = random.choice(PAYMENT_METHODS)
        customer_tier = random.choice(CUSTOMER_TIERS)
        
        # Generate realistic order value based on category
        base_values = {
            'electronics': 500, 'clothing': 80, 'books': 25,
            'home_garden': 150, 'sports': 120, 'toys': 45
        }
        base_value = base_values.get(product_category, 100)
        order_value_amount = random.uniform(base_value * 0.5, base_value * 2.0)
        
        # Simulate processing time based on complexity
        complexity = 'simple' if order_value_amount < 100 else 'complex' if order_value_amount > 500 else 'medium'
        processing_time = random.uniform(0.1, 5.0) if complexity == 'simple' else random.uniform(1.0, 10.0)
        time.sleep(processing_time * 0.1)  # Simulate actual processing
        
        # Update metrics
        orders_total.labels(
            product_category=product_category,
            region=region,
            payment_method=payment_method
        ).inc()
        
        order_value.labels(
            product_category=product_category,
            customer_tier=customer_tier
        ).observe(order_value_amount)
        
        order_processing_time.labels(
            product_category=product_category,
            complexity=complexity
        ).observe(processing_time)
        
        revenue_total.labels(
            product_category=product_category,
            region=region
        ).inc(order_value_amount)
        
        # Update API metrics
        api_requests_total.labels(
            method='POST',
            endpoint='/api/orders',
            status_code='200'
        ).inc()
        
        api_request_duration.labels(
            method='POST',
            endpoint='/api/orders'
        ).observe(time.time() - start_time)
        
        return jsonify({
            'order_id': f'order-{random.randint(10000, 99999)}',
            'product_category': product_category,
            'region': region,
            'payment_method': payment_method,
            'customer_tier': customer_tier,
            'order_value': round(order_value_amount, 2),
            'processing_time': round(processing_time, 2),
            'status': 'created'
        }), 200
        
    except Exception as e:
        api_requests_total.labels(
            method='POST',
            endpoint='/api/orders',
            status_code='500'
        ).inc()
        
        return jsonify({'error': str(e)}), 500

@app.route('/api/users/<user_id>/session', methods=['POST'])
def create_user_session(user_id):
    """Create a user session"""
    start_time = time.time()
    
    device_type = random.choice(DEVICE_TYPES)
    browser = random.choice(BROWSERS)
    
    # Update session metrics
    user_sessions.labels(
        device_type=device_type,
        browser=browser
    ).inc()
    
    # Update API metrics
    api_requests_total.labels(
        method='POST',
        endpoint='/api/users/session',
        status_code='200'
    ).inc()
    
    api_request_duration.labels(
        method='POST',
        endpoint='/api/users/session'
    ).observe(time.time() - start_time)
    
    return jsonify({
        'session_id': f'session-{random.randint(100000, 999999)}',
        'user_id': user_id,
        'device_type': device_type,
        'browser': browser,
        'created_at': datetime.utcnow().isoformat()
    })

@app.route('/api/cart/abandon', methods=['POST'])
def abandon_cart():
    """Record cart abandonment"""
    start_time = time.time()
    
    abandonment_stage = random.choice(['product_view', 'cart_add', 'checkout_start', 'payment_info'])
    user_type = random.choice(USER_TYPES)
    
    cart_abandonment.labels(
        abandonment_stage=abandonment_stage,
        user_type=user_type
    ).inc()
    
    # Update API metrics
    api_requests_total.labels(
        method='POST',
        endpoint='/api/cart/abandon',
        status_code='200'
    ).inc()
    
    api_request_duration.labels(
        method='POST',
        endpoint='/api/cart/abandon'
    ).observe(time.time() - start_time)
    
    return jsonify({
        'abandonment_stage': abandonment_stage,
        'user_type': user_type,
        'timestamp': datetime.utcnow().isoformat()
    })

@app.route('/actuator/prometheus')
def metrics():
    """Prometheus metrics endpoint"""
    return generate_latest(registry), 200, {'Content-Type': CONTENT_TYPE_LATEST}

@app.route('/metrics')  # Alternative endpoint
def metrics_alt():
    """Alternative metrics endpoint"""
    return generate_latest(registry), 200, {'Content-Type': CONTENT_TYPE_LATEST}

# ============================================================================
# BACKGROUND SIMULATION
# ============================================================================

def simulate_user_activity():
    """Simulate realistic user activity in the background"""
    while True:
        try:
            # Simulate active users
            for user_type in USER_TYPES:
                for subscription_tier in SUBSCRIPTION_TIERS:
                    count = random.randint(5, 100)
                    active_users.labels(
                        user_type=user_type,
                        subscription_tier=subscription_tier
                    ).set(count)
            
            # Simulate conversion rates
            for traffic_source in TRAFFIC_SOURCES:
                for product_category in PRODUCT_CATEGORIES:
                    rate = random.uniform(1.5, 8.5)  # 1.5% to 8.5% conversion rate
                    conversion_rate.labels(
                        traffic_source=traffic_source,
                        product_category=product_category
                    ).set(rate)
            
            time.sleep(10)
            
        except Exception as e:
            print(f"Error in user activity simulation: {e}")
            time.sleep(5)

def simulate_infrastructure_metrics():
    """Simulate infrastructure metrics"""
    while True:
        try:
            # Database connections
            for db_name in DATABASES:
                for connection_type in ['read', 'write', 'admin']:
                    count = random.randint(5, 50)
                    database_connections.labels(
                        database_name=db_name,
                        connection_type=connection_type
                    ).set(count)
            
            # Cache metrics
            for cache_type in CACHE_TYPES:
                # Cache hits
                cache_hits.labels(
                    cache_type=cache_type,
                    cache_key_pattern='user_*'
                ).inc(random.randint(10, 100))
                
                cache_hits.labels(
                    cache_type=cache_type,
                    cache_key_pattern='product_*'
                ).inc(random.randint(5, 50))
                
                # Cache misses
                cache_misses.labels(
                    cache_type=cache_type,
                    cache_key_pattern='user_*'
                ).inc(random.randint(1, 10))
                
                # Cache evictions
                if random.random() < 0.1:  # 10% chance
                    cache_evictions.labels(
                        cache_type=cache_type,
                        eviction_reason='memory_pressure'
                    ).inc()
            
            # Application health
            health_score = random.randint(85, 100)
            application_health_score.set(health_score)
            
            # Memory usage
            memory_usage_bytes.labels(memory_type='heap').set(random.randint(500_000_000, 1_500_000_000))
            memory_usage_bytes.labels(memory_type='non_heap').set(random.randint(100_000_000, 300_000_000))
            
            # CPU usage
            cpu_usage_percentage.labels(cpu_type='system').set(random.uniform(10, 60))
            cpu_usage_percentage.labels(cpu_type='process').set(random.uniform(5, 30))
            
            time.sleep(15)
            
        except Exception as e:
            print(f"Error in infrastructure simulation: {e}")
            time.sleep(5)

def simulate_database_operations():
    """Simulate database operations"""
    while True:
        try:
            for db_name in DATABASES:
                for query_type in ['select', 'insert', 'update', 'delete']:
                    # Simulate query execution
                    execution_time = random.uniform(0.001, 2.0)
                    database_query_duration.labels(
                        database_name=db_name,
                        query_type=query_type
                    ).observe(execution_time)
                    
                    # Occasionally simulate errors
                    if random.random() < 0.02:  # 2% error rate
                        error_type = random.choice(['timeout', 'connection_lost', 'syntax_error', 'lock_timeout'])
                        database_errors.labels(
                            database_name=db_name,
                            error_type=error_type
                        ).inc()
            
            time.sleep(5)
            
        except Exception as e:
            print(f"Error in database simulation: {e}")
            time.sleep(5)

# ============================================================================
# APPLICATION STARTUP
# ============================================================================

def start_background_threads():
    """Start background threads for metric simulation"""
    threads = [
        threading.Thread(target=simulate_user_activity, daemon=True),
        threading.Thread(target=simulate_infrastructure_metrics, daemon=True),
        threading.Thread(target=simulate_database_operations, daemon=True)
    ]
    
    for thread in threads:
        thread.start()
    
    return threads

if __name__ == '__main__':
    # Record start time
    app.start_time = time.time()
    
    # Start background metric simulation
    print("🔄 Starting background metric simulation...")
    background_threads = start_background_threads()
    
    # Print startup information
    print("\n" + "="*60)
    print("🚀 E-commerce Microservice with Prometheus Metrics")
    print("="*60)
    print(f"📊 Metrics endpoint:     http://localhost:8080/actuator/prometheus")
    print(f"🏥 Health check:         http://localhost:8080/health")
    print(f"📦 Orders API:           POST http://localhost:8080/api/orders")
    print(f"👤 User sessions API:    POST http://localhost:8080/api/users/<id>/session")
    print(f"🛒 Cart abandon API:     POST http://localhost:8080/api/cart/abandon")
    print("="*60)
    print("💡 Tips:")
    print("   • Generate orders: curl -X POST http://localhost:8080/api/orders")
    print("   • Create session: curl -X POST http://localhost:8080/api/users/123/session")
    print("   • Record abandonment: curl -X POST http://localhost:8080/api/cart/abandon")
    print("   • View metrics: curl http://localhost:8080/actuator/prometheus")
    print("="*60)
    print("🎯 Background simulation running:")
    print("   • User activity metrics updating every 10 seconds")
    print("   • Infrastructure metrics updating every 15 seconds")
    print("   • Database operations simulated every 5 seconds")
    print("="*60)
    
    try:
        # Start Flask application
        app.run(host='0.0.0.0', port=8080, debug=False, threaded=True)
    except KeyboardInterrupt:
        print("\n🛑 Shutting down gracefully...")
    except Exception as e:
        print(f"❌ Error starting application: {e}")