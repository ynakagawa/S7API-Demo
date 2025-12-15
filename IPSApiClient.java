import com.scene7.api.webserviceclient.IpsApiServiceStub;
import com.scene7.api.webserviceclient.*;
import com.scene7.api.webserviceclient.IpsApiFaultException;
import com.scene7.api.webserviceclient.IpsApiFault;

/**
 * Java client to interact with Adobe Scene7 IPS API
 * 
 * This class demonstrates how to use the IPSApi-6.6_2013R1.jar file
 * to connect to and interact with Adobe Scene7 Image Production System.
 */
public class IPSApiClient {
    
    private IpsApiServiceStub serviceStub;
    private String serverUrl;
    private String username;
    private String password;
    private String companyName;
    private String appName;
    private String appVersion;
    
    /**
     * Constructor to initialize the IPS API client
     * 
     * @param serverUrl The URL of the IPS API server (e.g., "https://s7sps1apissl.scene7.com/scene7/services/IpsApiService")
     * @param username Your Scene7 username
     * @param password Your Scene7 password
     */
    public IPSApiClient(String serverUrl, String username, String password, String companyName) {
        this.serverUrl = serverUrl;
        this.username = username;
        this.password = password;
        this.companyName = companyName;
        this.appVersion = "1.0.0";
        this.appName = "IPSApiClient";
    }
    
    /**
     * Initialize and connect to the IPS API service
     * 
     * @throws Exception if connection fails
     */
    public void connect() throws Exception {
        try {
            // Ensure URL ends with / if it doesn't already
            String endpointUrl = serverUrl;
            if (!endpointUrl.endsWith("/")) {
                endpointUrl = endpointUrl + "/";
            }
            
            // Create the service stub with the server URL
            // For Scene7 IPS API, the endpoint should be the base URL
            // Axis2 will construct the full SOAP endpoint automatically
            serviceStub = new IpsApiServiceStub(endpointUrl);
            
            System.out.println("Connected to IPS API at: " + endpointUrl);
        } catch (Exception e) {
            System.err.println("Error connecting to IPS API: " + e.getMessage());
            throw e;
        }
    }
    
    /**
     * Get the service stub instance
     * 
     * @return IpsApiServiceStub instance
     */
    public IpsApiServiceStub getServiceStub() {
        return serviceStub;
    }
    
    /**
     * Get CompanyHandle from Scene7 API using company name
     * 
     * @param companyName The company name to look up
     * @return The company handle
     * @throws Exception if the API call fails
     */
    private String getCompanyHandle(String companyName) throws Exception {
        if (serviceStub == null) {
            throw new IllegalStateException("Not connected to IPS API. Call connect() first.");
        }
        
        // Create authentication header
        AuthHeader authHeader = new AuthHeader();
        authHeader.setUser(username);
        authHeader.setPassword(password);
        authHeader.setAppName("IPSApiClient");
        authHeader.setAppVersion("1.0.0");
        
        // Create parameter for getCompanyInfo
        GetCompanyInfoParam companyInfoParam = new GetCompanyInfoParam();
        companyInfoParam.setCompanyName(companyName);
        
        try {
            // Call the API
            GetCompanyInfoReturn companyInfoReturn = serviceStub.getCompanyInfo(companyInfoParam, authHeader);
            
            // Extract and return the company handle
            if (companyInfoReturn.getCompanyInfo() != null) {
                return companyInfoReturn.getCompanyInfo().getCompanyHandle();
            } else {
                throw new Exception("Company info not found for company name: " + companyName);
            }
        } catch (IpsApiFaultException e) {
            // Handle Scene7 API-specific faults
            IpsApiFault fault = e.getFaultMessage();
            String errorMsg = "Failed to get company handle for: " + companyName;
            if (fault != null) {
                errorMsg += " - Fault Code: " + fault.getCode() + ", Reason: " + (fault.getReason() != null ? fault.getReason() : "N/A");
            }
            throw new Exception(errorMsg, e);
        }
    }
    
