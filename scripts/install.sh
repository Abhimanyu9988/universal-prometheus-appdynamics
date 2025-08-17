#!/bin/bash

# ============================================================================
# Universal Prometheus to AppDynamics Integration - Installation Script
# ============================================================================
#
# This script automatically installs the Universal Prometheus Monitor extension
# for AppDynamics Machine Agent.
#
# Usage:
#   sudo ./scripts/install.sh [options]
#
# Options:
#   --machine-agent-path PATH    Specify custom Machine Agent installation path
#   --prometheus-endpoint URL    Configure Prometheus endpoint URL
#   --dry-run                   Show what would be done without making changes
#   --help                      Show this help message
#
# Repository: https://github.com/Abhimanyu9988/universal-prometheus-appdynamics
# ============================================================================

set -euo pipefail

# Default configuration
DEFAULT_MA_PATH="/opt/appdynamics/machine-agent"
DEFAULT_PROMETHEUS_ENDPOINT="http://localhost:8080/actuator/prometheus"
EXTENSION_NAME="UniversalPrometheusMonitor"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration variables
MACHINE_AGENT_PATH=""
PROMETHEUS_ENDPOINT=""
DRY_RUN=false

# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

print_header() {
    echo -e "${BLUE}"
    echo "============================================================================"
    echo " Universal Prometheus to AppDynamics Integration - Installer"
    echo "============================================================================"
    echo -e "${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

show_help() {
    cat << EOF
Universal Prometheus to AppDynamics Integration - Installation Script

USAGE:
    sudo ./scripts/install.sh [OPTIONS]

OPTIONS:
    --machine-agent-path PATH    Specify Machine Agent installation path
                                (default: $DEFAULT_MA_PATH)
    
    --prometheus-endpoint URL    Configure Prometheus endpoint URL  
                                (default: $DEFAULT_PROMETHEUS_ENDPOINT)
    
    --dry-run                   Show what would be done without making changes
    
    --help                      Show this help message

EXAMPLES:
    # Install with default settings
    sudo ./scripts/install.sh
    
    # Install with custom Machine Agent path
    sudo ./scripts/install.sh --machine-agent-path /custom/path/machine-agent
    
    # Install with custom Prometheus endpoint
    sudo ./scripts/install.sh --prometheus-endpoint http://my-app:9090/metrics
    
    # Preview what would be installed
    sudo ./scripts/install.sh --dry-run

REQUIREMENTS:
    - AppDynamics Machine Agent installed and configured
    - Root or sudo access for installation
    - Network connectivity to Prometheus endpoint
    - curl command available

For more information, visit:
https://github.com/Abhimanyu9988/universal-prometheus-appdynamics

EOF
}

# ============================================================================
# VALIDATION FUNCTIONS
# ============================================================================

validate_root() {
    if [[ $EUID -ne 0 ]]; then
        print_error "This script must be run as root or with sudo"
        echo "Usage: sudo $0"
        exit 1
    fi
}

validate_machine_agent() {
    local ma_path="$1"
    
    if [ ! -d "$ma_path" ]; then
        print_error "Machine Agent directory not found: $ma_path"
        print_info "Please ensure AppDynamics Machine Agent is installed"
        print_info "Or specify correct path with --machine-agent-path"
        return 1
    fi
    
    if [ ! -d "$ma_path/monitors" ]; then
        print_error "Machine Agent monitors directory not found: $ma_path/monitors"
        print_info "Please ensure you have a valid Machine Agent installation"
        return 1
    fi
    
    print_success "Machine Agent found at: $ma_path"
    return 0
}

validate_prometheus_endpoint() {
    local endpoint="$1"
    
    print_info "Testing connection to Prometheus endpoint: $endpoint"
    
    if command -v curl >/dev/null 2>&1; then
        if curl -s --max-time 10 "$endpoint" >/dev/null 2>&1; then
            print_success "Prometheus endpoint is accessible"
            return 0
        else
            print_warning "Unable to connect to Prometheus endpoint"
            print_info "You may need to start your application or adjust the endpoint URL"
            print_info "Installation will continue, but you may need to configure the endpoint later"
            return 0
        fi
    else
        print_warning "curl command not found, skipping endpoint validation"
        return 0
    fi
}

check_dependencies() {
    local missing_deps=()
    
    # Check for required commands
    for cmd in curl bash; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            missing_deps+=("$cmd")
        fi
    done
    
    if [ ${#missing_deps[@]} -ne 0 ]; then
        print_error "Missing required dependencies: ${missing_deps[*]}"
        print_info "Please install the missing dependencies and try again"
        return 1
    fi
    
    print_success "All dependencies are available"
    return 0
}

# ============================================================================
# INSTALLATION FUNCTIONS
# ============================================================================

backup_existing_extension() {
    local ma_path="$1"
    local extension_path="$ma_path/monitors/$EXTENSION_NAME"
    
    if [ -d "$extension_path" ]; then
        local backup_path="${extension_path}.backup.$(date +%Y%m%d_%H%M%S)"
        
        if [ "$DRY_RUN" = true ]; then
            print_info "[DRY-RUN] Would backup existing extension: $extension_path -> $backup_path"
        else
            print_info "Backing up existing extension..."
            cp -r "$extension_path" "$backup_path"
            print_success "Backup created: $backup_path"
        fi
    fi
}

install_extension_files() {
    local ma_path="$1"
    local extension_path="$ma_path/monitors/$EXTENSION_NAME"
    
    if [ "$DRY_RUN" = true ]; then
        print_info "[DRY-RUN] Would create extension directory: $extension_path"
        print_info "[DRY-RUN] Would copy extension files"
        return 0
    fi
    
    print_info "Creating extension directory..."
    mkdir -p "$extension_path"
    
    print_info "Copying extension files..."
    
    # Copy main script
    if [ -f "machine-agent-extension/$EXTENSION_NAME/UniversalPrometheusMonitor.sh" ]; then
        cp "machine-agent-extension/$EXTENSION_NAME/UniversalPrometheusMonitor.sh" "$extension_path/"
        chmod +x "$extension_path/UniversalPrometheusMonitor.sh"
        print_success "Copied main script"
    else
        print_error "Main script not found: machine-agent-extension/$EXTENSION_NAME/UniversalPrometheusMonitor.sh"
        return 1
    fi
    
    # Copy monitor configuration
    if [ -f "machine-agent-extension/$EXTENSION_NAME/monitor.xml" ]; then
        cp "machine-agent-extension/$EXTENSION_NAME/monitor.xml" "$extension_path/"
        print_success "Copied monitor configuration"
    else
        print_error "Monitor configuration not found: machine-agent-extension/$EXTENSION_NAME/monitor.xml"
        return 1
    fi
    
    # Set appropriate permissions
    chown -R "$(stat -c %U "$ma_path")" "$extension_path" 2>/dev/null || true
    chmod 755 "$extension_path"
    chmod 644 "$extension_path/monitor.xml"
    
    print_success "Extension files installed successfully"
    return 0
}

configure_prometheus_endpoint() {
    local ma_path="$1"
    local endpoint="$2"
    local script_path="$ma_path/monitors/$EXTENSION_NAME/UniversalPrometheusMonitor.sh"
    
    if [ "$DRY_RUN" = true ]; then
        print_info "[DRY-RUN] Would configure Prometheus endpoint: $endpoint"
        return 0
    fi
    
    if [ -f "$script_path" ]; then
        print_info "Configuring Prometheus endpoint: $endpoint"
        
        # Update the PROMETHEUS_ENDPOINT variable in the script
        sed -i "s|^PROMETHEUS_ENDPOINT=.*|PROMETHEUS_ENDPOINT=\"$endpoint\"|" "$script_path"
        
        print_success "Prometheus endpoint configured"
    else
        print_error "Script file not found: $script_path"
        return 1
    fi
}

test_extension() {
    local ma_path="$1"
    local script_path="$ma_path/monitors/$EXTENSION_NAME/UniversalPrometheusMonitor.sh"
    
    if [ "$DRY_RUN" = true ]; then
        print_info "[DRY-RUN] Would test extension execution"
        return 0
    fi
    
    print_info "Testing extension..."
    
    if [ -x "$script_path" ]; then
        # Run the script in test mode
        if timeout 30 "$script_path" --test >/dev/null 2>&1; then
            print_success "Extension test passed"
            return 0
        else
            print_warning "Extension test failed - this may be normal if Prometheus endpoint is not yet available"
            print_info "The extension will work once your Prometheus endpoint is accessible"
            return 0
        fi
    else
        print_error "Extension script is not executable: $script_path"
        return 1
    fi
}

# ============================================================================
# MAIN INSTALLATION FUNCTION
# ============================================================================

install() {
    local ma_path="${MACHINE_AGENT_PATH:-$DEFAULT_MA_PATH}"
    local endpoint="${PROMETHEUS_ENDPOINT:-$DEFAULT_PROMETHEUS_ENDPOINT}"
    
    print_header
    
    if [ "$DRY_RUN" = true ]; then
        print_info "DRY RUN MODE - No changes will be made"
        echo
    fi
    
    print_info "Installation Configuration:"
    print_info "  Machine Agent Path: $ma_path"
    print_info "  Prometheus Endpoint: $endpoint"
    print_info "  Extension Name: $EXTENSION_NAME"
    echo
    
    # Pre-installation validation
    print_info "Performing pre-installation checks..."
    
    if ! check_dependencies; then
        exit 1
    fi
    
    if ! validate_machine_agent "$ma_path"; then
        exit 1
    fi
    
    validate_prometheus_endpoint "$endpoint"
    
    echo
    
    # Installation steps
    print_info "Starting installation..."
    
    backup_existing_extension "$ma_path"
    
    if ! install_extension_files "$ma_path"; then
        exit 1
    fi
    
    configure_prometheus_endpoint "$ma_path" "$endpoint"
    
    test_extension "$ma_path"
    
    echo
    
    # Installation complete
    if [ "$DRY_RUN" = true ]; then
        print_success "DRY RUN COMPLETE - Review the actions above"
        print_info "Run without --dry-run to perform actual installation"
    else
        print_success "INSTALLATION COMPLETE!"
        echo
        print_info "Next steps:"
        print_info "1. Restart AppDynamics Machine Agent:"
        print_info "   sudo systemctl restart machine-agent"
        print_info "   # OR"
        print_info "   sudo $ma_path/bin/machine-agent restart"
        echo
        print_info "2. Wait 2-3 minutes for metrics to appear"
        echo
        print_info "3. Check AppDynamics Controller:"
        print_info "   Navigate to: Metric Browser → Application Infrastructure Performance"
        print_info "   Look for: [Machine Agent] → Custom Metrics → App"
        echo
        print_info "4. Monitor the installation:"
        print_info "   tail -f $ma_path/logs/machine-agent.log | grep Universal"
        echo
        print_info "For troubleshooting and documentation, visit:"
        print_info "https://github.com/Abhimanyu9988/universal-prometheus-appdynamics"
    fi
}

# ============================================================================
# COMMAND LINE ARGUMENT PARSING
# ============================================================================

parse_arguments() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --machine-agent-path)
                MACHINE_AGENT_PATH="$2"
                shift 2
                ;;
            --prometheus-endpoint)
                PROMETHEUS_ENDPOINT="$2"
                shift 2
                ;;
            --dry-run)
                DRY_RUN=true
                shift
                ;;
            --help)
                show_help
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                echo "Use --help for usage information"
                exit 1
                ;;
        esac
    done
}

# ============================================================================
# SCRIPT EXECUTION
# ============================================================================

main() {
    # Parse command line arguments
    parse_arguments "$@"
    
    # Validate root access (skip for dry run display)
    if [ "$DRY_RUN" = false ]; then
        validate_root
    fi
    
    # Run installation
    install
}

# Execute main function with all arguments
main "$@"