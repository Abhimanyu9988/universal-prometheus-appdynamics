# Universal Prometheus to AppDynamics Integration

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Python 3.7+](https://img.shields.io/badge/python-3.7+-blue.svg)](https://www.python.org/downloads/)
[![AppDynamics](https://img.shields.io/badge/AppDynamics-Compatible-orange.svg)](https://www.appdynamics.com/)
[![Prometheus](https://img.shields.io/badge/Prometheus-Compatible-red.svg)](https://prometheus.io/)

Transform ANY Prometheus metrics into AppDynamics Custom Metrics with zero application code changes. This solution automatically discovers, converts, and organizes Prometheus metrics into human-readable AppDynamics hierarchies.

![Architecture](docs/images/architecture.png)

## 🚀 Quick Start

### 1. Run the Sample Application

```bash
# Clone the repository
git clone https://github.com/Abhimanyu9988/universal-prometheus-appdynamics.git
cd universal-prometheus-appdynamics

# Install dependencies
pip install -r requirements.txt

# Start the sample microservice
python sample-app/microservice.py
```

Visit `http://localhost:8080/actuator/prometheus` to see Prometheus metrics.

### 2. Deploy the Universal Converter

```bash
# Copy to AppDynamics Machine Agent
sudo cp -r machine-agent-extension/* /opt/appdynamics/machine-agent/monitors/

# Restart Machine Agent
sudo systemctl restart machine-agent
```

### 3. View Metrics in AppDynamics

Navigate to: **Metric Browser → Application Infrastructure Performance → [Machine Agent] → Custom Metrics → App**

## ✨ Features

- **🔄 Zero Code Changes**: Works with any existing Prometheus endpoint
- **🤖 Auto-Discovery**: Automatically finds and converts all metrics
- **📊 Smart Organization**: Creates logical hierarchies in AppDynamics
- **🏷️ Label Preservation**: Maintains all Prometheus label context
- **📈 Business-Friendly**: Converts technical names to readable format
- **⚡ High Performance**: Configurable limits and batch processing
- **🔒 Enterprise Ready**: Security, monitoring, and error handling built-in

## 🏗️ Architecture

```
┌─────────────────┐    ┌──────────────────┐    ┌────────────────────┐
│   Application   │    │   Machine Agent  │    │   AppDynamics     │
│                 │    │                  │    │   Controller      │
│ Prometheus      │───▶│ Universal        │───▶│                   │
│ /metrics        │    │ Converter        │    │ Custom Metrics    │
│ Endpoint        │    │ Extension        │    │ Dashboards        │
└─────────────────┘    └──────────────────┘    └────────────────────┘
```

## 📋 Requirements

- **AppDynamics Machine Agent** (any recent version)
- **Linux/Unix** environment with bash
- **curl** command available
- **Network access** to Prometheus endpoint
- **Python 3.7+** (for sample application)

## 📚 Documentation

- [🚀 Quick Start Guide](docs/quick-start.md)
- [⚙️ Configuration Reference](docs/configuration.md)
- [🔧 Troubleshooting Guide](docs/troubleshooting.md)
- [📊 Sample Applications](docs/sample-apps.md)
- [🏢 Enterprise Deployment](docs/enterprise-deployment.md)

## 📦 What's Included

### Sample Applications
- **Python Microservice**: Flask app with business metrics
- **Camunda Integration**: Workflow monitoring example
- **E-commerce Demo**: Order processing metrics

### Universal Converter
- **Main Script**: `UniversalPrometheusMonitor.sh`
- **Configuration**: `monitor.xml`
- **Installation**: Automated setup scripts

### Documentation
- **Setup Guides**: Step-by-step instructions
- **Best Practices**: Production deployment tips
- **Examples**: Real-world use cases

## 🔄 Metric Transformation Examples

### Input (Prometheus Format)
```
orders_processed_total{product_type="electronics",region="us-east"} 15
active_users_current{user_type="premium"} 45  
database_connections_active{database_name="user_db"} 12
```

### Output (AppDynamics Hierarchy)
```
Custom Metrics
└── App
    ├── Orders Processed Total
    │   └── Product Type Electronics
    │       └── Region Us East = 15
    ├── Active Users Current
    │   └── User Type Premium = 45
    └── Database Connections Active
        └── Database Name User Db = 12
```

## ⚙️ Configuration

### Basic Configuration

Edit `UniversalPrometheusMonitor.sh`:

```bash
# Prometheus endpoint
PROMETHEUS_ENDPOINT="http://localhost:8080/actuator/prometheus"

# Metric limits
MAX_METRICS=100
TIMEOUT=30

# Metric prefix in AppDynamics
METRIC_PREFIX="Custom Metrics|App"
```

### Advanced Configuration

```bash
# Filter specific metrics
INCLUDE_PATTERNS="orders_|users_|database_"
EXCLUDE_PATTERNS="_bucket|_sum|_count"

# Custom business names
BUSINESS_NAMES=(
    "orders_processed_total:Revenue Orders"
    "active_users_current:Online Customers"
    "database_connections_active:DB Performance"
)
```

## 🎯 Use Cases

### Cloud-Native Applications
- **Kubernetes** deployments with Prometheus metrics
- **Microservices** with custom business metrics
- **Container workloads** with infrastructure monitoring

### Enterprise Integration
- **Camunda** workflow engines (Platform 7 & 8)
- **Apache Kafka** clusters
- **Elasticsearch** deployments
- **Custom applications** with Prometheus libraries

### Business Intelligence
- **E-commerce metrics** (orders, revenue, conversions)
- **SLA monitoring** (response times, error rates)
- **Capacity planning** (resource utilization, trends)

## 🚀 Getting Started

### Prerequisites

1. **AppDynamics Machine Agent** installed and configured
2. **Application** exposing Prometheus metrics
3. **Network connectivity** between Machine Agent and application

### Installation

1. **Clone Repository**
   ```bash
   git clone https://github.com/Abhimanyu9988/universal-prometheus-appdynamics.git
   cd universal-prometheus-appdynamics
   ```

2. **Deploy Extension**
   ```bash
   sudo ./scripts/install.sh
   ```

3. **Configure Endpoint**
   ```bash
   # Edit the configuration
   sudo nano /opt/appdynamics/machine-agent/monitors/UniversalPrometheusMonitor/UniversalPrometheusMonitor.sh
   
   # Update PROMETHEUS_ENDPOINT
   PROMETHEUS_ENDPOINT="http://your-app:8080/actuator/prometheus"
   ```

4. **Restart Machine Agent**
   ```bash
   sudo systemctl restart machine-agent
   ```

5. **Verify in AppDynamics**
   - Navigate to Metric Browser
   - Look for Custom Metrics → App
   - Verify metrics are appearing

## 🔍 Monitoring & Troubleshooting

### Health Checks

The extension provides built-in monitoring:

```bash
# Check connection status
curl http://localhost:8081/health

# View processed metrics count  
tail -f /opt/appdynamics/machine-agent/logs/machine-agent.log | grep "Total Metrics"
```

### Common Issues

| Issue | Solution |
|-------|----------|
| No metrics in AppDynamics | Check Machine Agent logs for errors |
| Connection timeouts | Verify network connectivity to Prometheus endpoint |
| Missing metrics | Check MAX_METRICS limit and filtering rules |
| Incorrect hierarchy | Verify label parsing in conversion logic |

See [Troubleshooting Guide](docs/troubleshooting.md) for detailed solutions.

## 📊 Performance

### Benchmarks

| Metric Count | Processing Time | Memory Usage |
|--------------|-----------------|--------------|
| 50 metrics   | < 2 seconds     | ~10 MB       |
| 100 metrics  | < 5 seconds     | ~15 MB       |
| 200 metrics  | < 10 seconds    | ~25 MB       |

### Optimization Tips

- **Limit metrics**: Use MAX_METRICS to control volume
- **Filter wisely**: Exclude histogram buckets if not needed  
- **Batch processing**: Configure appropriate collection intervals
- **Network optimization**: Use local endpoints when possible

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guide](CONTRIBUTING.md) for details.

### Development Setup

```bash
# Fork and clone the repository
git clone https://github.com/your-username/universal-prometheus-appdynamics.git

# Create a feature branch
git checkout -b feature/your-feature

# Make changes and test
./scripts/test.sh

# Submit a pull request
```

### Code Style

- **Shell scripts**: Follow [ShellCheck](https://www.shellcheck.net/) guidelines
- **Python**: Use [PEP 8](https://www.python.org/dev/peps/pep-0008/) formatting
- **Documentation**: Include examples and clear explanations

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **AppDynamics** for the powerful monitoring platform
- **Prometheus** for the excellent metrics standard
- **Open Source Community** for inspiration and feedback

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/Abhimanyu9988/universal-prometheus-appdynamics/issues)
- **Discussions**: [GitHub Discussions](https://github.com/Abhimanyu9988/universal-prometheus-appdynamics/discussions)
- **Medium Article**: [Universal Prometheus to AppDynamics Integration](https://medium.com/@abhimanyubajaj98/universal-prometheus-appdynamics-integration)

## 🌟 Star History

[![Star History Chart](https://api.star-history.com/svg?repos=Abhimanyu9988/universal-prometheus-appdynamics&type=Date)](https://star-history.com/#Abhimanyu9988/universal-prometheus-appdynamics&Date)

---

**Found this useful?** ⭐ Please star this repository and share it with your team!

**Have questions?** 💬 Open an issue or start a discussion - we're here to help!