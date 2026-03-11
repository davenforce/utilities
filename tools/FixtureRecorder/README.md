# UAT Fixture Recorder

C# console application to record HTTP request/response pairs from UAT Contractors API for use in integration tests.

## Quick Start

### 1. Configure UAT Access

Set environment variables or edit `appsettings.json`:

```bash
export UAT_CLIENT_ID="your-client-id"
export UAT_CLIENT_SECRET="your-client-secret"
```

### 2. Build and Run

```bash
cd tools/FixtureRecorder
dotnet run
```

### 3. View Recorded Fixtures

Fixtures are saved to `fixtures/recorded/yzer/contractors/phones/`:

```json
{
  "metadata": {
    "fixtureId": "yzer_phones_01",
    "scenario": "Get phones for active contractor",
    "clientName": "Yzer 3PL LLC",
    "recordedAt": "2026-03-09T12:34:56Z",
    "tags": ["phones", "active"]
  },
  "request": {
    "method": "GET",
    "path": "/contractors/{contractorGuid}/phones",
    "pathParams": {
      "contractorGuid": "8890386A-C471-4359-4437-08DCC8FFCFFF"
    }
  },
  "response": {
    "status": 200,
    "body": "{ ... }",
    "sizeBytes": 1234
  }
}
```

## Adding More Scenarios

Edit `scenarios.json`:

```json
{
  "scenarios": [
    {
      "scenarioId": "yzer_phones_02",
      "name": "Get phones for inactive contractor",
      "endpoint": "/contractors/{contractorGuid}/phones",
      "client": "Yzer",
      "contractorGuid": "6338C31D-F0BE-406A-C4BB-08DC8F85A810",
      "expectedStatus": 200,
      "tags": ["phones", "inactive"]
    }
  ]
}
```

## Using Fixtures in Tests

Recorded fixtures are automatically loaded by xUnit tests:

```bash
cd tests/ApiFactory.Integration.Tests
dotnet test
```

See: `tests/ApiFactory.Integration.Tests/ContractorPhonesTests.cs`

## Next Steps

1. **Add OAuth authentication** - Currently records without auth (will get 401)
2. **Add more scenarios** - Record different contractors, error cases
3. **Enhance test assertions** - Compare response structure, not just status code
4. **Record other endpoints** - `/contractors/{id}`, `/contractors`, etc.
