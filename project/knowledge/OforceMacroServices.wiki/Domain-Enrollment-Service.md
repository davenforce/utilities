# Domain: Enrollment Service

The Enrollment service manages enrollment processes, applications, workflows, and related operations within the Oforce Macro Services system.

## Overview

**Port**: 7005 (Development), 8080 (Production)  
**Database**: EnrollmentService DB  
**Purpose**: Enrollment process management

The Enrollment service provides:
- Enrollment application processing
- Multi-step enrollment workflows
- Application status tracking
- Document requirements management
- Approval workflow automation

## Service Responsibilities

### Primary Functions

1. **Application Management**
   - Create and submit enrollment applications
   - Track application status
   - Manage application forms
   - Handle application modifications

2. **Workflow Orchestration**
   - Multi-step enrollment process
   - Conditional workflow logic
   - Approval routing
   - Notification triggers

3. **Document Requirements**
   - Define required documents
   - Track document submissions
   - Validate document completeness
   - Manage document checklists

4. **Approval Processing**
   - Route for approvals
   - Track approval status
   - Manage approval hierarchy
   - Handle rejections and revisions

## Interfaces

### IHttpService

**Namespace**: `Enrollment.Interfaces.Services`

```csharp
namespace Enrollment.Interfaces.Services
{
    public interface IHttpService
    {
        IHttpClientFactory HttpClientFactory();
        HttpClient GetIntegrationsApiClient();
    }
}
```

## GraphQL Schema

```graphql
query {
  enrollments(
    where: { status: { eq: PENDING } }
    order: { submittedAt: DESC }
  ) {
    id
    applicantName
    status
    currentStep
    submittedAt
  }
  
  enrollment(id: "guid-here") {
    id
    applicantName
    status
    steps {
      stepNumber
      stepName
      status
      completedAt
    }
    documents {
      type
      submitted
      approved
    }
  }
}

mutation {
  createEnrollment(input: {
    applicantName: "John Doe"
    applicantEmail: "john@example.com"
  }) {
    id
    status
  }
  
  submitEnrollmentStep(
    enrollmentId: "guid-here"
    stepNumber: 1
    data: { }
  ) {
    success
    nextStep
  }
}
```

## Configuration

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=EnrollmentService;..."
  },
  "EnrollmentService": {
    "MaxSteps": 10,
    "ApplicationExpirationDays": 30,
    "AutoApprovalThreshold": 5000
  }
}
```

## Dependencies

- [[Shared BaseShared]] - Data access
- [[Shared UserAuth]] - Authentication
- [[Shared FeatureFlag]] - Feature flags
- [[Domain Document Service]] - Document management integration

## Related Pages

- [[Architecture Overview]]
- [[Domain Base Service]]
- [[Domain User Service]]

---

**Last Updated**: November 2025  
**Version**: 1.0
