#!/bin/bash

# ============================================================================
# Universal Prometheus to AppDynamics Converter
# ============================================================================
# 
# This script automatically converts ANY Prometheus metrics to AppDynamics 
# Custom Metrics format with the following features:
#
# - Auto-discovery of all Prometheus metrics
# - Conversion of snake_case names to Title Case
# - Preservation of Prometheus labels as AppDynamics hierarchy
# - Configurable filtering and limits
# - Error handling and monitoring
# - Support for multiple metric types (counter, gauge, histogram, summary)
#
# Author: Abhimanyu Bajaj
# Repository: https://github.com/Abhimanyu9988/universal-prometheus-appdynamics
# ============================================================================

# ============================================================================
# CONFIGURATION
# ============================================================================

# Prometheus endpoint configuration
PROMETHEUS_ENDPOINT="http://localhost:8080/actuator/prometheus"
TIMEOUT=30

# Metric processing limits
MAX_METRICS=150
BATCH_SIZE=50

# AppDynamics metric configuration
METRIC_PREFIX="Custom Metrics|App"
CONNECTION_METRIC_PATH="Custom Metrics|Monitoring|Connection Status"
PROCESSING_METRIC_PATH="Custom Metrics|Monitoring|Total Metrics Processed"

# Filtering configuration
INCLUDE_PATTERNS=""  # Leave empty to include all metrics
EXCLUDE_PATTERNS="_bucket|_sum|_count|_created"  # Common histogram/summary suffixes

# Advanced options
ENABLE_DEBUG=false
ENABLE_BUSINESS_NAMES=true
PRESERVE_ORIGINAL_NAMES=false

# Business-friendly name mappings
declare -A BUSINESS_NAMES=(
    ["orders_processed_total"]="Revenue Orders"
    ["active_users_current"]="Online Customers"
    ["database_connections_active"]="DB Performance"
    ["api_requests_total"]="API Traffic"
    ["cache_hits_total"]="Cache Performance"
    ["memory_usage_bytes"]="Memory Utilization"
    ["cpu_usage_percentage"]="CPU Utilization"
    ["order_value_dollars"]="Order Values"
    ["conversion_rate_percentage"]="Conversion Rates"
    ["user_sessions_total"]="User Sessions"
)

# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

# Function to log debug messages
debug_log() {
    if [ "$ENABLE_DEBUG" = true ]; then
        echo "# DEBUG: $1" >&2
    fi
}

# Function to convert snake_case to Title Case
convert_to_title_case() {
    local input="$1"
    # Replace underscores with spaces and capitalize first letter of each word
    echo "$input" | sed 's/_/ /g' | sed 's/\b\w/\U&/g'
}

# Function to clean and format label values for AppDynamics hierarchy
clean_label_value() {
    local value="$1"
    # Remove quotes, clean special characters, convert dots to spaces, and title case
    echo "$value" | \
        sed 's/"//g' | \
        sed 's/[^a-zA-Z0-9.]/ /g' | \
        sed 's/\./ /g' | \
        sed 's/\b\w/\U&/g' | \
        sed 's/  */ /g' | \
        sed 's/^ *//;s/ *$//'
}

# Function to safely convert numeric values to integers for AppDynamics
safe_convert_to_int() {
    local value="$1"
    
    # Handle scientific notation, decimals, and integers
    if [[ "$value" =~ ^[+-]?[0-9]+(\.[0-9]+)?([eE][+-]?[0-9]+)?$ ]]; then
        # Use awk for reliable floating point to integer conversion
        printf "%.0f" "$value" 2>/dev/null || echo "0"
    else
        echo "0"
    fi
}

# Function to get business-friendly name for a metric
get_business_name() {
    local metric_name="$1"
    
    if [ "$ENABLE_BUSINESS_NAMES" = true ] && [ -n "${BUSINESS_NAMES[$metric_name]}" ]; then
        echo "${BUSINESS_NAMES[$metric_name]}"
    else
        convert_to_title_case "$metric_name"
    fi
}

# Function to check if metric should be included based on patterns
should_include_metric() {
    local metric_name="$1"
    
    # Check exclude patterns first
    if [ -n "$EXCLUDE_PATTERNS" ]; then
        if [[ "$metric_name" =~ $EXCLUDE_PATTERNS ]]; then
            debug_log "Excluding metric: $metric_name (matches exclude pattern)"
            return 1
        fi
    fi
    
    # Check include patterns if specified
    if [ -n "$INCLUDE_PATTERNS" ]; then
        if [[ "$metric_name" =~ $INCLUDE_PATTERNS ]]; then
            debug_log "Including metric: $metric_name (matches include pattern)"
            return 0
        else
            debug_log "Excluding metric: $metric_name (doesn't match include pattern)"
            return 1
        fi
    fi
    
    # Include by default if no include patterns specified
    return 0
}

