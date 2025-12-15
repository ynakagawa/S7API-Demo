# Scene7 API Demo

A Java client application for interacting with Adobe Scene7 Image Production System (IPS) API. This project provides a command-line tool to list and search assets from your Scene7 instance.

## Documentation

API Documentation can be found [here](https://experienceleague.adobe.com/en/docs/dynamic-media-developer-resources/image-production-api/operation-methods/operation-parameters/c-methods)


| API Release Version | WSDL File | Namespace URI |
|---------------------|-----------|---------------|
| 6.8/2014R1 | IpsApi-2014-04-03.wsdl | http://www.scene7.com/IpsApi/xsd/2014-04-03 |
| 6.6/2013R1 | IpsApi-2013-02-15.wsdl | http://www.scene7.com/IpsApi/xsd/2013-02-15 |
| 6.0/2012R1 | IpsApi-2012-02-14.wsdl | http://www.scene7.com/IpsApi/xsd/2012-02-14 |
| 4.5 | IpsApi-2010-01-31.wsdl | http://www.scene7.com/IpsApi/xsd/2010-01-31 |
| 4.4 | IpsApi-2009-07-31.wsdl | http://www.scene7.com/IpsApi/xsd/2009-07-31 |
| 4.2 | IpsApi-2008-09-10.wsdl | http://www.scene7.com/IpsApi/xsd/2008-09-10 |
| 4.0 | IpsApi-2008-01-15.wsdl | http://www.scene7.com/IpsApi/xsd/2008-01-15 |
| Pre-4.0 | IpsApi.wsdl | http://www.scene7.com/IpsApi/xsd |

Supported WSDLs can be found [here](https://experienceleague.adobe.com/en/docs/dynamic-media-developer-resources/image-production-api/c-wsdl-versions#concept-aff3e13f3b59486882260b5f2e962226)

if you need help compiling a new WSDK Java stub, please look at this sample 
https://github.com/ynakagawa/S7API


## Features

- Connect to Adobe Scene7 IPS API
- List assets from Scene7 with pagination support
- Search assets by folder path
- Multiple output formats: CSV, JSON, or list
- Environment-based configuration
- Automated dependency management

## Prerequisites

- **Java**: Java 8 or higher installed and available in your PATH
- **curl**: Required for downloading dependencies (usually pre-installed on macOS/Linux)
- **Scene7 Account**: Valid Adobe Scene7 credentials and API access

## Project Structure

```
S7API-Demo/
├── IPSApiClient.java          # Main Java client class
├── IPSApi-6.6_2013R1.jar      # Scene7 IPS API library
├── list_assets.sh              # Shell script wrapper for easy execution
├── example.env                 # Example environment configuration file
├── libs/                       # Java dependencies (downloaded automatically)
└── README.md                   # This file
```

## Setup

### 1. Clone the Repository

```bash
git clone https://github.com/ynakagawa/S7API-Demo.git
cd S7API-Demo
```

### 2. Configure Environment Variables

Copy the example environment file and update it with your Scene7 credentials:

```bash
cp example.env .env
```

Edit `.env` with your actual Scene7 credentials:

```bash
# Scene7 API Server URL
SERVER_URL="https://your-instance.scene7.com/scene7/services/IpsApiService"

# Scene7 Username (email address)
USERNAME="your-username@example.com"

# Scene7 Password
PASSWORD="your-password-here"

# Scene7 Company Name
COMPANY_NAME="YourCompanyName"

# Default folder path to search (use "/" for root)
FOLDER_PATH="/"

# Output format: csv, json, or list
OUTPUT_FORMAT="list"

# Number of records per page for pagination (10-1000 recommended)
RECORDS_PER_PAGE="10"
```

**Important**: The `.env` file is excluded from git (via `.gitignore`) to protect your credentials. Never commit your actual credentials to the repository.

### 3. Make Script Executable (Optional)

If you plan to use the shell script:

```bash
chmod +x list_assets.sh
```

## Usage

### Method 1: Using the Shell Script (Recommended)

The shell script automatically handles compilation, dependency management, and execution:

```bash
# Using environment variables from .env file
./list_assets.sh

# Or with command-line arguments
./list_assets.sh -u your-username@example.com -p your-password -c YourCompanyName

# Search in a specific folder with CSV output
./list_assets.sh -u your-username@example.com -p your-password -c YourCompanyName \
  -f "/content/dam/myfolder" -o csv -d assets.csv

# JSON output format
./list_assets.sh -u your-username@example.com -p your-password -c YourCompanyName -o json
```

#### Shell Script Options

- `-u, --username USERNAME`: Scene7 username (required)
- `-p, --password PASSWORD`: Scene7 password (required)
- `-c, --company COMPANY`: Scene7 company name (required)
- `-s, --server URL`: Scene7 server URL (optional, uses .env default)
- `-f, --folder PATH`: Folder path to search in (optional)
- `-o, --output FORMAT`: Output format: csv, json, or list (default: list)
- `-d, --output-file FILE`: Save output to file (optional)
- `-h, --help`: Show help message

### Method 2: Direct Java Execution

First, compile the Java class:

```bash
javac -cp "IPSApi-6.6_2013R1.jar:libs/*" IPSApiClient.java
```

Then run it:

```bash
java -cp "IPSApi-6.6_2013R1.jar:libs/*:." IPSApiClient \
  "https://your-instance.scene7.com/scene7/services/IpsApiService" \
  "your-username@example.com" \
  "your-password" \
  "YourCompanyName" \
  10 \
  "/" \
  "list"
```

#### Java Command Arguments

1. `serverUrl`: Scene7 API server URL
2. `username`: Scene7 username
3. `password`: Scene7 password
4. `companyName`: Scene7 company name
5. `recordsPerPage`: Number of records per page (10-1000)
6. `folderPath`: (optional) Folder path to search in
7. `outputFormat`: (optional) Output format: csv, json, or list (default: list)

## Output Formats

### List Format (Default)
```
image1.jpg (a|12345|image) - Image
document.pdf (a|67890|pdf) - Pdf
```

### CSV Format
```csv
image1.jpg,a|12345|image,Image
document.pdf,a|67890|pdf,Pdf
```

### JSON Format
```json
{"name":"image1.jpg","handle":"a|12345|image","type":"Image"}
{"name":"document.pdf","handle":"a|67890|pdf","type":"Pdf"}
```

## Troubleshooting

### Common Issues

#### 404 Error
- **Problem**: Incorrect server URL
- **Solution**: Verify your Scene7 API endpoint URL. The URL format should be:
  ```
  https://[your-instance].scene7.com/scene7/services/IpsApiService
  ```
- Check your Scene7 admin panel for the correct API endpoint URL

#### Authentication Error (401)
- **Problem**: Invalid username or password
- **Solution**: Verify your Scene7 credentials are correct

#### Company Handle Error
- **Problem**: Company name not found
- **Solution**: Ensure the `COMPANY_NAME` matches exactly as configured in your Scene7 instance

#### Java Not Found
- **Problem**: `java: command not found`
- **Solution**: Install Java 8 or higher and ensure it's in your PATH
  ```bash
  # Check Java version
  java -version
  ```

#### Dependencies Not Found
- **Problem**: Missing JAR files in `libs/` directory
- **Solution**: The shell script automatically downloads dependencies. If manual download is needed:
  ```bash
  # Dependencies are downloaded automatically by list_assets.sh
  # Or download manually from Maven Central
  ```

#### Compilation Errors
- **Problem**: Java compilation fails
- **Solution**: Ensure all dependencies are present in the `libs/` directory and the classpath is correct

## Dependencies

The project uses the following Java libraries (automatically managed):

- **Axis2**: SOAP web services framework
- **Axiom**: XML processing
- **WSDL4J**: WSDL processing
- **Commons Libraries**: HTTP client, logging, codec
- **Log4j**: Logging framework

All dependencies are stored in the `libs/` directory and are automatically downloaded by the shell script if missing.

## Security Notes

- Never commit your `.env` file with actual credentials
- The `.env` file is excluded via `.gitignore`
- Use environment variables or secure credential management in production
- Consider using API tokens instead of passwords when available

## License

This project is provided as-is for demonstration purposes. The Scene7 IPS API library (`IPSApi-6.6_2013R1.jar`) is provided by Adobe and subject to Adobe's licensing terms.

## Support

For issues related to:
- **Scene7 API**: Contact Adobe Scene7 support
- **This Project**: Open an issue on GitHub

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

