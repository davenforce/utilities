using System.Text.Json;
using ApiFactory.Tests.Shared;

namespace ApiFactory.Integration.Tests;

/// <summary>
/// Integration tests for /contractors/{contractorGuid}/phones endpoint.
/// Tests are driven by recorded UAT fixtures.
/// </summary>
public class ContractorPhonesTests : IDisposable
{
    private readonly HttpClient _apiFactoryClient;
    private bool _disposed;

    public ContractorPhonesTests()
    {
        // TODO: Configure API Factory base URL from configuration
        _apiFactoryClient = new HttpClient
        {
            BaseAddress = new Uri("http://localhost:5000")
        };
    }

    /// <summary>
    /// Loads all phone fixtures from the recorded directory.
    /// This method is called by xUnit's [MemberData] attribute.
    /// </summary>
    public static IEnumerable<object[]> PhoneFixtures()
    {
        var fixturesPath = Path.Combine(
            AppContext.BaseDirectory,
            "fixtures",
            "recorded",
            "yzer",
            "contractors",
            "phones"
        );

        if (!Directory.Exists(fixturesPath))
        {
            Console.WriteLine($"⚠️  Fixtures directory not found: {fixturesPath}");
            Console.WriteLine("    Run FixtureRecorder tool first to record fixtures.");
            yield break;
        }

        var jsonFiles = Directory.GetFiles(fixturesPath, "*.json", SearchOption.AllDirectories);

        if (jsonFiles.Length == 0)
        {
            Console.WriteLine($"⚠️  No fixture files found in: {fixturesPath}");
            Console.WriteLine("    Run FixtureRecorder tool first to record fixtures.");
            yield break;
        }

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

    [Theory]
    [MemberData(nameof(PhoneFixtures))]
    public async Task GetContractorPhones_ReturnsExpectedResponse(TestFixture fixture)
    {
        // Arrange
        var contractorGuid = fixture.Request.PathParams["contractorGuid"];
        var path = $"/contractors/{contractorGuid}/phones";

        Console.WriteLine($"Testing fixture: {fixture.Metadata.FixtureId}");
        Console.WriteLine($"  Scenario: {fixture.Metadata.Scenario}");
        Console.WriteLine($"  UAT Status: {fixture.Response.Status}");

        // Act
        var response = await _apiFactoryClient.GetAsync(path);
        var content = await response.Content.ReadAsStringAsync();
        var actualStatusCode = (int)response.StatusCode;

        Console.WriteLine($"  API Factory Status: {actualStatusCode}");

        // Assert - Status Code
        Assert.Equal(fixture.Response.Status, actualStatusCode);

        // Assert - Response body comparison
        if (actualStatusCode == 200)
        {
            // TODO: Add more sophisticated response comparison
            // For now, just verify we got some content back
            Assert.NotEmpty(content);

            // Could deserialize both and compare structure:
            // var expectedBody = JsonSerializer.Deserialize<JsonDocument>(fixture.Response.Body);
            // var actualBody = JsonSerializer.Deserialize<JsonDocument>(content);
            // Compare fields...
        }
    }

    [Fact]
    public void PhoneFixtures_ShouldLoadAtLeastOneFixture()
    {
        // Verify that fixture loading works
        var fixtures = PhoneFixtures().ToList();

        Assert.NotEmpty(fixtures);
        Assert.All(fixtures, f => Assert.IsType<TestFixture>(f[0]));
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
}