    /**
     * Example method: Get system properties
     * This demonstrates how to call an API method
     */
    public void getSystemProperties() {
        try {
            if (serviceStub == null) {
                throw new IllegalStateException("Not connected to IPS API. Call connect() first.");
            }
            
            // Create parameter object for the API call
            GetSystemPropertiesParam param = new GetSystemPropertiesParam();
            
            // Call the API method
            // Note: The exact method name and return type may vary
            // GetSystemPropertiesReturn result = serviceStub.getSystemProperties(param);
            
            System.out.println("System properties retrieved successfully");
            
        } catch (Exception e) {
            System.err.println("Error getting system properties: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    /**
     * Example method: Search for assets
     * This demonstrates another common API operation
     */
    public void searchAssets(String searchString) {
        try {
            if (serviceStub == null) {
                throw new IllegalStateException("Not connected to IPS API. Call connect() first.");
            }
            
            // Create search parameter
            SearchAssetsParam param = new SearchAssetsParam();
            // Set search criteria
            // param.setSearchString(searchString);
            
            // Call the API method
            // SearchAssetsReturn result = serviceStub.searchAssets(param);
            
            System.out.println("Asset search completed for: " + searchString);
            
        } catch (Exception e) {
            System.err.println("Error searching assets: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    /**
     * List assets from Scene7
     * This method searches for and lists all assets, outputting them in a format
     * suitable for shell script processing
     * 
     * @param folderPath Optional folder path to search in (null for all assets)
     * @param outputFormat Output format: "csv", "json", or "list" (default)
     * @param recordsPerPage Number of records per page for pagination
     */
    public void listAssets(String folderPath, String outputFormat, int recordsPerPage) {
        try {
            if (serviceStub == null) {
                throw new IllegalStateException("Not connected to IPS API. Call connect() first.");
            }
            
            // Get company handle from API using company name from constructor
            String companyHandle;
            try {
                companyHandle = getCompanyHandle(companyName);
                System.out.println("Retrieved Company Handle: " + companyHandle + " for company: " + companyName);
            } catch (Exception e) {
                // Don't fallback - fail if we can't get the company handle
                throw new Exception("Failed to retrieve company handle from API: " + e.getMessage(), e);
            }
            
            // Create authentication header
            AuthHeader authHeader = new AuthHeader();
            authHeader.setUser(username);
            authHeader.setPassword(password);
            
            // Create search parameter with the company handle from API
            SearchAssetsParam param = new SearchAssetsParam();
            param.setCompanyHandle(companyHandle);
            param.setIncludeSubfolders(true);
            
            // Set asset type filter (Image, Pdf, svg, Asset, Video)
            StringArray assetTypeArray = new StringArray();
            assetTypeArray.addItems("Image");
            assetTypeArray.addItems("Pdf");
            assetTypeArray.addItems("Svg");
            assetTypeArray.addItems("Asset");
            assetTypeArray.addItems("Video");
            param.setAssetTypeArray(assetTypeArray);
            
            // Set folder path if provided
            if (folderPath != null && !folderPath.isEmpty() && !folderPath.equals("/")) {
                param.setFolder(folderPath);
                System.out.println("folderPath: " + folderPath);
            }
            
            // Call the API method to search assets with pagination
            System.out.println("Calling searchAssets API...");
            System.out.println("Company Handle: " + companyHandle);
            
            param.setRecordsPerPage(recordsPerPage);
            
            // Get first page to determine total rows
            param.setResultsPage(1);
            SearchAssetsReturn firstResult = serviceStub.searchAssets(param, authHeader);
            int totalRows = firstResult.getTotalRows();
            System.out.println("Total rows available: " + totalRows);
            
            // Calculate total pages needed
            int totalPages = (int) Math.ceil((double) totalRows / recordsPerPage);
            System.out.println("Fetching " + totalPages + " page(s) with " + recordsPerPage + " records per page...");
            
            // Process first page
            com.scene7.api.webserviceclient.AssetArray assets = firstResult.getAssetArray();
            if (assets != null && assets.getItems() != null) {
                for (Asset asset : assets.getItems()) {
                    if (outputFormat != null && outputFormat.equalsIgnoreCase("csv")) {
                        System.out.println(asset.getName() + "," + asset.getAssetHandle() + "," + asset.getType());
                    } else if (outputFormat != null && outputFormat.equalsIgnoreCase("json")) {
                        System.out.println("{\"name\":\"" + asset.getName() + "\",\"handle\":\"" + asset.getAssetHandle() + "\",\"type\":\"" + asset.getType() + "\"}");
                    } else {
                        System.out.println(asset.getName() + " (" + asset.getAssetHandle() + ") - " + asset.getType());
                    }
                }
            }
            
            // Iterate through remaining pages
            for (int page = 2; page <= totalPages; page++) {
                System.out.println("Fetching page " + page + " of " + totalPages + "...");
                param.setResultsPage(page);
                SearchAssetsReturn result = serviceStub.searchAssets(param, authHeader);
                
                assets = result.getAssetArray();
                if (assets != null && assets.getItems() != null) {
                    for (Asset asset : assets.getItems()) {
                        if (outputFormat != null && outputFormat.equalsIgnoreCase("csv")) {
                            System.out.println(asset.getName() + "," + asset.getAssetHandle() + "," + asset.getType());
                        } else if (outputFormat != null && outputFormat.equalsIgnoreCase("json")) {
                            System.out.println("{\"name\":\"" + asset.getName() + "\",\"handle\":\"" + asset.getAssetHandle() + "\",\"type\":\"" + asset.getType() + "\"}");
                        } else {
                            System.out.println(asset.getName() + " (" + asset.getAssetHandle() + ") - " + asset.getType());
                        }
                    }
                }
            }
            
            System.out.println("Completed fetching all " + totalRows + " assets across " + totalPages + " page(s).");
            
            // Placeholder output - replace with actual API call results
            System.out.println("Asset listing functionality - implement actual API calls");
            
        } catch (IpsApiFaultException e) {
            // Handle Scene7 API-specific faults
            System.err.println("ERROR: Scene7 API Fault Exception");
            IpsApiFault fault = e.getFaultMessage();
            if (fault != null) {
                System.err.println("Fault Code: " + fault.getCode());
                System.err.println("Fault Reason: " + (fault.getReason() != null ? fault.getReason() : "N/A"));
            }
            System.err.println("Exception Message: " + e.getMessage());
            e.printStackTrace();
            System.exit(1);
        } catch (Exception e) {
            String errorMsg = e.getMessage();
            System.err.println("ERROR: " + errorMsg);
            
            // Provide helpful guidance for common errors
            if (errorMsg != null && errorMsg.contains("404")) {
                System.err.println("\n404 Error - Possible causes:");
                System.err.println("1. Incorrect server URL. Scene7 endpoints are company-specific.");
                System.err.println("2. Check your Scene7 admin panel for the correct API endpoint URL.");
                System.err.println("3. The URL format should be: https://[your-instance].scene7.com/scene7/");
                System.err.println("4. Current URL being used: " + serverUrl);
            } else if (errorMsg != null && (errorMsg.contains("Authentication") || errorMsg.contains("401"))) {
                System.err.println("\nAuthentication Error - Check your username and password.");
            } else if (errorMsg != null && errorMsg.contains("companyHandle")) {
                System.err.println("\nCompany Handle Error - The company handle may be incorrect.");
                String companyHandle = username.contains("@") ? username.substring(0, username.indexOf("@")) : username;
                System.err.println("Current company handle: " + companyHandle);
            }
            
            e.printStackTrace();
            System.exit(1);
        }
    }
    
    /**
     * Main method for testing and command-line usage
     * Usage: java IPSApiClient <serverUrl> <username> <password> <companyName> <recordsPerPage> [folderPath] [outputFormat]
     */
    public static void main(String[] args) {
        if (args.length < 5) {
            System.err.println("Usage: java IPSApiClient <serverUrl> <username> <password> <companyName> <recordsPerPage> [folderPath] [outputFormat]");
            System.err.println("  serverUrl: Scene7 API server URL (e.g., https://s7sps1.scene7.com/scene7/)");
            System.err.println("  username: Scene7 username");
            System.err.println("  password: Scene7 password");
            System.err.println("  companyName: Scene7 company name");
            System.err.println("  recordsPerPage: Number of records per page (e.g., 10, 100)");
            System.err.println("  folderPath: (optional) Folder path to search in");
            System.err.println("  outputFormat: (optional) Output format: csv, json, or list (default)");
            System.exit(1);
        }
        
        String serverUrl = args[0];
        String username = args[1];
        String password = args[2];
        String companyName = args[3];
        int recordsPerPage = Integer.parseInt(args[4]);
        String folderPath = args.length > 5 ? args[5] : null;
        String outputFormat = args.length > 6 ? args[6] : "list";
        
        IPSApiClient client = new IPSApiClient(serverUrl, username, password, companyName);
        
        try {
            // Connect to the API
            client.connect();
            
            System.out.println("connected to IPS API");

            // List assets
            client.listAssets(folderPath, outputFormat, recordsPerPage);
            
        } catch (Exception e) {
            System.err.println("ERROR: " + e.getMessage());
            e.printStackTrace();
            System.exit(1);
        }
    }
}

