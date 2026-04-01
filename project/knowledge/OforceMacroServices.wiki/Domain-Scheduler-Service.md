# Domain: Scheduler Service

The Scheduler service manages scheduled jobs, background tasks, recurring processes, and related operations within the Oforce Macro Services system.

## Overview

**Port**: 7009 (Development), 8080 (Production)  
**Database**: SchedulerService DB  
**Purpose**: Job scheduling and background task management

The Scheduler service provides:
- Job scheduling and execution
- Background task management
- Recurring job configuration
- Job monitoring and logging
- Job failure handling and retries

## Service Responsibilities

### Primary Functions

1. **Job Scheduling**
   - Schedule one-time jobs
   - Configure recurring jobs (cron expressions)
   - Manage job dependencies
   - Handle job prioritization
   - Queue management

2. **Job Execution**
   - Execute scheduled jobs
   - Manage concurrent execution
   - Handle job timeouts
   - Process job cancellations
   - Track execution status

3. **Background Tasks**
   - Data cleanup tasks
   - Report generation
   - Batch processing
   - System maintenance
   - Data synchronization

4. **Monitoring & Alerting**
   - Track job execution history
   - Monitor job failures
   - Alert on critical failures
   - Performance metrics
   - Resource utilization tracking

## Interfaces

### IHttpService

**Namespace**: `Scheduler.Interfaces.Services`

```csharp
namespace Scheduler.Interfaces.Services
{
    public interface IHttpService
    {
        IHttpClientFactory HttpClientFactory();
        HttpClient GetIntegrationsApiClient();
    }
}
```

### Additional Service Interfaces

- `ISchedulerService` - Core scheduling operations
- `IJobExecutionService` - Job execution management
- `IJobHistoryService` - Job history tracking
- `IRecurringJobService` - Recurring job configuration

## GraphQL Schema

```graphql
query {
  jobs(
    where: { status: { eq: SCHEDULED } }
    order: { nextRunAt: ASC }
  ) {
    id
    name
    jobType
    schedule
    nextRunAt
    lastRunAt
    status
  }
  
  job(id: "guid-here") {
    id
    name
    description
    schedule
    parameters
    executionHistory {
      startedAt
      completedAt
      status
      duration
      errorMessage
    }
  }
  
  jobExecutions(
    where: { status: { eq: FAILED } }
    take: 50
  ) {
    id
    jobName
    startedAt
    errorMessage
    retryCount
  }
}

mutation {
  createJob(input: {
    name: "Daily Report Generation"
    jobType: "REPORT"
    schedule: "0 0 * * *"
    parameters: {
      reportType: "DAILY_SUMMARY"
    }
  }) {
    id
    nextRunAt
  }
  
  runJobNow(jobId: "guid-here") {
    success
    executionId
  }
  
  pauseJob(jobId: "guid-here") {
    success
    message
  }
  
  resumeJob(jobId: "guid-here") {
    success
    nextRunAt
  }
}
```

## Configuration

### appsettings.json

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=SchedulerService;..."
  },
  "SchedulerService": {
    "MaxConcurrentJobs": 10,
    "DefaultJobTimeout": 3600,
    "MaxRetryAttempts": 3,
    "RetryDelaySeconds": 60,
    "EnableJobHistory": true,
    "HistoryRetentionDays": 90
  }
}
```

## Common Scheduled Jobs

### Daily Jobs

```
0 0 * * *  - Daily Summary Reports
0 2 * * *  - Data Cleanup
0 3 * * *  - Database Maintenance
0 6 * * *  - Cache Warming
```

### Weekly Jobs

```
0 0 * * 0  - Weekly Reports
0 1 * * 0  - Archive Old Data
```

### Monthly Jobs

```
0 0 1 * *  - Monthly Reports
0 2 1 * *  - Subscription Renewals
```

## Job Types

### Report Jobs
- Daily summaries
- Weekly analytics
- Monthly financial reports
- Custom ad-hoc reports

### Maintenance Jobs
- Database cleanup
- Log rotation
- Cache invalidation
- Temporary file cleanup

### Integration Jobs
- Data synchronization
- External API polling
- Webhook retries
- Batch updates

### Notification Jobs
- Email campaigns
- Reminder notifications
- Expiration warnings
- Status updates

## Dependencies

### Shared Library Dependencies

- [[Shared BaseShared]] - Data access
- [[Shared UserAuth]] - Authentication
- [[Shared FeatureFlag]] - Feature flags
- [[Shared Auditor]] - Job execution logging

### Integration with Other Services

The Scheduler service interacts with other services to execute jobs:

- [[Domain Settlement Service]] - Settlement calculations
- [[Domain Document Service]] - Document processing
- [[Domain Integration Service]] - Data synchronization
- [[Domain Enrollment Service]] - Enrollment workflow triggers

## Job Execution Framework

### Supported Frameworks

- Hangfire - Background job processing
- Quartz.NET - Advanced scheduling
- Custom job runners

### Execution Patterns

- **Fire and Forget**: One-time execution, no tracking
- **Delayed**: Execute after a specific delay
- **Recurring**: Execute on a schedule
- **Continuations**: Chain jobs together

## Monitoring

### Health Checks

```graphql
query {
  schedulerHealth {
    activeJobs
    pendingJobs
    failedJobsLast24h
    averageExecutionTime
  }
}
```

### Job Status

- **Scheduled**: Waiting for execution
- **Running**: Currently executing
- **Completed**: Successfully finished
- **Failed**: Execution failed
- **Paused**: Temporarily disabled
- **Cancelled**: Manually stopped

## Best Practices

### ✅ DO

- Use cron expressions for recurring jobs
- Implement idempotent job logic
- Log job execution details
- Handle job failures gracefully
- Set appropriate timeouts
- Monitor job performance

### ❌ DON'T

- Run long-running operations synchronously
- Skip error handling
- Ignore failed jobs
- Create duplicate jobs
- Use arbitrary sleep delays
- Block the scheduler thread

## Error Handling

### Retry Strategy

```
Attempt 1: Immediate
Attempt 2: 1 minute delay
Attempt 3: 5 minutes delay
Failed: Alert administrator
```

### Failure Scenarios

- Database connection failures
- External API timeouts
- Resource exhaustion
- Data validation errors
- Business logic exceptions

## Related Pages

- [[Architecture Overview]]
- [[Domain Base Service]]
- [[Domain Integration Service]]
- [[Technology Stack]]

---

**Last Updated**: November 2025  
**Version**: 1.0
