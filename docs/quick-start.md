# Quick Start Guide

Get up and running with Universal Prometheus to AppDynamics integration in under 10 minutes!

## Prerequisites

✅ **AppDynamics Machine Agent** installed and configured  
✅ **Application** exposing Prometheus metrics (or use our sample app)  
✅ **Linux/Unix** environment with bash  
✅ **Root/sudo access** for installation  

## Step 1: Get the Code

```bash
# Clone the repository
git clone https://github.com/Abhimanyu9988/universal-prometheus-appdynamics.git
cd universal-prometheus-appdynamics
```

## Step 2: Start Sample Application (Optional)

If you don't have a Prometheus endpoint ready, use our sample application:

```bash
# Install Python dependencies
pip install -r requirements.txt

# Start the sample e-commerce microservice
python sample-app/microservice.py
```

The sample app will be available at:
- **Metrics**: http://localhost:8080/actuator/prometheus
- **Health**: http://localhost:8080/health
- **Orders API**: POST http://localhost:8080/api/orders

### Generate Sample Data

```bash
# Generate some orders
curl -X POST http://localhost:8080/api/orders
curl -X POST http://localhost:8080/api/orders
curl -X POST http://localhost:8080/api/orders

# Create user sessions
curl -X POST http://localhost:8080/api/users/user123/session
curl -X POST http://localhost:8080/api/users/user456/session

# Record cart abandonments
curl -X POST http://localhost:8080/api/cart/abandon
```

## Step 3: Install the Extension

### Automated Installation

```bash
# Install with default settings
sudo ./scripts/install.sh

# Or with custom configuration
sudo ./scripts/install.sh \
  --machine-agent-path /opt/appdynamics/machine-agent \
  --prometheus-endpoint http://localhost:8080/actuator/prometheus
```

### Manual Installation

```bash
# Copy extension files
sudo cp -r machine-agent-extension/UniversalPrometheusMonitor \
           /opt/appdynamics/machine-agent/monitors/

# Make script executable
sudo chmod +x /opt/appdynamics/machine-agent/monitors/UniversalPrometheusMonitor/UniversalPrometheusMonitor.sh

# Configure Prometheus endpoint (edit the script)
sudo nano /opt/appdynamics/machine-agent/monitors/UniversalPrometheusMonitor/UniversalPrometheusMonitor.sh

# Update this line:
PROMETHEUS_ENDPOINT="http://localhost:8080/actuator/prometheus"
```

## Step 4: Restart Machine Agent

```bash
# Using systemctl
sudo systemctl restart machine-agent

# Or using service script
sudo /opt/appdynamics/machine-agent/bin/machine-agent restart

# Or kill and start manually
sudo pkill -f machine-agent
sudo /opt/appdynamics/machine-agent/bin/machine-agent start
```

## Step 5: Verify Installation

### Check Machine Agent Logs

```bash
# Monitor for extension activity
tail -f /opt/appdynamics/machine-agent/logs/machine-agent.log | grep Universal

# Look for successful execution
grep "UniversalPrometheusMonitor" /opt/appdynamics/machine-agent/logs/machine-agent.log | tail -10
```

### Test Extension Manually

```bash
# Test the extension script directly
cd /opt/appdynamics/machine-agent/monitors/UniversalPrometheusMonitor
sudo ./UniversalPrometheusMonitor.sh

# Expected output:
# name=Custom Metrics|Monitoring|Connection Status,value=1,aggregator=OBSERVATION,time-rollup=CURRENT,cluster-rollup=INDIVIDUAL
# name=Custom Metrics|App|Orders Processed Total|Product Category Electronics|Region Us East,value=15,aggregator=OBSERVATION,time-rollup=CURRENT,cluster-rollup=COLLECTIVE
# ... more metrics ...
```

## Step 6: View Metrics in AppDynamics

After 2-3 minutes, check your AppDynamics Controller:

1. **Navigate to**: Applications → [Your Application] → Metric Browser
2. **Expand**: Application Infrastructure Performance → [Machine Agent Node] → Custom Metrics
3. **Look for**: 
   - **App** (your application metrics)
   - **Monitoring** (extension health metrics)

### Expected Metric Structure

```
Custom Metrics
├── App
│   ├── Orders Processed Total
│   │   ├── Product Category Electronics
│   │   │   ├── Region Us East
│   │   │   └── Region Europe
│   │   └── Product Category Clothing
│   │       └── Region Us West
│   ├── Active Users Current
│   │   ├── User Type Premium
│   │   └── User Type Standard
│   └── Database Connections Active
│       ├── Database Name User Db
│       └── Database Name Order Db
└── Monitoring
    ├── Connection Status
    ├── Total Metrics Processed
    └── Processing Duration Seconds
```

## Common Issues & Solutions

### ❌ No Metrics Appearing

**Check Connection**:
```bash
curl http://localhost:8080/actuator/prometheus
```

**Check Machine Agent Logs**:
```bash
tail -f /opt/appdynamics/machine-agent/logs/machine-agent.log | grep -i error
```

**Verify Extension Permissions**:
```bash
ls -la /opt/appdynamics/machine-agent/monitors/UniversalPrometheusMonitor/
```

### ❌ Connection Status = 0

**Test Endpoint Manually**:
```bash
curl -v http://localhost:8080/actuator/prometheus
```

**Check Firewall/Network**:
```bash
telnet localhost 8080
```

**Update Endpoint in Script**:
```bash
sudo nano /opt/appdynamics/machine-agent/monitors/UniversalPrometheusMonitor/UniversalPrometheusMonitor.sh
```

### ❌ Extension Not Running

**Check monitor.xml**:
```bash
cat /opt/appdynamics/machine-agent/monitors/UniversalPrometheusMonitor/monitor.xml
```

**Verify Machine Agent Configuration**:
```bash
cat /opt/appdynamics/machine-agent/conf/controller-info.xml
```

## Next Steps

### 🎯 Configure for Your Application

1. **Update Prometheus Endpoint**: Edit the script to point to your application
2. **Customize Business Names**: Add meaningful names in the BUSINESS_NAMES mapping
3. **Set Filtering**: Configure INCLUDE_PATTERNS and EXCLUDE_PATTERNS
4. **Adjust Limits**: Set MAX_METRICS based on your volume

### 📊 Create Dashboards

1. Navigate to **Dashboards & Reports** in AppDynamics
2. Create a new dashboard
3. Add widgets using your Custom Metrics
4. Set up alerts and health rules

### 🔧 Advanced Configuration

See [Configuration Reference](configuration.md) for:
- Advanced filtering options
- Custom aggregation settings
- Performance tuning
- Multi-environment setup

### 🚀 Production Deployment

See [Enterprise Deployment](enterprise-deployment.md) for:
- Security considerations
- Scaling strategies
- Monitoring and alerting
- High availability setup

## Getting Help

- **Issues**: [GitHub Issues](https://github.com/Abhimanyu9988/universal-prometheus-appdynamics/issues)
- **Discussions**: [GitHub Discussions](https://github.com/Abhimanyu9988/universal-prometheus-appdynamics/discussions)
- **Documentation**: [Full Documentation](../README.md)

## Success! 🎉

You now have universal Prometheus to AppDynamics integration running! Your metrics are automatically discovered, converted, and organized in AppDynamics.

**What's happening**:
- Extension runs every 60 seconds
- Discovers all Prometheus metrics automatically
- Converts snake_case to business-friendly names
- Preserves all label context as hierarchies
- Feeds metrics into AppDynamics for dashboards and alerts

**Next**: Start building dashboards and alerts with your new metrics!