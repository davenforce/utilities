# Shared Library: Caching

The Caching library provides Redis distributed caching functionality for all microservices in the Oforce Macro Services system.

## Overview

**Namespace**: `OforceMacroServices.Shared.Caching`  
**Package**: Caching.csproj  
**Purpose**: Distributed caching with Redis

This library provides:
- Simple one-line Redis setup
- Distributed caching across services
- Consistent caching patterns
- Configuration-based setup

## Installation

### Add Project Reference

```xml
<ItemGroup>
  <ProjectReference Include="..\..\Shared\Caching\Caching.csproj" />
</ItemGroup>
```

### Configuration

Add to `appsettings.json`:

```json
{
  "Redis": {
    "ConnectionString": "localhost:6379",
    "InstanceName": "YourServiceName:"
  }
}
```

## Usage

### Basic Setup

```csharp
using Caching.Extensions;

var builder = WebApplication.CreateBuilder(args);

// Add Redis distributed cache
builder.Services.AddRedisCache(builder.Configuration);
```

### Using in Services

```csharp
using Microsoft.Extensions.Caching.Distributed;

public class MyService
{
    private readonly IDistributedCache _cache;

    public MyService(IDistributedCache cache)
    {
        _cache = cache;
    }

    public async Task<string> GetDataAsync(string key)
    {
        // Try to get from cache
        var cached = await _cache.GetStringAsync(key);
        if (cached != null)
        {
            return cached;
        }

        // Fetch from source and cache
        var data = await FetchDataFromSourceAsync();
        
        await _cache.SetStringAsync(key, data, new DistributedCacheEntryOptions
        {
            AbsoluteExpirationRelativeToNow = TimeSpan.FromMinutes(10)
        });

        return data;
    }
}
```

## Key Interfaces

### IDistributedCache

**Namespace**: `Microsoft.Extensions.Caching.Distributed`

**Key Methods**:
- `GetAsync(string key)` - Get cached value
- `SetAsync(string key, byte[] value, DistributedCacheEntryOptions options)` - Set cached value
- `RefreshAsync(string key)` - Refresh cache expiration
- `RemoveAsync(string key)` - Remove cached value

### Extension Methods

**String Extensions**:
- `GetStringAsync(string key)`
- `SetStringAsync(string key, string value, DistributedCacheEntryOptions options)`

## Configuration Options

| Setting | Description | Example |
|---------|-------------|---------|
| `ConnectionString` | Redis server connection | `localhost:6379` |
| `InstanceName` | Key prefix for service | `Integration:` |

## Best Practices

### ✅ DO

- Use meaningful cache keys
- Set appropriate expiration times
- Handle cache misses gracefully
- Use the InstanceName to avoid key collisions
- Cache expensive operations

### ❌ DON'T

- Cache sensitive data without encryption
- Use infinite cache expiration
- Cache rapidly changing data
- Ignore cache failures
- Use very long cache keys

## Cache Key Patterns

```csharp
// Good key patterns
"User:{userId}"
"Document:{docId}:Metadata"
"FeatureFlag:{flagName}"
"Session:{sessionId}"

// Bad key patterns
"data"  // Too generic
"veryLongKeyWithLotsOfInformationThatCouldBeShortened"  // Too long
```

## Dependencies

- Microsoft.Extensions.Caching.StackExchangeRedis (v8.0.0)
- Microsoft.Extensions.Configuration.Abstractions (v8.0.0)

## Services Using This Library

- [[Domain Base Service]]
- [[Domain User Service]]
- [[Domain Integration Service]]
- [[Shared UserAuth]] - Caches user profiles
- [[Shared FeatureFlag]] - Caches feature flags

## Related Pages

- [[Architecture Overview]]
- [[Technology Stack]]
- [[Shared FeatureFlag]]
- [[Shared UserAuth]]

## Full Documentation

For complete documentation including advanced configuration and examples, see:  
`Shared/Caching/README.md` in the repository.

---

**Last Updated**: November 2025  
**Version**: 1.0
