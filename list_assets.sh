#!/bin/bash

###############################################################################
# Scene7 API Automation Script - List Assets
# 
# This script automates the process of listing assets from Adobe Scene7 IPS API
# 
# Usage:
#   ./list_assets.sh [options]
#
# Options:
#   -u, --username USERNAME    Scene7 username (required)
#   -p, --password PASSWORD    Scene7 password (required)
#   -s, --server URL           Scene7 server URL (default: https://s7sps1.scene7.com/scene7/)
#   -f, --folder PATH          Folder path to search in (optional)
#   -o, --output FORMAT        Output format: csv, json, or list (default: list)
#   -d, --output-file FILE     Save output to file (optional)
#   -h, --help                 Show this help message
#
# Examples:
#   ./list_assets.sh -u myuser -p mypass
#   ./list_assets.sh -u myuser -p mypass -f "/content/dam/myfolder" -o csv -d assets.csv
#   ./list_assets.sh -u myuser -p mypass -o json
###############################################################################

# Load environment variables from .env file if it exists
if [[ -f ".env" ]]; then
    set -a
    source .env
    set +a
fi

# Default values (can be overridden by .env file or command-line arguments)
SERVER_URL="${SERVER_URL:-https://s7sps1apissl.scene7.com/scene7/services/IpsApiService}"
USERNAME="${USERNAME:-}"
PASSWORD="${PASSWORD:-}"
COMPANY_NAME="${COMPANY_NAME:-}"
FOLDER_PATH="${FOLDER_PATH:-/}"
OUTPUT_FORMAT="${OUTPUT_FORMAT:-list}"
OUTPUT_FILE="${OUTPUT_FILE:-}"
RECORDS_PER_PAGE="${RECORDS_PER_PAGE:-10}"
JAR_FILE="${JAR_FILE:-IPSApi-6.6_2013R1.jar}"
JAVA_CLASS="IPSApiClient"
LIBS_DIR="libs"

# Required dependencies (Axis2, Axiom, WSDL4J, XMLSchema, Neethi, and Log4j)
# Note: These are the core dependencies. Additional transitive dependencies may be needed.
AXIS2_KERNEL="axis2-kernel-1.4.1.jar"
AXIS2_ADB="axis2-adb-1.4.1.jar"
AXIOM_API="axiom-api-1.2.8.jar"
AXIOM_IMPL="axiom-impl-1.2.8.jar"
WSDL4J="wsdl4j-1.6.2.jar"
XMLSCHEMA_CORE="xmlschema-core-2.0.1.jar"
NEETHI="neethi-2.0.4.jar"
BACKPORT_UTIL="backport-util-concurrent-3.1.jar"
COMMONS_LOGGING="commons-logging-1.1.1.jar"
COMMONS_HTTPCLIENT="commons-httpclient-3.1.jar"
COMMONS_CODEC="commons-codec-1.3.jar"
JAVAX_ACTIVATION="activation-1.1.jar"
LOG4J="log4j-1.2.16.jar"

# Maven Central repository URLs
MAVEN_REPO="https://repo1.maven.org/maven2"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to display help
show_help() {
    cat << EOF
Scene7 API Automation Script - List Assets

Usage: $0 [options]

Options:
    -u, --username USERNAME    Scene7 username (required)
    -p, --password PASSWORD    Scene7 password (required)
    -c, --company COMPANY      Scene7 company name (required)
    -s, --server URL           Scene7 server URL (default: $SERVER_URL)
    -f, --folder PATH          Folder path to search in (optional)
    -o, --output FORMAT        Output format: csv, json, or list (default: list)
    -d, --output-file FILE     Save output to file (optional)
    -h, --help                 Show this help message

Examples:
    $0 -u myuser -p mypass -c MyCompany
    $0 -u myuser -p mypass -c MyCompany -f "/content/dam/myfolder" -o csv -d assets.csv
    $0 -u myuser -p mypass -c MyCompany -o json

EOF
}

