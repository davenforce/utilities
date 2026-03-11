namespace ApiFactory.Tests.Shared;

/// <summary>
/// Represents a recorded HTTP request/response pair from UAT for use in integration tests.
/// </summary>
public class TestFixture
{
    public FixtureMetadata Metadata { get; set; } = new();
    public FixtureRequest Request { get; set; } = new();
    public FixtureResponse Response { get; set; } = new();
    public FixtureExpectations? Expectations { get; set; }
    public OmsMapping? OmsMapping { get; set; }
}

public class FixtureMetadata
{
    public string FixtureId { get; set; } = string.Empty;
    public string Scenario { get; set; } = string.Empty;
    public string ClientName { get; set; } = string.Empty;
    public int ClientId { get; set; }
    public DateTime RecordedAt { get; set; }
    public string RecordedBy { get; set; } = string.Empty;
    public string UatApiVersion { get; set; } = "v1";
    public List<string> Tags { get; set; } = new();
    public string Priority { get; set; } = "medium";
    public string? ExpectedFrequency { get; set; }
}

public class FixtureRequest
{
    public string Method { get; set; } = "GET";
    public string Path { get; set; } = string.Empty;
    public Dictionary<string, string> PathParams { get; set; } = new();
    public Dictionary<string, string> QueryParams { get; set; } = new();
    public Dictionary<string, string> Headers { get; set; } = new();
    public object? Body { get; set; }
}

public class FixtureResponse
{
    public int Status { get; set; }
    public Dictionary<string, string> Headers { get; set; } = new();
    public string Body { get; set; } = string.Empty; // Raw JSON string
    public string? BodyHash { get; set; }
    public int SizeBytes { get; set; }
}

public class FixtureExpectations
{
    public int? ResponseTimeMs { get; set; }
    public int? ResponseTimeP95Ms { get; set; }
    public bool ExactMatch { get; set; } = false;
}

public class OmsMapping
{
    public string? TargetGraphqlQuery { get; set; }
    public string? TargetDatabase { get; set; }
    public List<string> TargetTables { get; set; } = new();
}
