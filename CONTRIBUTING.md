# Contributing to Universal Prometheus to AppDynamics Integration

Thank you for your interest in contributing! This project aims to make Prometheus to AppDynamics integration accessible to everyone. We welcome contributions of all kinds.

## 🤝 How to Contribute

### Types of Contributions

- **🐛 Bug Reports**: Found an issue? Let us know!
- **✨ Feature Requests**: Have ideas for improvements?
- **📝 Documentation**: Help improve guides and examples
- **🔧 Code Contributions**: Fix bugs or add features
- **📊 Sample Applications**: Add new metric examples
- **🧪 Testing**: Help test on different environments

## 🚀 Getting Started

### 1. Fork and Clone

```bash
# Fork the repository on GitHub, then clone your fork
git clone https://github.com/your-username/universal-prometheus-appdynamics.git
cd universal-prometheus-appdynamics

# Add upstream remote
git remote add upstream https://github.com/Abhimanyu9988/universal-prometheus-appdynamics.git
```

### 2. Set Up Development Environment

```bash
# Install Python dependencies for sample apps
pip install -r requirements.txt

# Install development tools (optional)
pip install pytest flake8 black

# Test the sample application
python sample-app/microservice.py
```

### 3. Create a Feature Branch

```bash
# Create and switch to a new branch
git checkout -b feature/your-feature-name

# Or for bug fixes
git checkout -b bugfix/issue-description
```

## 📋 Development Guidelines

### Code Style

