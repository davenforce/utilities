using System.Text.Json;
using ApiFactory.Tests.Shared;

namespace ApiFactory.Integration.Tests;

/// <summary>
/// Integration tests for /contractor-guids endpoint (ENG-24314).
/// Tests are driven by recorded OMS fixtures.
/// </summary>
public class ContractorGuidsTests : IDisposable
{
    private readonly HttpClient _apiFactoryClient;
    private bool _disposed;

    public ContractorGuidsTests()
    {
        // TODO: Configure API Factory base URL from configuration
        _apiFactoryClient = new HttpClient
        {
            BaseAddress = new Uri("http://localhost:5000")
        };
    }

    /// <summary>
    /// Loads all contractor-guids fixtures from the recorded directory.
    /// This method is called by xUnit's [MemberData] attribute.
    /// </summary>
    public static IEnumerable<object[]> ContractorGuidsFixtures()
    {
        var fixturesBasePath = Path.Combine(
            AppContext.BaseDirectory,
            "fixtures",
            "recorded"
        );

        if (!Directory.Exists(fixturesBasePath))
        {
            Console.WriteLine($"⚠️  Fixtures directory not found: {fixturesBasePath}");
            Console.WriteLine("    Run FixtureRecorder tool first to record fixtures.");
            yield break;
        }

        // Load fixtures from all client directories
        var clientDirs = new[] { "yzer", "xpedited", "tforce", "tandt" };

        foreach (var clientDir in clientDirs)
        {
            var fixturesPath = Path.Combine(fixturesBasePath, clientDir, "contractor-guids");

            if (!Directory.Exists(fixturesPath))
            {
                Console.WriteLine($"⚠️  Fixtures directory not found: {fixturesPath}");
                continue;
            }

            var jsonFiles = Directory.GetFiles(fixturesPath, "*.json", SearchOption.AllDirectories);

            foreach (var file in jsonFiles)
            {
                var json = File.ReadAllText(file);
                var fixture = JsonSerializer.Deserialize<TestFixture>(json, new JsonSerializerOptions
                {
                    PropertyNameCaseInsensitive = true
                });

                if (fixture == null)
                {
                    Console.WriteLine($"⚠️  Failed to deserialize fixture: {file}");
                    continue;
                }

                // Return fixture wrapped in object array for xUnit [MemberData]
                yield return new object[] { fixture };
            }
        }
    }

    [Theory]
    [MemberData(nameof(ContractorGuidsFixtures))]
    public async Task GetContractorGuids_ReturnsExpectedResponse(TestFixture fixture)
    {
        // Arrange
        var path = fixture.Request.Path;

        Console.WriteLine($"Testing fixture: {fixture.Metadata.FixtureId}");
        Console.WriteLine($"  Client: {fixture.Metadata.ClientName}");
        Console.WriteLine($"  Scenario: {fixture.Metadata.Scenario}");
        Console.WriteLine($"  Expected Status: {fixture.Response.Status}");

        // Act
        var response = await _apiFactoryClient.GetAsync(path);
        var content = await response.Content.ReadAsStringAsync();
        var actualStatusCode = (int)response.StatusCode;

        Console.WriteLine($"  Actual Status: {actualStatusCode}");

        // Assert - Status Code
        Assert.Equal(fixture.Response.Status, actualStatusCode);

        // Assert - Response body comparison
        if (actualStatusCode == 200)
        {
            Assert.NotEmpty(content);

            // Parse both responses
            var expectedResponse = JsonSerializer.Deserialize<ContractorGuidsResponse>(fixture.Response.Body);
            var actualResponse = JsonSerializer.Deserialize<ContractorGuidsResponse>(content);

            Assert.NotNull(expectedResponse);
            Assert.NotNull(actualResponse);
            Assert.NotNull(actualResponse.ContractorGuids);

            // Verify contractor count matches
            var expectedCount = expectedResponse.ContractorGuids.Count;
            var actualCount = actualResponse.ContractorGuids.Count;

            Console.WriteLine($"  Expected Count: {expectedCount}");
            Console.WriteLine($"  Actual Count: {actualCount}");

            Assert.Equal(expectedCount, actualCount);

            // Verify all expected GUIDs are present
            var expectedGuids = expectedResponse.ContractorGuids.ToHashSet();
            var actualGuids = actualResponse.ContractorGuids.ToHashSet();

            Assert.Equal(expectedGuids, actualGuids);
        }
    }

    [Fact]
    public void ContractorGuidsFixtures_ShouldLoadAtLeastOneFixture()
    {
        // Verify that fixture loading works
        var fixtures = ContractorGuidsFixtures().ToList();

        Assert.NotEmpty(fixtures);
        Assert.All(fixtures, f => Assert.IsType<TestFixture>(f[0]));
    }

    [Fact]
    public void ContractorGuidsFixtures_ShouldLoadAllMigratedClients()
    {
        // Verify we have fixtures for all 4 migrated clients
        var fixtures = ContractorGuidsFixtures().ToList();
        var clientNames = fixtures
            .Select(f => ((TestFixture)f[0]).Metadata.ClientName)
            .Distinct()
            .ToList();

        Console.WriteLine($"Loaded fixtures for {clientNames.Count} clients:");
        foreach (var client in clientNames)
        {
            Console.WriteLine($"  - {client}");
        }

        // Should have at least 4 clients (Yzer, Xpedited, TForce, T&T)
        Assert.True(clientNames.Count >= 4, $"Expected at least 4 clients, found {clientNames.Count}");
    }

    public void Dispose()
    {
        Dispose(true);
        GC.SuppressFinalize(this);
    }

    protected virtual void Dispose(bool disposing)
    {
        if (!_disposed)
        {
            if (disposing)
            {
                _apiFactoryClient?.Dispose();
            }
            _disposed = true;
        }
    }

    /// <summary>
    /// Response model for contractor-guids endpoint
    /// </summary>
    private class ContractorGuidsResponse
    {
        public List<Guid> ContractorGuids { get; set; } = new();
    }
}