# Function to determine appropriate aggregation type based on metric name/type
get_aggregation_type() {
    local metric_name="$1"
    
    # Counters - use COLLECTIVE for business metrics, INDIVIDUAL for technical
    if [[ "$metric_name" =~ _total$ ]]; then
        if [[ "$metric_name" =~ ^(orders|revenue|sales|transactions|users|sessions) ]]; then
            echo "OBSERVATION|CURRENT|COLLECTIVE"
        else
            echo "OBSERVATION|CURRENT|INDIVIDUAL"
        fi
    # Gauges - mostly INDIVIDUAL except for some business metrics
    elif [[ "$metric_name" =~ _(current|active|usage|percentage|score)$ ]]; then
        echo "OBSERVATION|CURRENT|INDIVIDUAL"
    # Histograms and summaries
    elif [[ "$metric_name" =~ _(seconds|duration|bytes|size)$ ]]; then
        echo "OBSERVATION|CURRENT|INDIVIDUAL"
    # Default
    else
        echo "OBSERVATION|CURRENT|INDIVIDUAL"
    fi
}

# Function to process a single Prometheus metric line
process_metric_line() {
    local line="$1"
    
    # Skip comments, empty lines, and HELP/TYPE lines
    [[ "$line" =~ ^#.*$ ]] && return
    [[ -z "$line" ]] && return
    
    # Parse metric line: metric_name{labels} value [timestamp]
    # Supports both simple metrics (metric_name value) and labeled metrics (metric_name{key="value"} value)
    if [[ "$line" =~ ^([a-zA-Z_:][a-zA-Z0-9_:]*)(.*?)[[:space:]]+([+-]?[0-9]+(\.[0-9]+)?([eE][+-]?[0-9]+)?)[[:space:]]*([0-9]+)?$ ]]; then
        local metric_name="${BASH_REMATCH[1]}"
        local labels_part="${BASH_REMATCH[2]}"
        local value="${BASH_REMATCH[3]}"
        local timestamp="${BASH_REMATCH[6]}"
        
        debug_log "Processing metric: $metric_name = $value"
        
        # Check if metric should be included
        if ! should_include_metric "$metric_name"; then
            return
        fi
        
        # Get business-friendly name
        local readable_name=$(get_business_name "$metric_name")
        
        # Build the AppDynamics metric path
        local metric_path="$METRIC_PREFIX|$readable_name"
        
        # Process labels if they exist
        if [[ "$labels_part" =~ ^\{.*\}$ ]]; then
            # Remove the braces
            labels_part="${labels_part#\{}"
            labels_part="${labels_part%\}}"
            
            # Split labels by comma and process each one
            # Handle quoted values that might contain commas
            local in_quotes=false
            local current_label=""
            local labels_array=()
            
            # Simple comma splitting that respects quotes
            IFS=',' read -ra TEMP_LABELS <<< "$labels_part"
            for label in "${TEMP_LABELS[@]}"; do
                current_label+="$label"
                
                # Count quotes to see if we're inside a quoted value
                local quote_count=$(echo "$current_label" | tr -cd '"' | wc -c)
                if (( quote_count % 2 == 0 )); then
                    # Even number of quotes means we're outside quotes
                    labels_array+=("$current_label")
                    current_label=""
                else
                    # Odd number of quotes means we're inside quotes, continue accumulating
                    current_label+=","
                fi
            done
            
            # Process each label
            for label in "${labels_array[@]}"; do
                if [[ "$label" =~ ^[[:space:]]*([^=]+)=[[:space:]]*\"?([^\"]+)\"?[[:space:]]*$ ]]; then
                    local label_key="${BASH_REMATCH[1]}"
                    local label_value="${BASH_REMATCH[2]}"
                    
                    # Clean and format the label components
                    local clean_key=$(convert_to_title_case "$label_key")
                    local clean_value=$(clean_label_value "$label_value")
                    
                    # Add to metric path if both key and value are valid
                    if [ -n "$clean_key" ] && [ -n "$clean_value" ]; then
                        metric_path="$metric_path|$clean_key $clean_value"
                    fi
                fi
            done
        fi
        
        # Convert value to integer for AppDynamics
        local int_value=$(safe_convert_to_int "$value")
        
        # Get appropriate aggregation settings
        local aggregation=$(get_aggregation_type "$metric_name")
        IFS='|' read -ra AGG_PARTS <<< "$aggregation"
        local aggregator="${AGG_PARTS[0]}"
        local time_rollup="${AGG_PARTS[1]}"
        local cluster_rollup="${AGG_PARTS[2]}"
        
        # Output in AppDynamics Custom Metrics format
        echo "name=$metric_path,value=$int_value,aggregator=$aggregator,time-rollup=$time_rollup,cluster-rollup=$cluster_rollup"
        
        debug_log "Converted: $metric_name -> $metric_path = $int_value"
    else
        debug_log "Failed to parse line: $line"
    fi
}

# Function to fetch metrics from Prometheus endpoint
fetch_prometheus_metrics() {
    local metrics_data
    local curl_exit_code
    
    debug_log "Fetching metrics from: $PROMETHEUS_ENDPOINT"
    
    # Fetch metrics with timeout and error handling
    metrics_data=$(curl -s --max-time "$TIMEOUT" --fail "$PROMETHEUS_ENDPOINT" 2>/dev/null)
    curl_exit_code=$?
    
    if [ $curl_exit_code -ne 0 ]; then
        debug_log "Failed to fetch metrics (curl exit code: $curl_exit_code)"
        return 1
    fi
    
    if [ -z "$metrics_data" ]; then
        debug_log "Empty response from Prometheus endpoint"
        return 1
    fi
    
    debug_log "Successfully fetched metrics ($(echo "$metrics_data" | wc -l) lines)"
    echo "$metrics_data"
    return 0
}

# Function to validate Prometheus endpoint format
validate_prometheus_data() {
    local data="$1"
    
    # Check if data contains Prometheus-style metrics
    if echo "$data" | grep -q "^[a-zA-Z_][a-zA-Z0-9_].*[0-9]$"; then
        return 0
    else
        debug_log "Data doesn't appear to be valid Prometheus format"
        return 1
    fi
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

main() {
    local metrics_data
    local metric_count=0
    local processed_count=0
    local start_time=$(date +%s)
    
    debug_log "Starting Universal Prometheus Monitor"
    debug_log "Configuration: endpoint=$PROMETHEUS_ENDPOINT, max_metrics=$MAX_METRICS, timeout=$TIMEOUT"
    
    # Fetch metrics from Prometheus endpoint
    if ! metrics_data=$(fetch_prometheus_metrics); then
        echo "name=$CONNECTION_METRIC_PATH,value=0,aggregator=OBSERVATION,time-rollup=CURRENT,cluster-rollup=INDIVIDUAL"
        debug_log "Failed to fetch metrics, exiting"
        exit 1
    fi
    
    # Validate that we received valid Prometheus data
    if ! validate_prometheus_data "$metrics_data"; then
        echo "name=$CONNECTION_METRIC_PATH,value=0,aggregator=OBSERVATION,time-rollup=CURRENT,cluster-rollup=INDIVIDUAL"
        debug_log "Invalid Prometheus data received, exiting"
        exit 1
    fi
    
    # Connection successful
    echo "name=$CONNECTION_METRIC_PATH,value=1,aggregator=OBSERVATION,time-rollup=CURRENT,cluster-rollup=INDIVIDUAL"
    debug_log "Successfully connected to Prometheus endpoint"
    
    # Process metrics in batches to avoid overwhelming AppDynamics
    while IFS= read -r line && [ $processed_count -lt $MAX_METRICS ]; do
        ((metric_count++))
        
        # Process the metric line
        result=$(process_metric_line "$line")
        
        if [ -n "$result" ]; then
            echo "$result"
            ((processed_count++))
            
            # Batch processing: add small delay every BATCH_SIZE metrics
            if (( processed_count % BATCH_SIZE == 0 )); then
                debug_log "Processed $processed_count metrics, brief pause..."
                sleep 0.1
            fi
        fi
    done <<< "$metrics_data"
    
    # Output processing summary
    echo "name=$PROCESSING_METRIC_PATH,value=$processed_count,aggregator=OBSERVATION,time-rollup=CURRENT,cluster-rollup=INDIVIDUAL"
    
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    echo "name=Custom Metrics|Monitoring|Processing Duration Seconds,value=$duration,aggregator=OBSERVATION,time-rollup=CURRENT,cluster-rollup=INDIVIDUAL"
    echo "name=Custom Metrics|Monitoring|Total Lines Processed,value=$metric_count,aggregator=OBSERVATION,time-rollup=CURRENT,cluster-rollup=INDIVIDUAL"
    
    debug_log "Processing complete: $processed_count metrics processed from $metric_count lines in ${duration}s"
    
    exit 0
}

# ============================================================================
# SCRIPT EXECUTION
# ============================================================================

# Check if running in test mode
if [ "$1" = "--test" ]; then
    ENABLE_DEBUG=true
    echo "# Running in test mode with debug output"
fi

# Validate configuration
if [ -z "$PROMETHEUS_ENDPOINT" ]; then
    echo "Error: PROMETHEUS_ENDPOINT not configured" >&2
    exit 1
fi

# Execute main function
main "$@"