using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.Extensions.Configuration;
using ApiFactory.Tests.Shared;

namespace FixtureRecorder;

class Program
{
    static async Task<int> Main(string[] args)
    {
        try
        {
            Console.WriteLine("=== UAT Fixture Recorder ===\n");

            // Load configuration
            var config = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json", optional: false)
                .AddEnvironmentVariables()
                .Build();

            // Load scenarios
            var scenariosJson = await File.ReadAllTextAsync("scenarios.json");
            var scenariosDoc = JsonDocument.Parse(scenariosJson);
            var scenarios = scenariosDoc.RootElement.GetProperty("scenarios");

            var uatBaseUrl = config["Uat:BaseUrl"] ?? throw new Exception("UAT BaseUrl not configured");
            var outputBaseDir = config["Output:BaseDir"] ?? "../../fixtures/recorded";

            // Get OAuth token
            var tokenUri = config["Uat:Auth:TokenUrl"] ?? throw new Exception("TokenUrl not configured");
            var clientId = config["Uat:Auth:ClientId"] ?? throw new Exception("ClientId not configured");
            var clientSecret = config["Uat:Auth:ClientSecret"] ?? throw new Exception("ClientSecret not configured");
            var scope = config["Uat:Auth:Scope"] ?? "https://api.oforce.com/api";

            Console.WriteLine("Getting OAuth token...");
            var token = await GetOAuthToken(tokenUri, clientId, clientSecret, scope);
            Console.WriteLine($"✓ Token obtained\n");

            using var httpClient = new HttpClient { BaseAddress = new Uri(uatBaseUrl) };
            httpClient.DefaultRequestHeaders.Add("Authorization", $"Bearer {token}");

            foreach (var scenario in scenarios.EnumerateArray())
            {
                await RecordScenario(httpClient, scenario, outputBaseDir);
            }

            Console.WriteLine("\n✅ Recording complete!");
            return 0;
        }
        catch (Exception ex)
        {
            Console.Error.WriteLine($"❌ Error: {ex.Message}");
            Console.Error.WriteLine(ex.StackTrace);
            return 1;
        }
    }

    static async Task RecordScenario(HttpClient httpClient, JsonElement scenario, string outputBaseDir)
    {
        var scenarioId = scenario.GetProperty("scenarioId").GetString()!;
        var name = scenario.GetProperty("name").GetString()!;
        var endpoint = scenario.GetProperty("endpoint").GetString()!;
        var contractorGuid = scenario.GetProperty("contractorGuid").GetString()!;
        var client = scenario.GetProperty("client").GetString()!;

        Console.WriteLine($"Recording: {scenarioId}");
        Console.WriteLine($"  Name: {name}");
        Console.WriteLine($"  Endpoint: {endpoint}");

        // Build request path with x-api-key as query parameter (NOT header!)
        var path = endpoint.Replace("{contractorGuid}", contractorGuid) + "?x-api-key=C6F05C1C-4263-4602-9C9A-EBAFF7434C55";

        // Record start time
        var startTime = DateTime.UtcNow;
        var stopwatch = System.Diagnostics.Stopwatch.StartNew();

        // Make request
        HttpResponseMessage response;
        try
        {
            using var request = new HttpRequestMessage(HttpMethod.Get, path);
            response = await httpClient.SendAsync(request);
        }
        catch (Exception ex)
        {
            Console.WriteLine($"  ❌ Request failed: {ex.Message}");
            return;
        }

        stopwatch.Stop();
        var responseTime = (int)stopwatch.ElapsedMilliseconds;

        // Read response
        var responseBody = await response.Content.ReadAsStringAsync();
        var statusCode = (int)response.StatusCode;

        Console.WriteLine($"  Status: {statusCode}");
        Console.WriteLine($"  Response Time: {responseTime}ms");
        Console.WriteLine($"  Body Length: {responseBody.Length} bytes");

        // Build fixture
        var fixture = new TestFixture
        {
            Metadata = new FixtureMetadata
            {
                FixtureId = scenarioId,
                Scenario = name,
                ClientName = $"{client} 3PL LLC",
                ClientId = client == "Yzer" ? 1178 : 0,
                RecordedAt = startTime,
                RecordedBy = Environment.UserName,
                Tags = scenario.TryGetProperty("tags", out var tags)
                    ? tags.EnumerateArray().Select(t => t.GetString()!).ToList()
                    : new List<string>(),
                Priority = scenario.TryGetProperty("priority", out var priority)
                    ? priority.GetString()!
                    : "medium"
            },
            Request = new FixtureRequest
            {
                Method = "GET",
                Path = endpoint,
                PathParams = new Dictionary<string, string> { { "contractorGuid", contractorGuid } }
            },
            Response = new FixtureResponse
            {
                Status = statusCode,
                Body = responseBody,
                SizeBytes = responseBody.Length
            },
            Expectations = new FixtureExpectations
            {
                ResponseTimeMs = responseTime,
                ResponseTimeP95Ms = responseTime + 50 // Rough estimate
            },
            OmsMapping = new OmsMapping
            {
                TargetGraphqlQuery = "GetPartyPhones",
                TargetDatabase = "oms_core",
                TargetTables = new List<string> { "party", "party_contact", "xwalk_bridge" }
            }
        };

        // Save fixture
        var outputDir = Path.Combine(outputBaseDir, client.ToLower(), "contractors", "phones");
        Directory.CreateDirectory(outputDir);

        var fixtureNumber = scenarioId.Split('_').Last();
        var fileName = $"{fixtureNumber}_{name.ToLower().Replace(" ", "_").Replace(",", "")}.json";
        var outputPath = Path.Combine(outputDir, fileName);

        var options = new JsonSerializerOptions
        {
            WriteIndented = true,
            DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull
        };

        var fixtureJson = JsonSerializer.Serialize(fixture, options);
        await File.WriteAllTextAsync(outputPath, fixtureJson);

        Console.WriteLine($"  ✅ Saved: {outputPath}\n");
    }

    static async Task<string> GetOAuthToken(string tokenUri, string clientId, string clientSecret, string scope)
    {
        using var httpClient = new HttpClient();

        // Cognito expects client credentials in Basic auth header
        var credentials = Convert.ToBase64String(System.Text.Encoding.UTF8.GetBytes($"{clientId}:{clientSecret}"));
        httpClient.DefaultRequestHeaders.Add("Authorization", $"Basic {credentials}");

        var requestBody = new Dictionary<string, string>
        {
            { "client_id", clientId },
            { "grant_type", "client_credentials" },
            { "scope", scope }
        };

        var response = await httpClient.PostAsync(tokenUri, new FormUrlEncodedContent(requestBody));

        if (!response.IsSuccessStatusCode)
        {
            var error = await response.Content.ReadAsStringAsync();
            throw new Exception($"OAuth token request failed: {response.StatusCode} - {error}");
        }

        var responseJson = await response.Content.ReadAsStringAsync();
        var tokenDoc = JsonDocument.Parse(responseJson);
        var accessToken = tokenDoc.RootElement.GetProperty("access_token").GetString();

        return accessToken ?? throw new Exception("No access_token in response");
    }
}