# Function to log messages
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# Function to download dependencies
download_dependencies() {
    mkdir -p "$LIBS_DIR"
    
    # Download axis2-kernel
    if [[ ! -f "$LIBS_DIR/$AXIS2_KERNEL" ]]; then
        log_info "Downloading $AXIS2_KERNEL..."
        curl -L -o "$LIBS_DIR/$AXIS2_KERNEL" \
            "$MAVEN_REPO/org/apache/axis2/axis2-kernel/1.4.1/$AXIS2_KERNEL" 2>/dev/null
        if [[ $? -ne 0 ]]; then
            log_error "Failed to download $AXIS2_KERNEL"
            return 1
        fi
    fi
    
    # Download axis2-adb
    if [[ ! -f "$LIBS_DIR/$AXIS2_ADB" ]]; then
        log_info "Downloading $AXIS2_ADB..."
        curl -L -o "$LIBS_DIR/$AXIS2_ADB" \
            "$MAVEN_REPO/org/apache/axis2/axis2-adb/1.4.1/$AXIS2_ADB" 2>/dev/null
        if [[ $? -ne 0 ]]; then
            log_error "Failed to download $AXIS2_ADB"
            return 1
        fi
    fi
    
    # Download axiom-api
    if [[ ! -f "$LIBS_DIR/$AXIOM_API" ]]; then
        log_info "Downloading $AXIOM_API..."
        curl -L -o "$LIBS_DIR/$AXIOM_API" \
            "$MAVEN_REPO/org/apache/ws/commons/axiom/axiom-api/1.2.8/$AXIOM_API" 2>/dev/null
        if [[ $? -ne 0 ]]; then
            log_error "Failed to download $AXIOM_API"
            return 1
        fi
    fi
    
    # Download axiom-impl
    if [[ ! -f "$LIBS_DIR/$AXIOM_IMPL" ]]; then
        log_info "Downloading $AXIOM_IMPL..."
        curl -L -o "$LIBS_DIR/$AXIOM_IMPL" \
            "$MAVEN_REPO/org/apache/ws/commons/axiom/axiom-impl/1.2.8/$AXIOM_IMPL" 2>/dev/null
        if [[ $? -ne 0 ]]; then
            log_error "Failed to download $AXIOM_IMPL"
            return 1
        fi
    fi
    
    # Download wsdl4j
    if [[ ! -f "$LIBS_DIR/$WSDL4J" ]]; then
        log_info "Downloading $WSDL4J..."
        curl -L -o "$LIBS_DIR/$WSDL4J" \
            "$MAVEN_REPO/wsdl4j/wsdl4j/1.6.2/$WSDL4J" 2>/dev/null
        if [[ $? -ne 0 ]]; then
            log_error "Failed to download $WSDL4J"
            return 1
        fi
    fi
    
    # Download xmlschema-core
    if [[ ! -f "$LIBS_DIR/$XMLSCHEMA_CORE" ]]; then
        log_info "Downloading $XMLSCHEMA_CORE..."
        curl -L -o "$LIBS_DIR/$XMLSCHEMA_CORE" \
            "$MAVEN_REPO/org/apache/ws/xmlschema/xmlschema-core/2.0.1/$XMLSCHEMA_CORE" 2>/dev/null
        if [[ $? -ne 0 ]]; then
            log_error "Failed to download $XMLSCHEMA_CORE"
            return 1
        fi
    fi
    
    # Download neethi
    if [[ ! -f "$LIBS_DIR/$NEETHI" ]]; then
        log_info "Downloading $NEETHI..."
        curl -L -o "$LIBS_DIR/$NEETHI" \
            "$MAVEN_REPO/org/apache/neethi/neethi/2.0.4/$NEETHI" 2>/dev/null
        if [[ $? -ne 0 ]]; then
            log_error "Failed to download $NEETHI"
            return 1
        fi
    fi
    
    # Download backport-util-concurrent
    if [[ ! -f "$LIBS_DIR/$BACKPORT_UTIL" ]]; then
        log_info "Downloading $BACKPORT_UTIL..."
        curl -L -o "$LIBS_DIR/$BACKPORT_UTIL" \
            "$MAVEN_REPO/backport-util-concurrent/backport-util-concurrent/3.1/$BACKPORT_UTIL" 2>/dev/null
        if [[ $? -ne 0 ]]; then
            log_error "Failed to download $BACKPORT_UTIL"
            return 1
        fi
    fi
    
    # Download commons-logging
    if [[ ! -f "$LIBS_DIR/$COMMONS_LOGGING" ]]; then
        log_info "Downloading $COMMONS_LOGGING..."
        curl -L -o "$LIBS_DIR/$COMMONS_LOGGING" \
            "$MAVEN_REPO/commons-logging/commons-logging/1.1.1/$COMMONS_LOGGING" 2>/dev/null
        if [[ $? -ne 0 ]]; then
            log_error "Failed to download $COMMONS_LOGGING"
            return 1
        fi
    fi
    
    # Download commons-httpclient
    if [[ ! -f "$LIBS_DIR/$COMMONS_HTTPCLIENT" ]]; then
        log_info "Downloading $COMMONS_HTTPCLIENT..."
        curl -L -o "$LIBS_DIR/$COMMONS_HTTPCLIENT" \
            "$MAVEN_REPO/commons-httpclient/commons-httpclient/3.1/$COMMONS_HTTPCLIENT" 2>/dev/null
        if [[ $? -ne 0 ]]; then
            log_error "Failed to download $COMMONS_HTTPCLIENT"
            return 1
        fi
    fi
    
    # Download commons-codec (required by commons-httpclient)
    if [[ ! -f "$LIBS_DIR/$COMMONS_CODEC" ]]; then
        log_info "Downloading $COMMONS_CODEC..."
        curl -L -o "$LIBS_DIR/$COMMONS_CODEC" \
            "$MAVEN_REPO/commons-codec/commons-codec/1.3/$COMMONS_CODEC" 2>/dev/null
        if [[ $? -ne 0 ]]; then
            log_error "Failed to download $COMMONS_CODEC"
            return 1
        fi
    fi
    
    # Download javax.activation (Java Activation Framework)
    if [[ ! -f "$LIBS_DIR/$JAVAX_ACTIVATION" ]]; then
        log_info "Downloading $JAVAX_ACTIVATION..."
        curl -L -o "$LIBS_DIR/$JAVAX_ACTIVATION" \
            "$MAVEN_REPO/javax/activation/activation/1.1/$JAVAX_ACTIVATION" 2>/dev/null
        if [[ $? -ne 0 ]]; then
            log_error "Failed to download $JAVAX_ACTIVATION"
            return 1
        fi
    fi
    
    # Download log4j
    if [[ ! -f "$LIBS_DIR/$LOG4J" ]]; then
        log_info "Downloading $LOG4J..."
        curl -L -o "$LIBS_DIR/$LOG4J" \
            "$MAVEN_REPO/log4j/log4j/1.2.16/$LOG4J" 2>/dev/null
        if [[ $? -ne 0 ]]; then
            log_error "Failed to download $LOG4J"
            return 1
        fi
    fi
    
    return 0
}