#### Shell Scripts (`.sh` files)
- Use **bash** (not sh)
- Follow [ShellCheck](https://www.shellcheck.net/) recommendations
- Use consistent indentation (4 spaces)
- Add comments for complex logic
- Include error handling with `set -euo pipefail`

**Example**:
```bash
#!/bin/bash
set -euo pipefail

# Function to process metrics
process_metric() {
    local metric_name="$1"
    local value="$2"
    
    # Validate input
    if [[ -z "$metric_name" ]]; then
        echo "Error: metric name is required" >&2
        return 1
    fi
    
    # Process the metric
    echo "Processing: $metric_name = $value"
}
```

#### Python Code
- Follow [PEP 8](https://www.python.org/dev/peps/pep-0008/) style guide
- Use meaningful variable and function names
- Add docstrings for functions and classes
- Include type hints where beneficial

**Example**:
```python
def process_order(product_category: str, region: str) -> dict:
    """
    Process a new order and update metrics.
    
    Args:
        product_category: Category of the product
        region: Geographic region
        
    Returns:
        Dictionary containing order details
    """
    # Implementation here
    pass
```

#### Documentation
- Use clear, concise language
- Include practical examples
- Add screenshots where helpful
- Keep README and docs up to date

### Testing Your Changes

#### Test Shell Scripts
```bash
# Use ShellCheck for static analysis
shellcheck machine-agent-extension/UniversalPrometheusMonitor/UniversalPrometheusMonitor.sh

# Test the script manually
cd machine-agent-extension/UniversalPrometheusMonitor
./UniversalPrometheusMonitor.sh --test
```

#### Test Python Applications
```bash
# Run the sample application
python sample-app/microservice.py

# Test the metrics endpoint
curl http://localhost:8080/actuator/prometheus

# Generate test data
curl -X POST http://localhost:8080/api/orders
```

#### Test Installation
```bash
# Test installation in dry-run mode
sudo ./scripts/install.sh --dry-run

# Test with custom configuration
sudo ./scripts/install.sh --dry-run --prometheus-endpoint http://test:8080/metrics
```

## 🐛 Reporting Bugs

### Before Submitting

1. **Search existing issues** to avoid duplicates
2. **Test with the latest version** of the code
3. **Reproduce the issue** in a clean environment

### Bug Report Template

```markdown
## Bug Description
Brief description of the issue

## Steps to Reproduce
1. Step one
2. Step two
3. Step three

## Expected Behavior
What should have happened

## Actual Behavior
What actually happened

## Environment
- OS: (e.g., Ubuntu 20.04)
- AppDynamics Machine Agent Version: (e.g., 23.8.0)
- Application: (e.g., Camunda 8.2)
- Prometheus Endpoint: (e.g., /actuator/prometheus)

## Logs
```
Include relevant log snippets
```

## Additional Context
Any other relevant information
```

## ✨ Feature Requests

### Feature Request Template

```markdown
## Feature Description
Clear description of the proposed feature

## Use Case
Explain how this feature would be used

## Proposed Implementation
If you have ideas about how to implement this

## Alternatives Considered
Other approaches you've thought about

## Additional Context
Any other relevant information
```

## 🔧 Code Contributions

### Pull Request Process

1. **Create an issue** first (for significant changes)
2. **Follow the development guidelines** above
3. **Test your changes** thoroughly
4. **Update documentation** if needed
5. **Submit a pull request**

### Pull Request Template

```markdown
## Description
Brief description of changes

## Related Issue
Fixes #(issue number)

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Performance improvement
- [ ] Other (please describe)

## Testing
- [ ] Tested with sample application
- [ ] Tested installation script
- [ ] Tested on target environment
- [ ] Added/updated tests

## Documentation
- [ ] Updated README if needed
- [ ] Updated docs/ if needed
- [ ] Added inline comments for complex code

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] No merge conflicts
- [ ] All checks pass
```

### Review Process

1. **Automated checks** must pass (linting, basic tests)
2. **Maintainer review** - we'll review your code and provide feedback
3. **Testing** - we may test in different environments
4. **Merge** - once approved, we'll merge your contribution

## 📊 Contributing Sample Applications

We welcome new sample applications that demonstrate different types of Prometheus metrics!

### Sample App Guidelines

- **Realistic metrics**: Use business-relevant metric names and labels
- **Multiple types**: Include counters, gauges, histograms, and summaries
- **Good documentation**: Explain what the app does and what metrics it generates
- **Dependencies**: Keep dependencies minimal and well-documented

### Sample App Structure
```
sample-apps/
├── your-app-name/
│   ├── app.py                 # Main application
│   ├── requirements.txt       # Dependencies
│   ├── README.md             # App-specific docs
│   └── docker/               # Optional Docker setup
│       ├── Dockerfile
│       └── docker-compose.yml
```

## 📚 Documentation Contributions

### Areas for Improvement

- **Setup guides** for different environments (Docker, Kubernetes, etc.)
- **Integration examples** with specific applications (Camunda, Kafka, etc.)
- **Troubleshooting guides** for common issues
- **Best practices** for production deployments
- **Performance tuning** guides

### Documentation Style

- Use clear, step-by-step instructions
- Include code examples and expected outputs
- Add screenshots where helpful
- Test all instructions on a clean system

## 🧪 Testing and Quality

### Test Environments

We test on:
- **Ubuntu 20.04/22.04**
- **CentOS 7/8**
- **RHEL 8/9**
- **AppDynamics Machine Agent** versions 23.x+

### Quality Standards

- **No broken links** in documentation
- **Scripts work** on target platforms
- **Examples produce** expected outputs
- **Installation scripts** are idempotent
- **Error handling** is comprehensive

## 🎯 Areas for Contribution

### High Priority
- **Windows support** for the Universal Monitor
- **Kubernetes deployment** examples
- **Docker containerization** of sample apps
- **Performance optimization** for high-volume metrics
- **Security hardening** guides

### Medium Priority
- **Additional sample applications** (Spring Boot, Node.js, etc.)
- **Grafana dashboard** examples using AppDynamics data
- **CI/CD pipeline** improvements
- **Automated testing** framework

### Documentation Needs
- **Video tutorials** for setup and configuration
- **Troubleshooting flowcharts**
- **Integration with monitoring tools** (Splunk, ELK, etc.)
- **Cost optimization** guides for AppDynamics

## 📞 Getting Help

### Communication Channels

- **GitHub Issues**: Technical problems and bug reports
- **GitHub Discussions**: Questions, ideas, and general discussion
- **Medium Comments**: Feedback on the article

### Response Times

- **Bug reports**: Usually within 2-3 days
- **Feature requests**: Within 1 week
- **Pull requests**: Within 1 week
- **Questions**: Usually within 24-48 hours

## 🏆 Recognition

Contributors will be:
- **Listed** in the README
- **Credited** in release notes
- **Mentioned** in the Medium article updates
- **Tagged** in social media shout-outs

## 📜 Code of Conduct

### Our Pledge

We are committed to making participation in our project a harassment-free experience for everyone, regardless of age, body size, disability, ethnicity, gender identity and expression, level of experience, nationality, personal appearance, race, religion, or sexual identity and orientation.

### Our Standards

**Positive behavior includes**:
- Using welcoming and inclusive language
- Being respectful of differing viewpoints
- Gracefully accepting constructive criticism
- Focusing on what is best for the community
- Showing empathy towards other community members

**Unacceptable behavior includes**:
- Trolling, insulting/derogatory comments, and personal attacks
- Public or private harassment
- Publishing others' private information without explicit permission
- Other conduct which could reasonably be considered inappropriate

### Enforcement

Report unacceptable behavior to: [abhimanyubajaj98@gmail.com](mailto:abhimanyubajaj98@gmail.com)

## 🎉 Thank You!

Every contribution, no matter how small, makes this project better for everyone. Thank you for taking the time to contribute!

---

**Questions?** Feel free to reach out through GitHub Issues or Discussions. We're here to help! 🚀