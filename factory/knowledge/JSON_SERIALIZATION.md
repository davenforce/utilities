# JSON Serialization in OMS API

## Problem

OMS API responses must use **snake_case** JSON field names to match the legacy Contractors API format, but .NET defaults to **PascalCase**.

## Discovery (ENG-24310)

When implementing GET /contractors/{contractor_id}, integration tests failed with:
```
Field 'first_name' should exist in response
```

The API was returning `FirstName` (PascalCase) but fixtures expected `first_name` (snake_case).

## Solution

Configure `JsonSerializerOptions` in `Program.cs` to use snake_case naming policy:

```csharp
builder.Services.AddControllers(options =>
{
    options.Filters.Add<ClientIdExtractionAttribute>();
})
.AddJsonOptions(options =>
{
    options.JsonSerializerOptions.PropertyNamingPolicy = System.Text.Json.JsonNamingPolicy.SnakeCaseLower;
});
```

## Impact

**All API responses** will now serialize with snake_case field names:
- `FirstName` → `first_name`
- `ContractorNumericId` → `contractor_numeric_id`
- `DateOfBirth` → `date_of_birth`

This matches the legacy Contractors API format exactly.

## Testing

Fixtures recorded from UAT use snake_case, so integration tests validate:
1. Response has correct field names (snake_case)
2. Field values match expected UAT data
3. No breaking changes for API consumers

## Configuration Location

**File**: `OforceMacroServices/Servers/API/Program.cs`

```csharp
// Add services - register controllers with global client ID extraction filter
builder.Services.AddControllers(options =>
{
    options.Filters.Add<ClientIdExtractionAttribute>();
})
.AddJsonOptions(options =>
{
    options.JsonSerializerOptions.PropertyNamingPolicy = System.Text.Json.JsonNamingPolicy.SnakeCaseLower;
});
```

## Related

- DTOs in `Servers/API/DTOs/` use PascalCase property names
- Serialization converts PascalCase → snake_case automatically
- No need to add `[JsonPropertyName]` attributes to DTOs