# Function to build classpath
build_classpath() {
    local classpath="${JAR_FILE}:."
    
    # Add all dependency jars
    if [[ -d "$LIBS_DIR" ]]; then
        for jar in "$LIBS_DIR"/*.jar; do
            if [[ -f "$jar" ]]; then
                classpath="${classpath}:${jar}"
            fi
        done
    fi
    
    echo "$classpath"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -u|--username)
            USERNAME="$2"
            shift 2
            ;;
        -p|--password)
            PASSWORD="$2"
            shift 2
            ;;
        -c|--company)
            COMPANY_NAME="$2"
            shift 2
            ;;
        -s|--server)
            SERVER_URL="$2"
            shift 2
            ;;
        -f|--folder)
            FOLDER_PATH="$2"
            shift 2
            ;;
        -o|--output)
            OUTPUT_FORMAT="$2"
            shift 2
            ;;
        -d|--output-file)
            OUTPUT_FILE="$2"
            shift 2
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            log_error "Unknown option: $1"
            show_help
            exit 1
            ;;
    esac
done

# Validate required parameters
if [[ -z "$USERNAME" ]]; then
    log_error "Username is required. Use -u or --username option."
    show_help
    exit 1
fi

if [[ -z "$PASSWORD" ]]; then
    log_error "Password is required. Use -p or --password option."
    show_help
    exit 1
fi

if [[ -z "$COMPANY_NAME" ]]; then
    log_error "Company name is required. Use -c or --company option."
    show_help
    exit 1
fi

# Validate output format
if [[ ! "$OUTPUT_FORMAT" =~ ^(csv|json|list)$ ]]; then
    log_error "Invalid output format: $OUTPUT_FORMAT. Must be csv, json, or list."
    exit 1
fi

# Check if jar file exists
if [[ ! -f "$JAR_FILE" ]]; then
    log_error "JAR file not found: $JAR_FILE"
    exit 1
fi

# Check if Java is installed
if ! command -v java &> /dev/null; then
    log_error "Java is not installed or not in PATH"
    exit 1
fi

# Check if curl is installed (needed for downloading dependencies)
if ! command -v curl &> /dev/null; then
    log_error "curl is not installed or not in PATH (required for downloading dependencies)"
    exit 1
fi

# Download required dependencies
log_info "Checking dependencies..."
if ! download_dependencies; then
    log_error "Failed to download required dependencies"
    exit 1
fi

# Build classpath
CLASSPATH=$(build_classpath)

# Check if Java class is compiled
if [[ ! -f "${JAVA_CLASS}.class" ]]; then
    log_warn "Java class not compiled. Compiling now..."
    javac -cp "$CLASSPATH" "${JAVA_CLASS}.java"
    if [[ $? -ne 0 ]]; then
        log_error "Failed to compile Java class"
        exit 1
    fi
    log_info "Compilation successful"
fi

# Build command arguments
CMD_ARGS=("$SERVER_URL" "$USERNAME" "$PASSWORD" "$COMPANY_NAME" "$RECORDS_PER_PAGE")
if [[ -n "$FOLDER_PATH" ]]; then
    CMD_ARGS+=("$FOLDER_PATH")
fi
if [[ -n "$OUTPUT_FORMAT" ]]; then
    CMD_ARGS+=("$OUTPUT_FORMAT")
fi

# Execute the Java program
log_info "Connecting to Scene7 API at: $SERVER_URL"
log_info "Username: $USERNAME"
log_info "Company Name: $COMPANY_NAME"
if [[ -n "$FOLDER_PATH" ]]; then
    log_info "Folder path: $FOLDER_PATH"
fi
log_info "Output format: $OUTPUT_FORMAT"
echo ""

# Run the Java program and capture output
if [[ -n "$OUTPUT_FILE" ]]; then
    log_info "Saving output to: $OUTPUT_FILE"
    java -cp "$CLASSPATH" "$JAVA_CLASS" "${CMD_ARGS[@]}" > "$OUTPUT_FILE" 2>&1
    EXIT_CODE=$?
    if [[ $EXIT_CODE -eq 0 ]]; then
        log_info "Output saved successfully to $OUTPUT_FILE"
        log_info "Total lines written: $(wc -l < "$OUTPUT_FILE")"
    else
        log_error "Failed to list assets. Check $OUTPUT_FILE for details."
        exit $EXIT_CODE
    fi
else
    java -cp "$CLASSPATH" "$JAVA_CLASS" "${CMD_ARGS[@]}"
    EXIT_CODE=$?
    if [[ $EXIT_CODE -ne 0 ]]; then
        log_error "Failed to list assets"
        exit $EXIT_CODE
    fi
fi

log_info "Asset listing completed successfully"

